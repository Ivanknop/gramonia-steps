import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide StepState;
import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/mission_catalog.dart';
import 'package:rpg/logic/game_save.dart';
import 'package:rpg/data/capitulos.dart';
import 'package:rpg/data/textos.dart';
import 'package:rpg/logic/daily_mission.dart';
import 'package:rpg/logic/step_state.dart';
import 'package:rpg/logic/wallet.dart';
import 'package:rpg/ui/coins.dart';
import 'package:rpg/ui/home_screen.dart';
import 'package:rpg/ui/my_steps_screen.dart';
import 'package:rpg/ui/notification_controller.dart';
import 'package:rpg/services/step_history_storage.dart';
import 'package:rpg/services/step_sensor.dart';
import 'package:rpg/ui/step_controller.dart';

import '../fakes/fake_random.dart';
import '../fakes/fakes.dart';

void main() {
  late FakeStorage storage;
  late FakeClock clock;
  const engine = MissionEngine(missionRules);

  /// Hoy, con [today] pasos ya caminados (antes de abrir la app).
  void walked(int today, {String date = '2026-12-02'}) {
    storage = FakeStorage(
      StepState(
        lastReading: 1000,
        totalSteps: 20000 + today,
        todaySteps: today,
        todayDate: date,
      ),
    );
    storage.saved = storage.saved.copyWith(
      playerName: 'Regi',
      introSeen: true,
      notificationsAsked: true,
      wallet: const Wallet(coins: 100, dailyBonusDate: '2026-12-02'),
    );
    clock = FakeClock(DateTime(2026, 12, 2, 18));
  }

  StepController make({FakeSensor? sensor, Map<String, int>? history}) =>
      StepController(
        sensor: sensor ?? FakeSensor(),
        storage: storage,
        historyStorage: MemoryStepHistoryStorage(history ?? const {}),
        clock: clock,
        random: FixedRandom(1),
        saveDelay: Duration.zero,
        dailyBonus: CoinRange.none,
      );

  // Las misiones del jardín (donde empieza la partida).
  final catalog = MissionCatalog(
    capitulos,
    general: generalMissions,
    generalBig: generalBigMissions,
  );
  final pool = catalog.poolFor(const GameSave.initial('cap1'));
  final todayMission = engine
      .refresh(MissionState.initial, '2026-12-02', pool: pool)
      .today!;
  final todayTemplate = catalog.template(todayMission.template)!;

  test('al abrir, la misión del día; los pasos de antes cuentan', () async {
    walked(todayMission.steps);
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    expect(c.mission!.done, isTrue);
    expect(c.streak, 1);
    expect(c.coins, 100 + todayMission.coins);
    expect(c.coinNotices.single.kind, CoinNoticeKind.mission);
    expect(storage.saved.mission.today!.done, isTrue);
  });

  test('si faltan pasos, se cumple al caminarlos y se cobra una vez', () async {
    walked(0);
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    expect(c.mission!.done, isFalse);
    expect(c.mission, todayMission);
    await c.addDebugSteps(todayMission.steps - 1);
    expect(c.mission!.done, isFalse);
    await c.addDebugSteps(1);
    expect(c.mission!.done, isTrue);
    await c.addDebugSteps(1000);
    // Un solo premio (las otras monedas son de las tiradas del capítulo).
    expect(
      c.coinNotices.where((n) => n.kind == CoinNoticeKind.mission),
      hasLength(1),
    );
  });

  test('al día siguiente, otra misión; con la de ayer cumplida, sigue la '
      'racha', () async {
    walked(todayMission.steps);
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    clock.time = DateTime(2026, 12, 3, 9);
    c.refreshDay();
    expect(c.mission!.date, '2026-12-03');
    expect(c.mission!.done, isFalse);
    expect(c.streak, 1);
    // El 3 no se cumple; el 4, la racha vuelve a 0.
    clock.time = DateTime(2026, 12, 4, 9);
    c.refreshDay();
    expect(c.streak, 0);
  });

  test('la séptima seguida: 6.000 pasos, 200 monedas y su festejo', () async {
    walked(6000);
    storage.saved = storage.saved.copyWith(
      mission: const MissionState(
        today: DailyMission(
          date: '2026-12-01',
          steps: 3000,
          coins: 45,
          done: true,
        ),
        streak: 6,
      ),
    );
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    expect(c.mission!.big, isTrue);
    expect(c.mission!.steps, 6000);
    expect(c.streak, 7);
    expect(c.coins, 100 + 200);
    expect(c.coinNotices.single.kind, CoinNoticeKind.bigMission);
  });

  testWidgets('la tarjeta se abre sola la primera vez; el recuadro, '
      'resumido, la vuelve a abrir', (tester) async {
    walked(0);
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(controller: c, showDebug: true)),
    );
    await tester.pump();
    final detail = find.byKey(const ValueKey('mission-detail'));

    final goal = Strings.missionGoalFor(
      todayTemplate.texto.pedido,
      todayMission.steps,
    );
    // Sola, al abrir: el pedido, el premio y la racha.
    expect(detail, findsOneWidget);
    expect(find.text(goal), findsOneWidget);
    expect(find.text(todayTemplate.texto.quien), findsOneWidget);
    expect(find.text(Strings.streak(0)), findsOneWidget);
    await tester.ensureVisible(find.text(Strings.missionDetailButton));
    await tester.tap(find.text(Strings.missionDetailButton));
    await tester.pumpAndSettle();
    expect(detail, findsNothing);
    expect(c.game.mission.today!.seen, isTrue);
    // El recuadro: el título, el objetivo y quién la pidió (sin el pedido).
    final card = find.byKey(const ValueKey('mission-card'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(
        of: card,
        matching: find.text(Strings.missionGoal(todayMission.steps)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text(Strings.missionAskedBy(todayTemplate.texto.quien)),
      ),
      findsOneWidget,
    );
    expect(find.text(goal), findsNothing);
    // Al tocarlo, la tarjeta otra vez; con la x se cierra.
    await tester.tap(card);
    await tester.pump();
    expect(detail, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('notice-close')));
    await tester.pumpAndSettle();
    expect(detail, findsNothing);
    // Cumplida: el aviso del premio con el agradecimiento.
    await c.addDebugSteps(todayMission.steps);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(CoinNoticeOverlay), findsOneWidget);
    expect(
      find.text(Strings.missionReward(piedritas, todayMission.coins)),
      findsOneWidget,
    );
    expect(find.text(todayTemplate.texto.gracias), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('cumplida: el recuadro y la tarjeta lo dicen', (tester) async {
    walked(todayMission.steps);
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(controller: c, showDebug: true)),
    );
    await tester.pump();
    // Primero el aviso del premio, después la tarjeta.
    await tester.tap(find.text(Strings.coinNoticeButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mission-detail')), findsOneWidget);
    expect(
      find.text(Strings.missionDone(piedritas, todayMission.coins)),
      findsOneWidget,
    );
    expect(find.text(Strings.streak(1)), findsOneWidget);
    await tester.ensureVisible(find.text(Strings.coinNoticeButton));
    await tester.tap(find.text(Strings.coinNoticeButton));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('mission-card'));
    expect(
      find.descendant(of: card, matching: find.text(Strings.missionDoneShort)),
      findsOneWidget,
    );
  });

  testWidgets('vista una vez, al volver a abrir el juego no se abre sola', (
    tester,
  ) async {
    walked(0);
    final first = make();
    await first.start();
    first.markMissionSeen();
    await first.onPause();
    first.dispose();
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(controller: c, showDebug: true)),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('mission-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('mission-detail')), findsNothing);
  });

  testWidgets('al empezar otro día con el juego abierto, la tarjeta nueva '
      'se abre sola', (tester) async {
    walked(0);
    final c = make();
    await c.start();
    c.markMissionSeen();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(controller: c, showDebug: true)),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('mission-detail')), findsNothing);
    clock.time = DateTime(2026, 12, 3, 9);
    c.refreshDay();
    await tester.pump();
    expect(find.byKey(const ValueKey('mission-detail')), findsOneWidget);
    expect(c.mission!.date, '2026-12-03');
  });

  testWidgets('el festejo de la misión especial', (tester) async {
    walked(0);
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CoinNoticeOverlay(
            chapter: c.engine.chapter,
            notice: const CoinNotice(CoinNoticeKind.bigMission, 200),
            onDone: () {},
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('big-mission')), findsOneWidget);
    expect(find.text(Strings.bigMissionReward(piedritas, 200)), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('en "Mis pasos": la racha', (tester) async {
    walked(todayMission.steps);
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    await tester.pumpWidget(MaterialApp(home: MyStepsScreen(controller: c)));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('my-steps-streak')),
      200,
    );
    expect(find.text(Strings.streak(1)), findsOneWidget);
  });

  test('en segundo plano, la notificación avisa la misión cumplida', () {
    fakeAsync((async) {
      walked(0);
      final c = make();
      c.start();
      async.flushMicrotasks();
      final notifier = FakeNotifier();
      final n = NotificationController(
        notifier: notifier,
        prefs: FakeNotificationPrefs()..enabled = true,
        steps: c,
        delay: const Duration(seconds: 15),
      );
      n.start();
      async.flushMicrotasks();
      n.onPause();
      c.addDebugSteps(todayMission.steps);
      async.elapse(const Duration(seconds: 20));
      expect(notifier.shown, isNotEmpty);
      expect(notifier.shown.last.lines, contains(Strings.missionNotification));
      expect(notifier.shown.last.alert, isTrue);
      n.dispose();
      c.dispose();
    });
  });

  test('un día sin abrir el juego con los pasos cumplidos: la racha sigue '
      'y se cobra en un solo aviso', () async {
    final yesterday = engine.missionFor('2026-12-02', 1, pool: pool);
    walked(0, date: '2026-12-01');
    storage.saved = storage.saved.copyWith(
      mission: const MissionState(
        today: DailyMission(
          date: '2026-12-01',
          steps: 3000,
          coins: 45,
          done: true,
        ),
        streak: 1,
      ),
    );
    clock.time = DateTime(2026, 12, 3, 10);
    final c = make(history: {'2026-12-02': yesterday.steps});
    await c.start();
    addTearDown(c.dispose);
    expect(c.streak, 2); // El 1 y el 2; la de hoy, todavía sin cumplir.
    expect(c.mission!.date, '2026-12-03');
    expect(c.coins, 100 + yesterday.coins);
    expect(
      c.coinNotices.single,
      CoinNotice(
        CoinNoticeKind.missionYesterday,
        yesterday.coins,
        template: yesterday.template,
      ),
    );
    // Con la de hoy cumplida, la racha es de 3.
    await c.addDebugSteps(c.mission!.steps);
    expect(c.streak, 3);
  });

  test('sin abrir el juego, con las lecturas de fondo de ayer: la racha '
      'sigue', () async {
    final yesterday = engine.missionFor('2026-12-02', 1, pool: pool);
    walked(0, date: '2026-12-01');
    storage.saved = storage.saved.copyWith(
      steps: StepState(
        lastReading: 1000,
        lastReadingAt: DateTime(2026, 12, 1, 22),
        totalSteps: 20000,
        todaySteps: 0,
        todayDate: '2026-12-01',
      ),
      mission: const MissionState(
        today: DailyMission(
          date: '2026-12-01',
          steps: 3000,
          coins: 45,
          done: true,
        ),
        streak: 1,
      ),
    );
    clock.time = DateTime(2026, 12, 3, 10);
    // Android leyó el contador el 2 a la noche: ya estaba lo de ayer.
    final sensor = FakeSensor()
      ..background.add(
        BackgroundReading(1000 + yesterday.steps, DateTime(2026, 12, 2, 21)),
      );
    final c = make(sensor: sensor);
    await c.start();
    addTearDown(c.dispose);
    expect(c.history.days['2026-12-02'], yesterday.steps);
    expect(c.streak, 2);
    expect(c.coins, 100 + yesterday.coins);
  });

  test('los pasos de ayer que llegan pasada la medianoche cuentan para la '
      'misión de ayer', () async {
    final need = todayMission.steps;
    final sensor = FakeSensor();
    storage = FakeStorage(
      StepState(
        lastReading: 1000,
        lastReadingAt: DateTime(2026, 12, 2, 23, 50),
        totalSteps: 20000,
        todaySteps: need - 100,
        todayDate: '2026-12-02',
      ),
    );
    storage.saved = storage.saved.copyWith(
      playerName: 'Regi',
      introSeen: true,
      notificationsAsked: true,
      wallet: const Wallet(coins: 100, dailyBonusDate: '2026-12-02'),
      mission: MissionState(today: todayMission),
    );
    clock = FakeClock(DateTime(2026, 12, 3, 0, 10));
    final c = make(sensor: sensor);
    await c.start();
    addTearDown(c.dispose);
    expect(c.game.mission.today!.done, isFalse);
    sensor.emit(1000); // La base: la misma lectura de ayer.
    sensor.emit(1100); // 100 pasos de ayer, entregados a las 00:10.
    await Future<void>.delayed(Duration.zero);
    expect(c.history.days['2026-12-02'], need);
    expect(c.state.todaySteps, 0);
    expect(c.state.totalSteps, 20100);
    expect(c.game.mission.today!.done, isTrue);
    expect(c.streak, 1);
    expect(c.coins, 100 + todayMission.coins);
    // Pasado el margen, la misión de hoy y la racha sigue.
    clock.time = DateTime(2026, 12, 3, 0, 40);
    c.refreshDay();
    expect(c.mission!.date, '2026-12-03');
    expect(c.streak, 1);
  });

  test('una misión de antes de la 1.3.1 (sin plantilla) recibe una de la '
      'etapa y se guarda', () async {
    walked(0);
    storage.saved = storage.saved.copyWith(
      mission: const MissionState(
        today: DailyMission(date: '2026-12-02', steps: 3000, coins: 45),
        streak: 2,
      ),
    );
    final c = make();
    await c.start();
    addTearDown(c.dispose);
    expect(pool.normal, contains(c.missionTemplate));
    expect(c.mission!.steps, 3000);
    expect(c.streak, 2);
    expect(storage.saved.mission.today!.template, c.missionTemplate!.id);
  });

  group('Islas Celeste y Violeta con historia nueva (9-12)', () {
    /// Una partida del capítulo 2 guardada antes del cambio, en la etapa
    /// [stage], con la misión de hoy [template] (sin cumplir) y racha 5.
    GameSave oldSave(int stage, String template) {
      final json = jsonDecode(
        File('test/fixtures/partidas/v9_cap2.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final cap2 = json['chapters']['cap2'] as Map<String, dynamic>;
      cap2['stageIndex'] = stage;
      cap2['stepsInStage'] = 0;
      cap2['inventory'] = <String, int>{};
      cap2['sinceLast'] = <String, int>{};
      json['steps']['todayDate'] = '2026-12-02';
      json['steps']['todaySteps'] = 0;
      json['wallet']['dailyBonusDate'] = '2026-12-02';
      json['wallet']['notices'] = [
        {'kind': 'missionYesterday', 'amount': 45, 'template': template},
      ];
      json['mission'] = {
        'today': {
          'date': '2026-12-02',
          'steps': 3000,
          'coins': 45,
          'big': false,
          'done': false,
          'template': template,
        },
        'streak': 5,
      };
      return GameSave.decode(
        jsonEncode(json),
        campaign: capitulos,
        welcomeBonus: welcomeBonus,
        random: Random(1),
      );
    }

    Future<StepController> open(GameSave game) async {
      walked(0);
      storage.saved = game;
      final c = make();
      await c.start();
      addTearDown(c.dispose);
      return c;
    }

    test('con la Celeste ganada y la misión de un duendecillo: la '
        'recompensa con su nombre nuevo, la misión renombrada y la racha '
        'igual', () async {
      final game = oldSave(5, 'mision_duendecillos_baile');
      final c = await open(game);
      final rewards = c.engine.rewardsEarned(c.game.chapter);
      expect(rewards[4].id, 'fiesta_olas');
      expect(rewards[4].name, recompensaFiesta);
      expect(c.missionTemplate!.id, 'mision_sirenhadas_baile');
      expect(c.missionCharacter!.id, 'sirenhadas');
      expect(c.mission!.steps, 3000);
      expect(c.streak, 5);
      expect(
        catalog.template(c.game.wallet.notices.single.template)!.id,
        'mision_sirenhadas_baile',
      );
    });

    test('con la misión de la princesa: sale otra de la etapa actual y la '
        'racha sigue', () async {
      final game = oldSave(6, 'mision_princesa_peine');
      final c = await open(game);
      final violeta = c.engine.chapter.stages[6];
      expect(violeta.id, 'isla_violeta');
      expect(violeta.missions, contains(c.missionTemplate));
      expect(c.mission!.steps, 3000);
      expect(c.streak, 5);
      expect(c.engine.rewardsEarned(c.game.chapter)[4].id, 'fiesta_olas');
    });

    test('cada id renombrado lleva a una plantilla que existe', () {
      for (final MapEntry(:key, :value) in capitulos.chapters.expand(
        (ch) => ch.renamedMissions.entries,
      )) {
        expect(catalog.all.map((t) => t.id), isNot(contains(key)));
        expect(catalog.template(key)?.id, value, reason: key);
      }
    });
  });
}
