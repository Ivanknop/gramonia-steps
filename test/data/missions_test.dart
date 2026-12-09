import 'dart:io';

import 'package:rpg/data/capitulos.dart';
import 'package:rpg/data/chapter3.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/chapter_progress.dart';
import 'package:rpg/logic/daily_mission.dart';
import 'package:rpg/logic/game_save.dart';
import 'package:rpg/logic/mission_catalog.dart';
import 'package:rpg/logic/story.dart';
import 'package:test/test.dart';

void main() {
  const engine = MissionEngine(missionRules);
  const catalog = MissionCatalog(
    capitulos,
    general: generalMissions,
    generalBig: generalBigMissions,
  );

  /// La partida en la etapa [stage] del capítulo [chapter].
  GameSave at(String chapter, int stage) => GameSave(
    steps: GameSave.initial('cap1').steps,
    chapterId: chapter,
    chapter: ChapterProgress(
      stageIndex: stage,
      stepsInStage: 0,
      inventory: const {},
      sinceLast: const {},
    ),
  );

  test('cada etapa de cada capítulo tiene al menos 4 misiones', () {
    for (final c in capitulos.chapters) {
      for (final s in c.stages) {
        expect(s.missions.length, greaterThanOrEqualTo(4), reason: s.id);
      }
      expect(c.bigMissions.length, greaterThanOrEqualTo(2), reason: c.id);
    }
    expect(generalMissions.length, greaterThanOrEqualTo(4));
    expect(generalBigMissions, isNotEmpty);
  });

  test('todas tienen quién, pedido y agradecimiento, y su id no se repite', () {
    final ids = <String>{};
    for (final t in catalog.all) {
      expect(ids.add(t.id), isTrue, reason: 'repetido: ${t.id}');
      expect(t.id, startsWith('mision_'));
      for (final texto in [t.texto.quien, t.texto.pedido, t.texto.gracias]) {
        expect(texto.trim(), isNotEmpty, reason: t.id);
        // Las variantes de género, bien cerradas.
        for (final g in [...Genero.values, null]) {
          expect(conGenero(texto, g), isNot(contains('{')), reason: t.id);
        }
      }
      // La tarjeta suma ": caminá N pasos.".
      expect(t.texto.pedido, isNot(endsWith('.')), reason: t.id);
    }
  });

  test('el dibujo de quien pide ayuda existe', () {
    for (final t in catalog.all) {
      if (t.character == null) continue;
      final c = catalog.character(t);
      expect(c, isNotNull, reason: '${t.id}: ${t.character}');
      // Los dibujos del capítulo 3 están en camino (check_art los lista).
      if (_cap3.contains(t.id) || _pendientes.contains(t.id)) continue;
      expect(File(c!.image).existsSync(), isTrue, reason: c.image);
    }
  });

  test('si no hay personaje, el dibujo sale de un objeto', () {
    final t = catalog.template('mision_monos_bananas');
    final c = catalog.character(t);
    expect(c?.image, 'assets/items/mono_azul.webp');
    expect(
      catalog.character(catalog.template('mision_papa_viaje'))?.image,
      'assets/characters/papa.webp',
    );
  });

  test('la misma fecha da siempre la misma plantilla', () {
    final pool = catalog.poolFor(at('cap1', 3));
    for (final date in ['2026-12-02', '2027-01-15', '2027-03-30']) {
      final a = engine.refresh(MissionState.initial, date, pool: pool);
      final b = engine.refresh(MissionState.initial, date, pool: pool);
      expect(a.today!.template, isNotNull);
      expect(a.today!.template, b.today!.template);
    }
  });

  test('los pasos de cada día son los mismos que antes de las plantillas', () {
    final pool = catalog.poolFor(at('cap2', 4));
    for (var d = 1; d <= 28; d++) {
      final date = '2027-02-${'$d'.padLeft(2, '0')}';
      expect(
        engine.missionFor(date, 0, pool: pool).steps,
        engine.missionFor(date, 0).steps,
      );
    }
  });

  test('la misión es de la etapa donde va Sofía (también en su tramo)', () {
    for (final c in capitulos.chapters) {
      for (var i = 0; i < c.stages.length; i++) {
        final pool = catalog.poolFor(at(c.id, i));
        expect(pool.normal, c.stages[i].missions);
        expect(pool.big, c.bigMissions);
        final m = engine.missionFor('2026-12-02', 0, pool: pool);
        expect(c.stages[i].missions.map((t) => t.id), contains(m.template));
      }
    }
  });

  test('con el último capítulo terminado, las generales', () {
    final last = capitulos.chapters.last;
    final pool = catalog.poolFor(at(last.id, last.stages.length));
    expect(pool.normal, generalMissions);
    expect(pool.big, generalBigMissions);
  });

  test('la especial usa las suyas', () {
    final pool = catalog.poolFor(at('cap1', 2));
    final ids = pool.big.map((t) => t.id);
    for (var d = 1; d <= 20; d++) {
      final m = engine.missionFor(
        '2026-12-${'$d'.padLeft(2, '0')}',
        missionRules.bigEvery - 1,
        pool: pool,
      );
      expect(m.big, isTrue);
      expect(ids, contains(m.template));
    }
  });

  test('no repite la del día anterior', () {
    final pool = catalog.poolFor(at('cap1', 0));
    var s = MissionState.initial;
    var day = DateTime(2026, 12, 1);
    for (var i = 0; i < 60; i++) {
      final date = dateKeyOf(day);
      final before = s.today?.template;
      s = engine.check(engine.refresh(s, date, pool: pool), date, 99999).$1;
      expect(s.today!.template, isNot(before), reason: date);
      day = DateTime(day.year, day.month, day.day + 1);
    }
  });

  test('en una semana hay variedad', () {
    final pool = catalog.poolFor(at('cap1', 3));
    final seen = {
      for (var d = 1; d <= 7; d++)
        engine.missionFor('2026-12-0$d', 0, pool: pool).template,
    };
    expect(seen.length, greaterThanOrEqualTo(3));
  });

  test('una misión de antes, sin plantilla: sale una de la etapa', () {
    final pool = catalog.poolFor(at('cap2', 2));
    const old = DailyMission(date: '2026-12-02', steps: 3000, coins: 45);
    final m = engine.withTemplateFrom(old, pool);
    expect(pool.normal.map((t) => t.id), contains(m.template));
    expect(m.steps, 3000);
    expect(engine.withTemplateFrom(old, pool), m);
  });
}

String dateKeyOf(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

/// Misiones del capítulo 2 con dibujo en camino (check_art los lista).
const _pendientes = {'mision_capeloba_violeta_remo'};

/// Misiones del capítulo 3: sus dibujos todavía pueden faltar.
final _cap3 = {
  for (final s in chapter3.stages) ...s.missions.map((m) => m.id),
  ...chapter3.bigMissions.map((m) => m.id),
};
