import 'package:rpg/data/chapter3.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/logic/story.dart';
import 'package:test/test.dart';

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

  test('el escarabajo nunca pide más de lo que se junta en 3.000 pasos', () {
    for (final stage in chapter3.stages.skip(barter.fromStage)) {
      for (final cost in barter.costs) {
        for (final r in cost.cost) {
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
}
