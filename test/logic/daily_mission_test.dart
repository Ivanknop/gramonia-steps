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

  group('días sin abrir el juego (con el historial)', () {
    /// Cada día de [days] con [steps] pasos en el historial.
    int Function(String) history(Map<String, int> days) =>
        (d) => days[d] ?? 0;

    /// Abre el juego el día [date]: revisa los días sin abrir y arma la de
    /// hoy.
    (MissionState, PastMissions?) open(
      MissionState s,
      String date,
      Map<String, int> days,
    ) {
      final (caught, past) = engine.catchUp(s, date, history(days));
      return (engine.refresh(caught, date), past);
    }

    final mission3 = engine.missionFor('2026-12-03', 2);

    test('un día sin abrir con los pasos cumplidos: la racha sigue', () {
      var s = doneOn(empty, '2026-12-01');
      s = doneOn(s, '2026-12-02');
      final (today, past) = open(s, '2026-12-04', {
        '2026-12-03': mission3.steps,
      });
      expect(today.streak, 3);
      expect(today.today!.date, '2026-12-04');
      expect(past!.coins, mission3.coins);
      expect(past.onlyYesterday, isTrue);
    });

    test('un día sin abrir sin cumplir: la racha vuelve a 0', () {
      var s = doneOn(empty, '2026-12-01');
      s = doneOn(s, '2026-12-02');
      final (today, past) = open(s, '2026-12-04', {
        '2026-12-03': mission3.steps - 1,
      });
      expect(today.streak, 0);
      expect(past, isNull);
    });

    test('la misión de ayer creada y no cumplida: se mira el historial', () {
      var s = doneOn(empty, '2026-12-02');
      s = engine.refresh(s, '2026-12-03'); // Se abrió, pero faltaron pasos.
      final need = s.today!.steps;
      final (today, past) = open(s, '2026-12-04', {'2026-12-03': need});
      expect(today.streak, 2);
      expect(past!.coins, s.today!.coins);
      expect(past.onlyYesterday, isTrue);
      // Sin los pasos, se corta como siempre.
      expect(open(s, '2026-12-04', {'2026-12-03': need - 1}).$1.streak, 0);
    });

    test('la especial de 6.000 en un día sin abrir', () {
      var s = empty;
      for (var d = 1; d <= 6; d++) {
        s = doneOn(s, '2026-12-0$d');
      }
      expect(s.streak, 6);
      // El 7 toca la especial: 6.000 pasos (con 5.999 no alcanza).
      expect(open(s, '2026-12-08', {'2026-12-07': 5999}).$1.streak, 0);
      final (today, past) = open(s, '2026-12-08', {'2026-12-07': 6000});
      expect(today.streak, 7);
      expect(past!.coins, missionRules.bigCoins);
      expect(today.today!.big, isFalse); // El 8, una común.
    });

    test('varios días: se cobra todo junto, hasta el primero sin cumplir', () {
      final s = doneOn(empty, '2026-12-01');
      final m2 = engine.missionFor('2026-12-02', 1);
      final m3 = engine.missionFor('2026-12-03', 2);
      final (today, past) = open(s, '2026-12-05', {
        '2026-12-02': m2.steps,
        '2026-12-03': m3.steps,
        '2026-12-04': 0,
      });
      expect(past!.coins, m2.coins + m3.coins);
      expect(past.onlyYesterday, isFalse);
      expect(today.streak, 0); // El 4 no se cumplió.
      // Si el 4 también se cumplió, la racha sigue.
      final m4 = engine.missionFor('2026-12-04', 3);
      final (all, past2) = open(s, '2026-12-05', {
        '2026-12-02': m2.steps,
        '2026-12-03': m3.steps,
        '2026-12-04': m4.steps,
      });
      expect(all.streak, 4);
      expect(past2!.coins, m2.coins + m3.coins + m4.coins);
    });

    test('se revisan como mucho los últimos 7 días', () {
      final s = doneOn(empty, '2026-12-01');
      final lots = {
        for (var d = 1; d <= 31; d++) '2026-12-${'$d'.padLeft(2, '0')}': 9999,
      };
      // Del 2 al 8: 7 días, se revisan.
      final (seven, past) = open(s, '2026-12-09', lots);
      expect(seven.streak, 8);
      expect(past, isNotNull);
      // Del 2 al 9: 8 días, demasiados: la racha vuelve a 0.
      final (eight, none) = open(s, '2026-12-10', lots);
      expect(eight.streak, 0);
      expect(none, isNull);
    });

    test('el mismo día no revisa nada', () {
      final s = doneOn(empty, '2026-12-02');
      expect(engine.catchUp(s, '2026-12-02', (_) => 99999), (s, null));
    });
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
