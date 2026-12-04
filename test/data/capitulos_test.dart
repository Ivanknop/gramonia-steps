import 'package:rpg/data/capitulos.dart';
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
          expect(chapter.usesOf(item.id), isNotEmpty, reason: item.id);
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
