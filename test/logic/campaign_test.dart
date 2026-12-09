import 'dart:math';

import 'package:rpg/data/capitulos.dart';
import 'package:rpg/data/chapter1.dart';
import 'package:rpg/data/chapter2.dart';
import 'package:rpg/data/chapter3.dart';
import 'package:rpg/logic/chapter_engine.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/game_save.dart';
import 'package:rpg/logic/wallet.dart';
import 'package:test/test.dart';

import '../fakes/fake_random.dart';

void main() {
  const fresh = GameSave.initial('cap1');

  /// En el barco, con todo menos el ancla.
  final almostSailing = fresh.copyWith(
    chapter: ChapterProgress(
      stageIndex: chapter1.stages.length - 1,
      stepsInStage: 5000,
      inventory: const {'madera': 1, 'clavos': 1, 'cuerdas': 1, 'bandera': 1},
      sinceLast: const {},
    ),
    wallet: const Wallet(coins: 30),
  );

  test('los capítulos, en orden, con id únicos', () {
    expect(capitulos.chapters.map((c) => c.id), ['cap1', 'cap2', 'cap3']);
    expect(capitulos.first, chapter1);
    expect(capitulos.after('cap1'), chapter2);
    expect(capitulos.after('cap2'), chapter3);
    expect(capitulos.after('cap3'), isNull);
    expect(capitulos.indexOf('cap2'), 1);
    expect(() => capitulos.chapter('cap9'), throwsArgumentError);
  });

  test('dentro de un capítulo, avanza como su motor', () {
    final r = capitulos.advance(fresh, 300, Random(3));
    final alone = const ChapterEngine(chapter1)
        .advance(fresh.chapter, 300, Random(3));
    expect(r.game.chapterId, 'cap1');
    expect(r.game.chapter, alone.progress);
    expect(r.chapter, chapter1);
  });

  test(
    'al zarpar el barco empieza el capítulo 2, sin los pasos que sobran',
    () {
      // El ancla sale a los 100 pasos; sobran 1.900.
      final r = capitulos.advance(almostSailing, 2000, FixedRandom(0));
      expect(r.chapter, chapter1); // Los eventos son del capítulo 1.
      expect(r.events.whereType<ChapterCompleted>(), hasLength(1));
      expect(r.game.chapterId, 'cap2');
      expect(r.game.chapter, const ChapterEngine(chapter2).start());
      expect(r.game.chapter.stepsInStage, 0);
      expect(r.game.introSeen, isFalse);
      // El capítulo 1 queda guardado, terminado.
      final cap1 = r.game.progressOf('cap1')!;
      expect(const ChapterEngine(chapter1).isFinished(cap1), isTrue);
      expect(cap1.count('ancla'), 1);
      expect(r.game.wallet.coins, 30 + r.coins);
    },
  );

  test('los capítulos empezados, para la bolsa', () {
    expect(capitulos.started(fresh), [chapter1]);
    final sailed = capitulos.advance(almostSailing, 100, FixedRandom(0)).game;
    expect(capitulos.started(sailed), [chapter1, chapter2]);
  });

  test('con el último capítulo terminado, los pasos ya no cambian nada', () {
    final done = fresh.startChapter(
      'cap3',
      ChapterProgress(
        stageIndex: chapter3.stages.length,
        stepsInStage: 0,
        inventory: const {},
        sinceLast: const {},
      ),
    );
    final r = capitulos.advance(done, 5000, Random(1));
    expect(r.events, isEmpty);
    expect(r.game, done);
  });

  test('si el capítulo no terminó, moveOn no cambia nada', () {
    expect(capitulos.moveOn(almostSailing), almostSailing);
  });
}
