import 'dart:math';

import 'chapter.dart';
import 'chapter_engine.dart';
import 'game_save.dart';

/// Lo que pasó al sumar pasos a la partida.
class CampaignAdvance {
  const CampaignAdvance(this.game, this.chapter, this.events, this.coins);

  /// La partida con los pasos sumados (y en el capítulo siguiente, si el
  /// actual terminó).
  final GameSave game;

  /// El capítulo donde pasaron [events].
  final Chapter chapter;
  final List<ChapterEvent> events;
  final int coins;
}

/// Los capítulos del juego, en orden (los datos están en
/// lib/data/capitulos.dart). Al terminar uno, la partida pasa al siguiente.
class Campaign {
  const Campaign(this.chapters);

  final List<Chapter> chapters;

  Chapter get first => chapters.first;

  bool contains(String id) => chapters.any((c) => c.id == id);

  Chapter chapter(String id) => chapters.firstWhere(
    (c) => c.id == id,
    orElse: () => throw ArgumentError('Capítulo desconocido: $id'),
  );

  ChapterEngine engine(String id) => ChapterEngine(chapter(id));

  /// Número del capítulo (0 = el primero).
  int indexOf(String id) => chapters.indexWhere((c) => c.id == id);

  /// El capítulo que viene después de [id], o null si es el último.
  Chapter? after(String id) {
    final i = indexOf(id);
    return i < 0 || i + 1 >= chapters.length ? null : chapters[i + 1];
  }

  /// Capítulos empezados, en orden, hasta el actual (para la bolsa).
  List<Chapter> started(GameSave game) => [
    for (final c in chapters.take(indexOf(game.chapterId) + 1))
      if (c.id == game.chapterId || game.progressOf(c.id) != null) c,
  ];

  /// Si el capítulo actual terminó y hay otro, la partida pasa al
  /// siguiente, en su etapa 0 y con 0 pasos (o donde había quedado, si ya
  /// estaba empezado).
  GameSave moveOn(GameSave game) {
    var current = game;
    while (engine(current.chapterId).isFinished(current.chapter)) {
      final next = after(current.chapterId);
      if (next == null) break;
      current = current.startChapter(
        next.id,
        current.progressOf(next.id) ?? ChapterEngine(next).start(),
      );
    }
    return current;
  }

  /// Suma [steps] al capítulo actual. Si con eso termina, la partida pasa
  /// al siguiente; los pasos que sobran no cuentan para el capítulo nuevo.
  /// [today] es el día en que aparece un escarabajo.
  CampaignAdvance advance(
    GameSave game,
    int steps,
    Random random, {
    String today = '',
  }) {
    final engine = this.engine(game.chapterId);
    final advance = engine.advance(game.chapter, steps, random, today: today);
    final next = moveOn(
      game.copyWith(
        chapter: advance.progress,
        wallet: game.wallet.add(advance.coins),
      ),
    );
    return CampaignAdvance(next, engine.chapter, advance.events, advance.coins);
  }
}
