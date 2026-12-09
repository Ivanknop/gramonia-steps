import 'package:rpg/data/capitulos.dart';
import 'package:rpg/logic/chapter.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:test/test.dart';

import '../fakes/fake_random.dart';

void main() {
  for (final chapter in capitulos.chapters) {
    group('capítulo ${chapter.id}', () {
      final engine = ChapterEngine(chapter);

      test('todos los objetos aparecen en alguna etapa y sirven para algo', () {
        for (final item in chapter.items) {
          expect(chapter.stageWhereFound(item.id), isNotNull, reason: item.id);
          // Sirve en una etapa, para pagarle al escarabajo o para una pista.
          final pays = {
            for (final c in chapter.barter?.costs ?? const <BarterCost>[])
              for (final r in c.cost) r.item,
          };
          final clues = {for (final c in chapter.clues) ?c.item};
          expect(
            chapter.usesOf(item.id).isNotEmpty ||
                pays.contains(item.id) ||
                clues.contains(item.id),
            isTrue,
            reason: item.id,
          );
        }
      });

      test('con suerte total (todo sale) termina y da cada recompensa', () {
        final r = engine.advanceAll(engine.start(), 1000000, FixedRandom(0));
        expect(engine.isFinished(r.progress), isTrue);
        expect(
          r.events.whereType<StageCompleted>().map((e) => e.stage.id),
          chapter.stages.map((s) => s.id),
        );
      });

      test('con mala suerte total, la garantía y los canjes lo terminan', () {
        final r = engine.advanceAll(
          engine.start(),
          1000000,
          FixedRandom(999999),
        );
        expect(engine.isFinished(r.progress), isTrue);
      });
    });
  }
}
