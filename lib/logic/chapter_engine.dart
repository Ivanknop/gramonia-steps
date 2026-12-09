import 'dart:math';

import 'chapter.dart';
import 'chapter_progress.dart';

/// Algo que pasó al avanzar: se muestra como aviso en pantalla.
sealed class ChapterEvent {
  const ChapterEvent(this.stage);
  final Stage stage;
}

/// Apareció un objeto mientras se caminaba.
class ItemFound extends ChapterEvent {
  const ItemFound(super.stage, this.item);
  final ItemType item;
}

/// Se canjearon objetos comunes por un objeto de la etapa.
class ExchangeMade extends ChapterEvent {
  const ExchangeMade(super.stage, this.exchange, this.item);
  final Exchange exchange;
  final ItemType item;
}

/// Se pasó por una parada del tramo de "llegar".
class StopReached extends ChapterEvent {
  const StopReached(super.stage, this.stop);
  final Stop stop;
}

/// Terminó el tramo de "llegar": empiezan a aparecer objetos.
class Arrived extends ChapterEvent {
  const Arrived(super.stage);
}

/// Apareció un escarabajo con su trueque.
class BarterAppeared extends ChapterEvent {
  const BarterAppeared(super.stage, this.offer);
  final BarterOffer offer;
}

/// El escarabajo se fue sin trueque: a medianoche, porque el objeto ya
/// salió o porque terminó la etapa.
class BarterLeft extends ChapterEvent {
  const BarterLeft(super.stage, this.offer);
  final BarterOffer offer;
}

/// Se aceptó el trueque: [item] es lo que dio el escarabajo.
class BarterMade extends ChapterEvent {
  const BarterMade(super.stage, this.item);
  final ItemType item;
}

/// Se destrabó una pista de la Bolsa.
class ClueUnlocked extends ChapterEvent {
  const ClueUnlocked(super.stage, this.clue, this.text);
  final Clue clue;

  /// Lo que dice ahora (antes o después de la revelación).
  final String text;
}

class StageCompleted extends ChapterEvent {
  const StageCompleted(super.stage);
}

class ChapterCompleted extends ChapterEvent {
  const ChapterCompleted(super.stage);
}

class ChapterAdvance {
  const ChapterAdvance(
    this.progress,
    this.events, [
    this.coins = 0,
    this.unused = 0,
  ]);
  final ChapterProgress progress;
  final List<ChapterEvent> events;

  /// Monedas ganadas en las tiradas en las que no salió nada.
  final int coins;

  /// Pasos que no contaron: los que sobraron al completar una etapa (o
  /// después del final).
  final int unused;
}

enum StageStatus { done, current, locked }

/// Reglas del capítulo (ver docs/diseno.md).
class ChapterEngine {
  const ChapterEngine(this.chapter);

  final Chapter chapter;

  bool isFinished(ChapterProgress p) => p.stageIndex >= chapter.stages.length;

  Stage? currentStage(ChapterProgress p) =>
      isFinished(p) ? null : chapter.stages[p.stageIndex];

  StageStatus statusOf(int stageIndex, ChapterProgress p) {
    if (stageIndex < p.stageIndex) return StageStatus.done;
    if (stageIndex == p.stageIndex) return StageStatus.current;
    return StageStatus.locked;
  }

  /// Recompensas de las etapas ya terminadas.
  List<Reward> rewardsEarned(ChapterProgress p) => [
    for (final stage in chapter.stages.take(p.stageIndex)) stage.reward,
  ];

  /// Al abrir la bolsa: ya no hay nada nuevo sin ver.
  ChapterProgress markSeen(ChapterProgress p) => p.copyWith(unseen: 0);

  /// Si la etapa actual todavía está en el tramo de "llegar".
  bool isTraveling(ChapterProgress p) {
    final stage = currentStage(p);
    return stage != null && p.stepsInStage < stage.travelSteps;
  }

  /// Por dónde va Sofía en el mapa (ver docs/codigo.md). Null si falta algún
  /// punto.
  MapPoint? mapPosition(ChapterProgress p) {
    final stage = currentStage(p);
    if (stage == null) return chapter.stages.last.mapPoint;
    final to = stage.mapPoint;
    if (to == null || !isTraveling(p)) return to;
    final from = p.stageIndex == 0
        ? chapter.startPoint
        : chapter.stages[p.stageIndex - 1].mapPoint;
    if (from == null) return to;
    // Pasa por las paradas que tienen punto: un tramo recto entre cada una.
    final path = [
      (0, from),
      for (final stop in stage.stops)
        if (stop.mapPoint case final point?) (stop.at, point),
      (stage.travelSteps, to),
    ];
    final i = path.lastIndexWhere((e) => e.$1 <= p.stepsInStage);
    final (startAt, start) = path[i];
    final (endAt, end) = path[i + 1];
    return start.lerp(end, (p.stepsInStage - startAt) / (endAt - startAt));
  }

  /// Terminó el tramo de "llegar" (si hay) y todavía no se entró a la
  /// etapa: falta la pantalla de llegada y/o el diálogo. Los pasos y los
  /// objetos siguen sumando igual.
  bool needsEntering(ChapterProgress p) {
    final stage = currentStage(p);
    return stage != null && stage.hasEntrance && !isTraveling(p) && !p.entered;
  }

  /// Paradas por las que ya se pasó y todavía no se vieron (por ejemplo,
  /// porque la app estaba cerrada), en orden.
  List<(Stage, Stop)> pendingStops(ChapterProgress p) => [
    for (final (i, stage) in chapter.stages.indexed)
      if (i <= p.stageIndex)
        for (final stop in stage.stops)
          if (!p.stopsSeen.contains(stop.id) &&
              (i < p.stageIndex || p.stepsInStage >= stop.at))
            (stage, stop),
  ];

  /// Si ya se pasó por la parada [id] (aunque no se haya visto).
  bool stopReached(ChapterProgress p, String id) =>
      p.stopsSeen.contains(id) || pendingStops(p).any((e) => e.$2.id == id);

  /// Ya se vio la parada [id].
  ChapterProgress markStopSeen(ChapterProgress p, String id) =>
      p.stopsSeen.contains(id)
      ? p
      : p.copyWith(stopsSeen: Set.unmodifiable({...p.stopsSeen, id}));

  /// Quien acompaña en la etapa actual (el delfín), o null.
  Companion? companionIn(ChapterProgress p) => _companionAt(p.stageIndex);

  Companion? _companionAt(int stageIndex) {
    final c = chapter.companion;
    if (c == null || stageIndex >= chapter.stages.length) return null;
    return stageIndex >= c.fromStage ? c : null;
  }

  /// Se puede alimentar a quien acompaña: viajando, con suficientes
  /// objetos.
  bool canFeed(ChapterProgress p) {
    final c = companionIn(p);
    return c != null && isTraveling(p) && p.count(c.item) >= c.feedCount;
  }

  /// "Alimentar": gasta los objetos y adelanta el tramo (hasta llegar; lo
  /// que sobra no pasa a la etapa). No son pasos caminados: no hay tiradas.
  ChapterAdvance feed(ChapterProgress p) {
    if (!canFeed(p)) return ChapterAdvance(p, const []);
    final c = companionIn(p)!;
    final stage = currentStage(p)!;
    final run = _Run(p);
    run.inventory[c.item] = run.inventory[c.item]! - c.feedCount;
    _travel(stage, run, min(c.boostSteps, stage.travelSteps - run.inStage));
    return _finish(p, run);
  }

  /// Avanza [take] pasos del tramo, con las paradas y la llegada.
  void _travel(Stage stage, _Run run, int take) {
    for (final stop in stage.stops) {
      if (run.inStage < stop.at && stop.at <= run.inStage + take) {
        run.events.add(StopReached(stage, stop));
      }
    }
    run.inStage += take;
    if (run.inStage == stage.travelSteps) run.events.add(Arrived(stage));
  }

  /// Ya se entró a la etapa (después de "Entrar" y del diálogo).
  ChapterProgress enter(ChapterProgress p) =>
      needsEntering(p) ? p.copyWith(entered: true) : p;

  /// Pasos que faltan para que salga el próximo objeto fijo de [spawn]
  /// (para mostrar "Faltan X pasos").
  int stepsToNextFixed(ChapterProgress p, FixedSpawn spawn) {
    final stage = currentStage(p)!;
    final walked = max(0, p.stepsInStage - stage.travelSteps);
    return spawn.every - walked % spawn.every;
  }

  /// Aplica los canjes de la etapa actual (por ejemplo, después de comprar
  /// el objeto que se canjea).
  ChapterAdvance exchange(ChapterProgress p) {
    final stage = currentStage(p);
    if (stage == null) return ChapterAdvance(p, const [], 0);
    final run = _Run(p);
    _applyExchanges(stage, run);
    _settleFixed(stage, run);
    _checkBarter(stage, run);
    return _finish(p, run);
  }

  /// Progreso al empezar el capítulo. Si la primera etapa tiene diálogo,
  /// falta entrar.
  ChapterProgress start() => const ChapterProgress.initial().copyWith(
    entered: !chapter.stages.first.hasEntrance,
  );

  /// Suma [steps] al capítulo, tirada por tirada. Lo que sobra al completar
  /// una etapa va a [ChapterAdvance.unused]. [today]: día del escarabajo.
  ChapterAdvance advance(
    ChapterProgress p,
    int steps,
    Random random, {
    String today = '',
  }) {
    final run = _Run(p);
    var remaining = max(0, steps);
    var unused = 0;

    while (run.stageIndex < chapter.stages.length) {
      final stage = chapter.stages[run.stageIndex];

      if (_isComplete(stage, run.inventory)) {
        // Los dibujos que todavía no salieron se dan al terminar.
        for (final spawn in stage.spawns.whereType<OnceSpawn>()) {
          if ((run.found[spawn.item] ?? 0) == 0) _give(stage, spawn.item, run);
        }
        if (run.barter case final offer?) {
          run.events.add(BarterLeft(stage, offer));
          run.barter = null;
        }
        if (stage.handsOver) {
          for (final r in stage.requirements) {
            run.inventory[r.item] = (run.inventory[r.item] ?? 0) - r.count;
          }
        }
        run.events.add(StageCompleted(stage));
        run.stageIndex++;
        run.inStage = 0;
        run.entered = false;
        run.sinceLast.clear();
        unused += remaining;
        remaining = 0;
        if (run.stageIndex == chapter.stages.length) {
          run.events.add(ChapterCompleted(stage));
        }
        continue;
      }
      if (remaining == 0) break;

      // Tramo de "llegar": solo junta quien acompaña (y, si no sale, monedas).
      if (run.inStage < stage.travelSteps) {
        final companion = _companionAt(run.stageIndex);
        var take = min(stage.travelSteps - run.inStage, remaining);
        if (companion != null) {
          final every = companion.spawn.every;
          take = min(take, (run.inStage ~/ every + 1) * every - run.inStage);
        }
        _travel(stage, run, take);
        remaining -= take;
        if (companion != null &&
            run.inStage % companion.spawn.every == 0 &&
            _rolls(stage, companion.spawn, run, random)) {
          _give(stage, companion.item, run);
        }
        continue;
      }

      // Avanzar hasta la próxima tirada de alguna aparición activa.
      final walked = run.inStage - stage.travelSteps;
      final active = [
        for (final s in stage.spawns)
          if (_isActive(stage, s, run)) s,
      ];
      if (active.isEmpty) break; // Datos mal armados (lo atrapa un test).
      final barter = _barterActive(stage, run) ? chapter.barter : null;
      final next = [
        for (final s in active) (walked ~/ s.every + 1) * s.every,
        if (barter != null) (walked ~/ barter.every + 1) * barter.every,
      ].reduce(min);
      final need = next - walked;
      if (need > remaining) {
        run.inStage += remaining;
        remaining = 0;
        break;
      }
      run.inStage += need;
      remaining -= need;

      for (final spawn in active) {
        if (next % spawn.every != 0) continue;
        if (!_isActive(stage, spawn, run)) continue;
        if (spawn is CoinSpawn) {
          if (random.nextInt(spawn.oneIn) == 0) run.coins += spawn.coins;
          continue;
        }
        if (spawn is FixedSpawn && spawn.conditions.isNotEmpty) {
          _settleFixed(stage, run);
          continue;
        }
        if (_rolls(stage, spawn, run, random)) {
          _give(stage, _pick(stage, spawn, run.inventory, random), run);
        }
      }
      if (barter != null &&
          next % barter.every == 0 &&
          _barterActive(stage, run)) {
        _rollBarter(stage, barter, run, random, today);
      }
    }

    return _finish(p, run, unused + remaining);
  }

  /// El resultado de [run], con las pistas que se destrabaron desde [before].
  ChapterAdvance _finish(ChapterProgress before, _Run run, [int unused = 0]) {
    final after = run.toProgress();
    final had = unlockedClues(before).map((c) => c.id).toSet();
    final stage =
        chapter.stages[min(after.stageIndex, chapter.stages.length - 1)];
    return ChapterAdvance(
      after,
      List.unmodifiable([
        ...run.events,
        for (final clue in unlockedClues(after))
          if (!had.contains(clue.id))
            ClueUnlocked(stage, clue, clueText(after, clue) ?? clue.after),
      ]),
      run.coins,
      unused,
    );
  }

  // ── Pistas ──

  /// Pistas destrabadas, en orden.
  List<Clue> unlockedClues(ChapterProgress p) => [
    for (final clue in chapter.clues)
      if ((clue.item != null && p.foundCount(clue.item!) > 0) ||
          (clue.stage != null && _stageDone(p, clue.stage!)))
        clue,
  ];

  bool _stageDone(ChapterProgress p, String stageId) {
    final i = chapter.stages.indexWhere((s) => s.id == stageId);
    return i >= 0 && p.stageIndex > i;
  }

  /// Si las pistas ya dicen la verdad: desde que se entra a
  /// [Chapter.revealStage].
  bool cluesRevealed(ChapterProgress p) {
    final r = chapter.revealStage;
    if (r == null) return true;
    return p.stageIndex > r || (p.stageIndex == r && p.entered);
  }

  /// Lo que dice la pista ahora, o null si todavía no se ve.
  String? clueText(ChapterProgress p, Clue clue) =>
      cluesRevealed(p) ? clue.after : clue.before;

  // ── Fijos con condición ──

  /// El objeto fijo que ya tendría que haber salido y espera su condición
  /// (para su texto en la tarjeta), o null.
  (ItemType, Condition)? waiting(ChapterProgress p) {
    final stage = currentStage(p);
    if (stage == null || isTraveling(p)) return null;
    for (final spawn in stage.spawns.whereType<FixedSpawn>()) {
      if (spawn.conditions.isEmpty) continue;
      final walked = p.stepsInStage - stage.travelSteps;
      if (_given(stage, spawn, p.inventory) >= walked ~/ spawn.every) continue;
      final next = _firstMissing(stage, spawn.items, p.inventory);
      final condition = spawn.conditions[next];
      if (next != null && condition != null && !condition.isMet(p.inventory)) {
        return (chapter.item(next), condition);
      }
    }
    return null;
  }

  int _given(Stage stage, FixedSpawn spawn, Map<String, int> inventory) =>
      spawn.items.fold(
        0,
        (sum, id) => sum + min(inventory[id] ?? 0, stage.requiredCount(id)),
      );

  /// Da, en orden, los fijos con condición cuyos pasos ya pasaron y que
  /// tienen lo que piden.
  void _settleFixed(Stage stage, _Run run) {
    final walked = run.inStage - stage.travelSteps;
    if (walked < 0) return;
    for (final spawn in stage.spawns.whereType<FixedSpawn>()) {
      if (spawn.conditions.isEmpty) continue;
      while (_given(stage, spawn, run.inventory) < walked ~/ spawn.every) {
        final next = _firstMissing(stage, spawn.items, run.inventory);
        if (next == null) break;
        final condition = spawn.conditions[next];
        if (condition != null) {
          if (!condition.isMet(run.inventory)) break;
          for (final r in condition.uses) {
            run.inventory[r.item] = run.inventory[r.item]! - r.count;
          }
        }
        _give(stage, next, run);
      }
    }
  }

  // ── Escarabajos ──

  /// Objetos que puede ofrecer un escarabajo en [stage]: los que salen al
  /// azar, la etapa pide y faltan (con su "1 en N").
  List<(String, int)> _barterCandidates(Stage stage, Map<String, int> inv) => [
    for (final spawn in stage.spawns.whereType<RandomSpawn>())
      if (_isGoalSpawn(stage, spawn))
        for (final id in spawn.items)
          if ((inv[id] ?? 0) < stage.requiredCount(id)) (id, spawn.oneIn),
  ];

  bool _barterActive(Stage stage, _Run run) {
    final barter = chapter.barter;
    return barter != null &&
        run.barter == null &&
        run.stageIndex >= barter.fromStage &&
        _barterCandidates(stage, run.inventory).isNotEmpty;
  }

  void _rollBarter(
    Stage stage,
    Barter barter,
    _Run run,
    Random random,
    String today,
  ) {
    final since = (run.sinceLast[Barter.key] ?? 0) + barter.every;
    final hit =
        random.nextInt(barter.oneIn) == 0 || since >= barter.guaranteeSteps;
    run.sinceLast[Barter.key] = hit ? 0 : since;
    if (!hit) return;
    final options = _barterCandidates(stage, run.inventory);
    final (item, oneIn) = options[random.nextInt(options.length)];
    final offer = BarterOffer(
      item: item,
      cost: Map.unmodifiable({
        for (final r in barter.costFor(oneIn)) r.item: r.count,
      }),
      date: today,
    );
    run.barter = offer;
    run.events.add(BarterAppeared(stage, offer));
  }

  /// Si el objeto del escarabajo ya no falta, se va.
  void _checkBarter(Stage stage, _Run run) {
    final offer = run.barter;
    if (offer == null) return;
    if ((run.inventory[offer.item] ?? 0) >= stage.requiredCount(offer.item)) {
      run.barter = null;
      run.events.add(BarterLeft(stage, offer));
    }
  }

  /// Si alcanza lo que pide el escarabajo que espera.
  bool canAcceptBarter(ChapterProgress p) {
    final offer = p.barter;
    return offer != null &&
        offer.cost.entries.every((e) => p.count(e.key) >= e.value);
  }

  /// Acepta el trueque: paga y recibe el objeto (puede cerrar la etapa).
  ChapterAdvance acceptBarter(ChapterProgress p, Random random) {
    final stage = currentStage(p);
    if (stage == null || !canAcceptBarter(p)) {
      return ChapterAdvance(p, const []);
    }
    final offer = p.barter!;
    final run = _Run(p)..barter = null;
    for (final e in offer.cost.entries) {
      run.inventory[e.key] = run.inventory[e.key]! - e.value;
    }
    final item = chapter.item(offer.item);
    run.inventory[item.id] = (run.inventory[item.id] ?? 0) + 1;
    run.found[item.id] = (run.found[item.id] ?? 0) + 1;
    run.events.add(BarterMade(stage, item));
    _applyExchanges(stage, run);
    _settleFixed(stage, run);
    final traded = _finish(p, run);
    // Con 0 pasos, el motor solo cierra la etapa si ya está completa.
    final closed = advance(traded.progress, 0, random);
    return ChapterAdvance(closed.progress, [
      ...traded.events,
      ...closed.events,
    ]);
  }

  // ── Tienda de los escarabajos ──

  /// Cuántos [BeetleShopItem.item] hacen falta todavía en la etapa: los que
  /// pide, o los que faltan para la receta que lo usa. 0: no se cambia.
  int beetleShopNeeds(ChapterProgress p) {
    final stage = currentStage(p);
    final sold = stage?.beetleShop;
    if (stage == null || sold == null) return 0;
    if (isTraveling(p) || needsEntering(p)) return 0;
    final id = sold.item;
    if (stage.isRequired(id)) {
      return max(0, stage.requiredCount(id) - p.count(id));
    }
    for (final e in stage.exchanges) {
      if (!e.inputs.contains(id)) continue;
      final missing = e.outputs.fold(
        0,
        (sum, out) => sum + max(0, stage.requiredCount(out) - p.count(out)),
      );
      return max(0, missing * e.count - p.count(id));
    }
    return 0;
  }

  /// Si la tienda de los escarabajos está abierta: hace falta lo que vende
  /// (y, si ayuda solo con los últimos, ya son los últimos).
  bool beetleShopOpen(ChapterProgress p) {
    final sold = currentStage(p)?.beetleShop;
    final needs = beetleShopNeeds(p);
    return sold != null &&
        needs > 0 &&
        (sold.lastOnes == null ||
            needs <= sold.lastOnes! ||
            _unblocks(p, sold.item));
  }

  /// Si un fijo que espera (una práctica, un mural) necesita [itemId].
  bool _unblocks(ChapterProgress p, String itemId) {
    final (_, condition) = waiting(p) ?? (null, null);
    if (condition == null) return false;
    return [
      ...condition.needs,
      ...condition.uses,
    ].any((r) => r.item == itemId && p.count(itemId) < r.count);
  }

  /// Si los escarabajos cambian algo ahora y alcanza lo que piden.
  bool canBuyFromBeetles(ChapterProgress p) =>
      beetleShopOpen(p) &&
      currentStage(p)!.beetleShop!.cost
          .every((r) => p.count(r.item) >= r.count);

  /// Cambia ramitas y hojas por lo que venden los escarabajos (puede
  /// completar una receta o la etapa).
  ChapterAdvance buyFromBeetles(ChapterProgress p, Random random) {
    if (!canBuyFromBeetles(p)) return ChapterAdvance(p, const []);
    final stage = currentStage(p)!;
    final sold = stage.beetleShop!;
    final run = _Run(p);
    for (final r in sold.cost) {
      run.inventory[r.item] = run.inventory[r.item]! - r.count;
    }
    final item = chapter.item(sold.item);
    run.inventory[item.id] = (run.inventory[item.id] ?? 0) + 1;
    run.found[item.id] = (run.found[item.id] ?? 0) + 1;
    run.events.add(BarterMade(stage, item));
    _applyExchanges(stage, run);
    _settleFixed(stage, run);
    _checkBarter(stage, run);
    final bought = _finish(p, run);
    final closed = advance(bought.progress, 0, random);
    return ChapterAdvance(closed.progress, [
      ...bought.events,
      ...closed.events,
    ]);
  }

  /// A medianoche ([today] es otro día), el escarabajo borra su dibujo y se
  /// va.
  ChapterAdvance expireBarter(ChapterProgress p, String today) {
    final offer = p.barter;
    final stage = currentStage(p);
    if (offer == null || offer.date == today) {
      return ChapterAdvance(p, const []);
    }
    return ChapterAdvance(p.withBarter(null), [
      if (stage != null) BarterLeft(stage, offer),
    ]);
  }

  /// Como [advance], pero los pasos que sobran al completar una etapa sí
  /// pasan a la siguiente. Solo para rearmar una partida vieja desde el
  /// total de pasos (docs/codigo.md), para que no pierda etapas.
  ChapterAdvance advanceAll(ChapterProgress p, int steps, Random random) {
    var r = advance(p, steps, random);
    final events = [...r.events];
    var coins = r.coins;
    while (r.unused > 0 && !isFinished(r.progress)) {
      r = advance(r.progress, r.unused, random);
      events.addAll(r.events);
      coins += r.coins;
    }
    return ChapterAdvance(
      r.progress,
      List.unmodifiable(events),
      coins,
      r.unused,
    );
  }

  /// Tira el dado de una aparición. Lleva la cuenta para la garantía.
  /// Si no sale nada y a la etapa todavía le falta algo, da monedas.
  bool _rolls(Stage stage, Spawn spawn, _Run run, Random random) {
    switch (spawn) {
      case FixedSpawn() || OnceSpawn():
        return true;
      case CoinSpawn():
        return false; // Se resuelve en advance: no da objetos.
      case RandomSpawn():
        final since = (run.sinceLast[spawn.key] ?? 0) + spawn.every;
        final hit =
            random.nextInt(spawn.oneIn) == 0 || since >= spawn.guaranteeSteps;
        run.sinceLast[spawn.key] = hit ? 0 : since;
        if (!hit && spawn.coinsOnMiss && !_isComplete(stage, run.inventory)) {
          run.coins += chapter.coinsPerMiss.roll(random);
        }
        return hit;
    }
  }

  String _pick(
    Stage stage,
    Spawn spawn,
    Map<String, int> inventory,
    Random random,
  ) {
    if (_isGoalSpawn(stage, spawn)) {
      return _firstMissing(stage, spawn.items, inventory)!;
    }
    return spawn.items.length == 1
        ? spawn.items.single
        : spawn.items[random.nextInt(spawn.items.length)];
  }

  void _give(Stage stage, String itemId, _Run run) {
    final item = chapter.item(itemId);
    run.inventory[itemId] = (run.inventory[itemId] ?? 0) + 1;
    run.addFound(item);
    run.events.add(ItemFound(stage, item));
    _applyExchanges(stage, run);
    _settleFixed(stage, run);
    _checkBarter(stage, run);
  }

  void _applyExchanges(Stage stage, _Run run) {
    for (final exchange in stage.exchanges) {
      while (true) {
        final output = _firstMissing(stage, exchange.outputs, run.inventory);
        if (output == null || exchange.have(run.inventory) < exchange.count) {
          break;
        }
        if (exchange.each) {
          for (final id in exchange.inputs) {
            run.inventory[id] = run.inventory[id]! - exchange.count;
          }
        } else {
          var toTake = exchange.count;
          for (final id in exchange.inputs) {
            final take = min(toTake, run.inventory[id] ?? 0);
            run.inventory[id] = (run.inventory[id] ?? 0) - take;
            toTake -= take;
          }
        }
        final item = chapter.item(output);
        run.inventory[output] = (run.inventory[output] ?? 0) + 1;
        run.addFound(item);
        run.events.add(ExchangeMade(stage, exchange, item));
      }
    }
  }

  bool _isGoalSpawn(Stage stage, Spawn spawn) =>
      spawn.items.every(stage.isRequired);

  /// Una aparición de objetos de la etapa deja de salir cuando ya no falta
  /// ninguno; una de objetos comunes sigue saliendo. Las monedas salen
  /// mientras a la etapa le falte algo.
  bool _isActive(Stage stage, Spawn spawn, _Run run) => switch (spawn) {
    CoinSpawn() => !_isComplete(stage, run.inventory),
    OnceSpawn(:final item) => (run.found[item] ?? 0) == 0,
    _ =>
      !_isGoalSpawn(stage, spawn) ||
          _firstMissing(stage, spawn.items, run.inventory) != null,
  };

  String? _firstMissing(
    Stage stage,
    List<String> items,
    Map<String, int> inventory,
  ) {
    for (final id in items) {
      if ((inventory[id] ?? 0) < stage.requiredCount(id)) return id;
    }
    return null;
  }

  bool _isComplete(Stage stage, Map<String, int> inventory) =>
      stage.requirements.every((r) => (inventory[r.item] ?? 0) >= r.count);
}

/// Estado de trabajo mientras se avanza.
class _Run {
  _Run(ChapterProgress p)
    : stageIndex = p.stageIndex,
      inStage = p.stepsInStage,
      inventory = {...p.inventory},
      sinceLast = {...p.sinceLast},
      found = {...p.found},
      unseen = p.unseen,
      entered = p.entered,
      stopsSeen = p.stopsSeen,
      barter = p.barter;

  int stageIndex;
  int inStage;
  final Map<String, int> inventory;
  final Map<String, int> sinceLast;
  final Map<String, int> found;
  int unseen;
  bool entered;
  final Set<String> stopsSeen;
  BarterOffer? barter;
  int coins = 0;
  final events = <ChapterEvent>[];

  /// Lo cuenta para la bolsa. Los objetos sin aviso (gemas) no suman al
  /// número de "nuevos".
  void addFound(ItemType item) {
    found[item.id] = (found[item.id] ?? 0) + 1;
    if (item.notify) unseen++;
  }

  ChapterProgress toProgress() => ChapterProgress(
    stageIndex: stageIndex,
    stepsInStage: inStage,
    inventory: Map.unmodifiable(inventory),
    sinceLast: Map.unmodifiable(sinceLast),
    found: Map.unmodifiable(found),
    unseen: unseen,
    entered: entered,
    stopsSeen: stopsSeen,
    barter: barter,
  );
}
