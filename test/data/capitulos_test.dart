import 'dart:math';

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

      /// Camina de a 1.000 pasos, entra a cada etapa y compra en la tienda
      /// de los escarabajos solo lo que no sale caminando (el fuego).
      ({bool finished, List<ChapterEvent> events}) play(Random r) {
        var p = engine.start();
        final events = <ChapterEvent>[];
        for (var i = 0; i < 1000 && !engine.isFinished(p); i++) {
          final a = engine.advance(engine.enter(p), 1000, r);
          events.addAll(a.events);
          p = engine.enter(a.progress);
          final stage = engine.currentStage(p);
          final sold = stage?.beetleShop?.item;
          while (engine.canBuyFromBeetles(p) &&
              !stage!.spawns.any((s) => s.items.contains(sold))) {
            final b = engine.buyFromBeetles(p, r);
            events.addAll(b.events);
            p = engine.enter(b.progress);
          }
        }
        return (finished: engine.isFinished(p), events: events);
      }

      test('con suerte total (todo sale) termina y da cada recompensa', () {
        final r = play(FixedRandom(0));
        expect(r.finished, isTrue);
        expect(
          r.events.whereType<StageCompleted>().map((e) => e.stage.id),
          chapter.stages.map((s) => s.id),
        );
      });

      test('con mala suerte total, la garantía y los canjes lo terminan', () {
        expect(play(FixedRandom(999999)).finished, isTrue);
      });
    });
  }
}
