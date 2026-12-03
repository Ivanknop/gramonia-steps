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
    return from.lerp(to, p.stepsInStage / stage.travelSteps);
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
    return ChapterAdvance(run.toProgress(), List.unmodifiable(run.events));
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
    return ChapterAdvance(run.toProgress(), List.unmodifiable(run.events), 0);
  }

  /// Progreso al empezar el capítulo. Si la primera etapa tiene diálogo,
  /// falta entrar.
  ChapterProgress start() => const ChapterProgress.initial().copyWith(
    entered: !chapter.stages.first.hasEntrance,
  );

  /// Suma [steps] al capítulo. Recorre tirada por tirada, en orden. Al
  /// completar una etapa, los pasos que sobran no pasan a la siguiente
  /// (quedan en el total y en "Mis pasos"): la etapa nueva empieza de 0.
  /// Después del final, los pasos ya no cambian nada.
  ChapterAdvance advance(ChapterProgress p, int steps, Random random) {
    final run = _Run(p);
    var remaining = max(0, steps);
    var unused = 0;

    while (run.stageIndex < chapter.stages.length) {
      final stage = chapter.stages[run.stageIndex];

      if (_isComplete(stage, run.inventory)) {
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
            _companionRolls(companion.spawn, run, random)) {
          _give(stage, companion.item, run);
        }
        continue;
      }

      // Avanzar hasta la próxima tirada de alguna aparición activa.
      final walked = run.inStage - stage.travelSteps;
      final active = [
        for (final s in stage.spawns)
          if (_isActive(stage, s, run.inventory)) s,
      ];
      if (active.isEmpty) break; // Datos mal armados (lo atrapa un test).
      final next = active
          .map((s) => (walked ~/ s.every + 1) * s.every)
          .reduce(min);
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
        if (!_isActive(stage, spawn, run.inventory)) continue;
        if (spawn is CoinSpawn) {
          if (random.nextInt(spawn.oneIn) == 0) run.coins += spawn.coins;
          continue;
        }
        if (_rolls(stage, spawn, run, random)) {
          _give(stage, _pick(stage, spawn, run.inventory, random), run);
        }
      }
    }

    return ChapterAdvance(
      run.toProgress(),
      List.unmodifiable(run.events),
      run.coins,
      unused + remaining,
    );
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
      case FixedSpawn():
        return true;
      case CoinSpawn():
        return false; // Se resuelve en advance: no da objetos.
      case RandomSpawn():
        final since = (run.sinceLast[spawn.key] ?? 0) + spawn.every;
        final hit =
            random.nextInt(spawn.oneIn) == 0 || since >= spawn.guaranteeSteps;
        run.sinceLast[spawn.key] = hit ? 0 : since;
        if (!hit && !_isComplete(stage, run.inventory)) {
          run.coins += chapter.coinsPerMiss.roll(random);
        }
        return hit;
    }
  }

  /// Tirada de quien acompaña, con garantía. Si no sale, monedas (las
  /// caracolas del mar), como en las etapas.
  bool _companionRolls(RandomSpawn spawn, _Run run, Random random) {
    final since = (run.sinceLast[spawn.key] ?? 0) + spawn.every;
    final hit =
        random.nextInt(spawn.oneIn) == 0 || since >= spawn.guaranteeSteps;
    run.sinceLast[spawn.key] = hit ? 0 : since;
    if (!hit) run.coins += chapter.coinsPerMiss.roll(random);
    return hit;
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
  }

  void _applyExchanges(Stage stage, _Run run) {
    for (final exchange in stage.exchanges) {
      while (true) {
        final output = _firstMissing(stage, exchange.outputs, run.inventory);
        final available = exchange.inputs.fold(
          0,
          (sum, id) => sum + (run.inventory[id] ?? 0),
        );
        if (output == null || available < exchange.count) break;
        var toTake = exchange.count;
        for (final id in exchange.inputs) {
          final take = min(toTake, run.inventory[id] ?? 0);
          run.inventory[id] = (run.inventory[id] ?? 0) - take;
          toTake -= take;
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
  bool _isActive(Stage stage, Spawn spawn, Map<String, int> inventory) =>
      spawn is CoinSpawn
      ? !_isComplete(stage, inventory)
      : !_isGoalSpawn(stage, spawn) ||
            _firstMissing(stage, spawn.items, inventory) != null;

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
      stopsSeen = p.stopsSeen;

  int stageIndex;
  int inStage;
  final Map<String, int> inventory;
  final Map<String, int> sinceLast;
  final Map<String, int> found;
  int unseen;
  bool entered;
  final Set<String> stopsSeen;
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
  );
}
