import 'dart:math';

import 'package:rpg/data/chapter3.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/story.dart';
import 'package:test/test.dart';

import '../fakes/fake_random.dart';

const engine = ChapterEngine(chapter3);

int stageOf(String id) => chapter3.stages.indexWhere((s) => s.id == id);

/// Ya adentro de la etapa [id], con [steps] pasos caminados después del
/// tramo.
ChapterProgress inStage(
  String id, {
  int steps = 0,
  Map<String, int> inv = const {},
}) {
  final i = stageOf(id);
  return ChapterProgress(
    stageIndex: i,
    stepsInStage: chapter3.stages[i].travelSteps + steps,
    inventory: inv,
    found: inv,
    sinceLast: const {},
  );
}

/// Una partida de 100 en 100 pasos (4.500 por día). Siempre compra el
/// fuego (no sale de otra forma); con [all], también acepta cada trueque y
/// usa la tienda de los escarabajos apenas alcanza.
({int total, List<int> perStage}) play(Random random, {required bool all}) {
  var p = engine.start();
  var total = 0;
  var inStage = 0;
  final perStage = List.filled(chapter3.stages.length, 0);
  void record(int before) {
    if (p.stageIndex == before) return;
    perStage[before] = inStage - p.stepsInStage;
    inStage = p.stepsInStage;
  }

  while (!engine.isFinished(p)) {
    final today = 'd${total ~/ 4500}';
    final before = p.stageIndex;
    p = engine.expireBarter(p, today).progress;
    p = engine.enter(engine.advance(p, 100, random, today: today).progress);
    total += 100;
    inStage += 100;
    record(before);
    while (all && engine.canAcceptBarter(p)) {
      final b = p.stageIndex;
      p = engine.enter(engine.acceptBarter(p, random).progress);
      record(b);
    }
    while (engine.canBuyFromBeetles(p)) {
      final stage = engine.currentStage(p)!;
      final onlyHere = !stage.spawns.any(
        (s) => s.items.contains(stage.beetleShop!.item),
      );
      if (!all && !onlyHere) break;
      final b = p.stageIndex;
      p = engine.enter(engine.buyFromBeetles(p, random).progress);
      record(b);
    }
  }
  return (total: total, perStage: perStage);
}

/// Cuántos de [item] salen en promedio en [steps] pasos de [stage], por
/// los objetos comunes (los que la etapa no pide).
double expectedIn(Stage stage, String item, int steps) => [
  for (final s in stage.spawns.whereType<RandomSpawn>())
    if (s.items.contains(item) && !stage.isRequired(item))
      steps / s.every / s.oneIn / s.items.length,
].fold(0.0, (a, b) => a + b);

void main() {
  final barter = chapter3.barter!;

  test('no hay tienda de la etapa: el escarabajo la reemplaza', () {
    expect(chapter3.hasShop, isFalse);
    expect(chapter3.texto.moneda.plural, 'caracolas');
    expect(barter.fromStage, greaterThan(0));
  });

  test('ramitas y hojas salen en todas las etapas, desde la primera', () {
    for (final stage in chapter3.stages) {
      for (final id in ['ramita', 'hoja']) {
        expect(expectedIn(stage, id, 3000), greaterThan(0), reason: stage.id);
      }
    }
  });

  test('los escarabajos nunca piden más de lo que se junta en 3.000 pasos', () {
    for (final stage in chapter3.stages.skip(barter.fromStage)) {
      for (final cost in [
        ...barter.costs.map((c) => c.cost),
        ?stage.beetleShop?.cost,
      ]) {
        for (final r in cost) {
          expect(
            r.count,
            lessThanOrEqualTo(expectedIn(stage, r.item, 3000)),
            reason: '${stage.id}: ${r.item}',
          );
        }
      }
    }
  });

  test('las pistas usan objetos y etapas que existen', () {
    final ids = chapter3.items.map((i) => i.id).toSet();
    final stages = chapter3.stages.map((s) => s.id).toSet();
    for (final clue in chapter3.clues) {
      expect(clue.item != null || clue.stage != null, isTrue, reason: clue.id);
      if (clue.item case final item?) expect(ids, contains(item));
      if (clue.stage case final stage?) expect(stages, contains(stage));
    }
    expect(chapter3.texto.pistas, isNotNull);
    expect(chapter3.revealStage, inInclusiveRange(0, chapter3.stages.length));
  });

  test('antes de la revelación, ningún texto nombra a Mututu', () {
    final reveal = chapter3.revealStage!;
    final texts = <String>[
      ...chapter3.texto.intro.map((l) => l.texto),
      for (final clue in chapter3.clues) ?clue.before,
      for (final stage in chapter3.stages.take(reveal)) ...[
        stage.texto.nombre,
        stage.texto.camino,
        stage.texto.tarjeta,
        stage.texto.alTerminar,
        ...stage.dialogue.map((l) => l.texto),
        for (final m in stage.missions) ...[
          m.texto.quien,
          m.texto.pedido,
          m.texto.gracias,
        ],
        for (final r in stage.requirements) chapter3.item(r.item).texto.mensaje,
        for (final spawn in stage.spawns)
          if (spawn is FixedSpawn)
            for (final c in spawn.conditions.values) c.waiting,
      ],
      for (final m in chapter3.bigMissions) ...[
        m.texto.pedido,
        m.texto.gracias,
      ],
    ];
    for (final text in texts) {
      expect(text.toLowerCase(), isNot(contains('mututu')), reason: text);
    }
    // En el tramo hasta el nido todavía no se sabe: se ve su tarjeta.
    final nido = chapter3.stages[reveal];
    for (final text in [
      nido.texto.nombre,
      nido.texto.lugar,
      nido.texto.camino,
      nido.texto.tarjeta,
    ]) {
      expect(text.toLowerCase(), isNot(contains('mututu')), reason: text);
    }
    expect(nido.introCharacter, isNot(startsWith('mututu')));
    // Tampoco hablan Mututu ni su sombra.
    for (final stage in chapter3.stages.take(reveal)) {
      for (final Linea(:quien) in stage.dialogue) {
        expect(quien, isNot(startsWith('mututu')), reason: stage.id);
      }
    }
  });

  test('los fijos con condición piden objetos que existen', () {
    final ids = chapter3.items.map((i) => i.id).toSet();
    for (final stage in chapter3.stages) {
      for (final spawn in stage.spawns.whereType<FixedSpawn>()) {
        for (final MapEntry(key: item, value: c) in spawn.conditions.entries) {
          expect(spawn.items, contains(item), reason: stage.id);
          for (final r in [...c.needs, ...c.uses]) {
            expect(ids, contains(r.item), reason: '$item: ${r.item}');
          }
          expect(c.waiting, isNotEmpty);
        }
      }
    }
  });

  test('el primer escarabajo dibuja una pluma, antes de la pluma negra; los '
      'trueques empiezan en la etapa 3', () {
    final muelle = chapter3.stages[stageOf('muelle_sin_barcos')];
    final dibujo = muelle.spawns.whereType<OnceSpawn>().single;
    expect(dibujo.item, 'dibujo_pluma');
    final fixed = muelle.spawns.whereType<FixedSpawn>().single;
    expect(fixed.items.last, 'pluma_negra_gigante');
    expect(dibujo.at, lessThan(fixed.every * fixed.items.length));
    expect(barter.fromStage, stageOf('bosque_piedra'));
    final r = engine.advance(
      inStage('muelle_sin_barcos'),
      9000,
      ByMaxRandom({30: 0}),
      today: 'd',
    );
    expect(r.progress.barter, isNull);
    expect(r.progress.foundCount('dibujo_pluma'), 1);
  });

  group('las cuevas', () {
    test('la antorcha no sale sola: palo y fuego de los escarabajos', () {
      final cuevas = chapter3.stages[stageOf('cuevas_murales')];
      expect(cuevas.spawns.any((s) => s.items.contains('antorcha')), isFalse);
      expect(cuevas.spawns.any((s) => s.items.contains('fuego')), isFalse);
      expect(cuevas.beetleShop!.item, 'fuego');
      final p = inStage(
        'cuevas_murales',
        inv: {'palo_antorcha': 1, 'ramita': 3, 'hoja': 2},
      );
      expect(engine.beetleShopNeeds(p), 4);
      final r = engine.buyFromBeetles(p, ByMaxRandom({}));
      expect(r.progress.count('antorcha'), 1);
      expect(r.progress.count('fuego'), 0);
      expect(r.progress.count('palo_antorcha'), 0);
      expect(r.events.whereType<ExchangeMade>(), hasLength(1));
      // Con un fuego guardado, hace falta uno menos.
      expect(
        engine.beetleShopNeeds(
          inStage('cuevas_murales', inv: {'antorcha': 1, 'fuego': 1}),
        ),
        2,
      );
      // Con las 4 antorchas, ya no vende.
      expect(
        engine.beetleShopOpen(inStage('cuevas_murales', inv: {'antorcha': 4})),
        isFalse,
      );
    });

    test(
      'el mural N pide N antorchas (el 4 y el 5, cuatro), sin gastarlas',
      () {
        final r = engine.advance(
          inStage('cuevas_murales', inv: {'antorcha': 1}),
          5000,
          ByMaxRandom({}),
        );
        expect(r.progress.count('mural_1'), 1);
        expect(r.progress.count('mural_2'), 0);
        expect(r.progress.count('antorcha'), 1);
        expect(engine.waiting(r.progress)!.$2.waiting, contains('más luz'));
        final conditions = chapter3.stages[stageOf('cuevas_murales')].spawns
            .whereType<FixedSpawn>()
            .single
            .conditions;
        expect(
          [
            for (final id in [
              'mural_1',
              'mural_2',
              'mural_3',
              'mural_4',
              'mural_5',
            ])
              conditions[id]!.needs.single.count,
          ],
          [1, 2, 3, 4, 4],
        );
      },
    );
  });

  test('la tienda de los escarabajos de las etapas 5 a 7 ayuda con los '
      'últimos', () {
    for (final id in ['subida_volcan', 'nido', 'volver_juntas']) {
      final sold = chapter3.stages[stageOf(id)].beetleShop!;
      final need = chapter3.stages[stageOf(id)].requiredCount(sold.item);
      expect(engine.beetleShopOpen(inStage(id)), isFalse, reason: id);
      final last = inStage(id, inv: {sold.item: need - sold.lastOnes!});
      expect(engine.beetleShopOpen(last), isTrue, reason: id);
    }
  });

  test('balance: sin trueques, 300 partidas promedian unos 122.000 pasos, '
      'casi todas entre 110.000 y 135.000; la etapa 8 es la más larga', () {
    final random = Random(2026);
    final games = [for (var i = 0; i < 300; i++) play(random, all: false)];
    final totals = games.map((g) => g.total).toList();
    final average = totals.reduce((a, b) => a + b) / totals.length;
    expect(average, inInclusiveRange(117000, 127000));
    final inside = totals.where((s) => s >= 110000 && s <= 135000).length;
    expect(inside / totals.length, greaterThanOrEqualTo(0.75));
    final perStage = [
      for (var i = 0; i < chapter3.stages.length; i++)
        games.map((g) => g.perStage[i]).reduce((a, b) => a + b),
    ];
    expect(perStage.last, perStage.reduce(max));
  });

  test('balance: con todos los trueques y la tienda, el ahorro no pasa del '
      '20%', () {
    double average(bool all) {
      final random = Random(7);
      final totals = [
        for (var i = 0; i < 200; i++) play(random, all: all).total,
      ];
      return totals.reduce((a, b) => a + b) / totals.length;
    }

    final saved = 1 - average(true) / average(false);
    expect(saved, inInclusiveRange(0.03, 0.20));
  });

  test('el ánimo no sale caminando: se cambia a los escarabajos', () {
    final stage = chapter3.stages.firstWhere((s) => s.id == 'aprender_a_volar');
    expect(stage.spawns.any((s) => s.items.contains('animo')), isFalse);
    expect(stage.beetleShop!.item, 'animo');
    expect(stage.beetleShop!.lastOnes, isNull);
  });

  test('cada práctica pide un ánimo más que la anterior, y la tienda lo '
      'cambia en ese momento', () {
    final stage = chapter3.stages.firstWhere((s) => s.id == 'aprender_a_volar');
    final practices = stage.spawns.whereType<FixedSpawn>().firstWhere(
      (s) => s.items.contains('practica_miedo_volar'),
    );
    final animos = [
      for (final id in practices.items)
        practices.conditions[id]!.needs
            .firstWhere((r) => r.item == 'animo')
            .count,
    ];
    expect(animos, [for (var i = 1; i <= practices.items.length; i++) i]);
    expect(stage.requiredCount('animo'), animos.last);

    // Pasos para abrir las alas (la 2.ª práctica), con 1 ánimo: espera.
    final p = inStage(
      'aprender_a_volar',
      steps: 2 * 2700,
      inv: {
        'practica_miedo_volar': 1,
        'animo': 1,
        'pluma_en_su_lugar': 2,
        'ramita': 3,
        'hoja': 2,
      },
    );
    expect(engine.waiting(p)!.$1.id, 'practica_abrir_alas');
    expect(engine.beetleShopOpen(p), isTrue);
    final r = engine.buyFromBeetles(p, ByMaxRandom({}));
    expect(r.progress.count('animo'), 2);
    expect(r.progress.count('practica_abrir_alas'), 1);
    expect(engine.waiting(r.progress), isNull);
  });

  test('las ramitas y hojas no dan caracolas al fallar', () {
    for (final stage in chapter3.stages) {
      for (final s in stage.spawns.whereType<RandomSpawn>()) {
        if (s.items.contains('ramita') || s.items.contains('hoja')) {
          expect(s.coinsOnMiss, isFalse, reason: stage.id);
        }
      }
    }
  });
}
