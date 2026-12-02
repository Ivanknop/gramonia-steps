import 'dart:math';

import 'package:rpg/data/capitulos.dart';
import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/daily_mission.dart';
import 'package:rpg/logic/game_save.dart';
import 'package:test/test.dart';

void main() {
  const engine = MissionEngine(missionRules);
  const empty = MissionState.initial;

  /// Cumple la misión de [date] con todos los pasos que pide.
  MissionState doneOn(MissionState s, String date) {
    final fresh = engine.refresh(s, date);
    return engine.check(fresh, date, fresh.today!.steps).$1;
  }

  test('una misión común: de 2.000 a 4.000 pasos, de a 500', () {
    final seen = <int>{};
    var day = DateTime(2026, 12, 1);
    for (var i = 0; i < 200; i++) {
      final date =
          '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
          '${'${day.day}'.padLeft(2, '0')}';
      final m = engine.refresh(empty, date).today!;
      expect(m.steps, inInclusiveRange(2000, 4000));
      expect(m.steps % 500, 0);
      expect(m.big, isFalse);
      seen.add(m.steps);
      day = day.add(const Duration(days: 1));
    }
    expect(seen, {2000, 2500, 3000, 3500, 4000});
  });

  test('la misión sale de la fecha: abrir y cerrar no la cambia', () {
    final a = engine.refresh(empty, '2026-12-02');
    final b = engine.refresh(empty, '2026-12-02');
    expect(a, b);
    expect(engine.refresh(a, '2026-12-02'), same(a));
  });

  test('el premio va de 30 a 60 monedas según los pasos', () {
    expect(missionRules.coinsFor(2000), 30);
    expect(missionRules.coinsFor(3000), 45);
    expect(missionRules.coinsFor(4000), 60);
  });

  test('se cumple con los pasos del día, una sola vez', () {
    final s = engine.refresh(empty, '2026-12-02');
    final need = s.today!.steps;
    expect(engine.check(s, '2026-12-02', need - 1).$2, isNull);
    final (done, reward) = engine.check(s, '2026-12-02', need);
    expect(reward!.coins, missionRules.coinsFor(need));
    expect(reward.big, isFalse);
    expect(done.today!.done, isTrue);
    expect(done.streak, 1);
    expect(engine.check(done, '2026-12-02', need * 2).$2, isNull);
  });

  test('si se atrasa la fecha del celular, no se regenera', () {
    final s = doneOn(empty, '2026-12-02');
    expect(engine.refresh(s, '2026-12-01'), same(s));
  });

  test('un día sin cumplir (o sin abrir la app): la racha vuelve a 0', () {
    var s = doneOn(empty, '2026-12-01');
    s = doneOn(s, '2026-12-02');
    expect(s.streak, 2);
    // El 3 no se cumplió.
    s = engine.refresh(s, '2026-12-03');
    expect(s.streak, 2);
    s = engine.refresh(s, '2026-12-04');
    expect(s.streak, 0);
    // Un día salteado entero también corta la racha.
    s = doneOn(s, '2026-12-04');
    expect(engine.refresh(s, '2026-12-06').streak, 0);
  });

  test('el séptimo día seguido: 6.000 pasos y 200 monedas; y cada 7', () {
    var s = empty;
    var day = DateTime(2026, 12, 25); // Cruza el fin de año.
    final bigDays = <int>[];
    for (var n = 1; n <= 21; n++) {
      final date =
          '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
          '${'${day.day}'.padLeft(2, '0')}';
      s = engine.refresh(s, date);
      if (s.today!.big) {
        bigDays.add(n);
        expect(s.today!.steps, 6000);
        expect(s.today!.coins, 200);
      }
      final (next, reward) = engine.check(s, date, s.today!.steps);
      expect(reward!.big, s.today!.big);
      s = next;
      expect(s.streak, n);
      day = day.add(const Duration(days: 1));
    }
    expect(bigDays, [7, 14, 21]);
  });

  test('el azar se puede inyectar', () {
    final fixed = MissionEngine(missionRules, randomFor: (_) => Random(1));
    final other = MissionEngine(missionRules, randomFor: (_) => Random(1));
    expect(
      fixed.refresh(empty, '2026-12-02'),
      other.refresh(empty, '2026-12-02'),
    );
  });

  test('se guarda en la partida y se vuelve a leer', () {
    final game = const GameSave.initial('cap1')
        .copyWith(mission: doneOn(empty, '2026-12-02'));
    final read = GameSave.decode(
      game.encode(),
      campaign: capitulos,
      welcomeBonus: welcomeBonus,
    );
    expect(read.mission, game.mission);
    expect(read.mission.streak, 1);
  });
}
