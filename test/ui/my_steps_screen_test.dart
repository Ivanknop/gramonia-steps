import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpg/services/step_history_storage.dart';
import 'package:rpg/data/textos.dart';
import 'package:rpg/ui/my_steps_screen.dart';
import 'package:rpg/ui/step_controller.dart';

import '../fakes/fakes.dart';

void main() {
  testWidgets('muestra la semana, el mes y los meses', (tester) async {
    final controller = StepController(
      sensor: FakeSensor(),
      storage: FakeStorage(),
      clock: FakeClock(DateTime(2026, 11, 23, 10)),
      historyStorage: MemoryStepHistoryStorage({
        '2026-11-22': 4321,
        '2026-11-02': 1000,
        '2026-09-10': 777,
      }),
    );
    await controller.start();
    await tester.pumpWidget(
      MaterialApp(home: MyStepsScreen(controller: controller)),
    );

    expect(find.text(Strings.lastSevenDays), findsOneWidget);
    expect(find.text('4.321'), findsOneWidget);
    expect(find.text(Strings.periodTotal(4321)), findsOneWidget);

    await tester.tap(find.text(Strings.periodMonth));
    await tester.pump();
    expect(find.text('Noviembre 2026'), findsOneWidget);
    expect(find.text(Strings.weekOfMonth(4)), findsOneWidget);
    expect(find.text(Strings.periodTotal(5321)), findsOneWidget);

    await tester.tap(find.text(Strings.periodMonths));
    await tester.pump();
    expect(find.text(Strings.monthShort(9)), findsOneWidget);
    expect(find.text(Strings.periodTotal(6098)), findsOneWidget);

    controller.dispose();
  });

  testWidgets('con las flechas se mira hacia atrás, hasta el primer día', (
    tester,
  ) async {
    final controller = StepController(
      sensor: FakeSensor(),
      storage: FakeStorage(),
      clock: FakeClock(DateTime(2026, 11, 23, 10)),
      historyStorage: MemoryStepHistoryStorage({
        '2026-11-22': 4321,
        '2026-11-10': 1500,
        '2026-04-02': 800,
      }),
    );
    await controller.start();
    await tester.pumpWidget(
      MaterialApp(home: MyStepsScreen(controller: controller)),
    );
    final back = find.byKey(const ValueKey('history-back'));
    final forward = find.byKey(const ValueKey('history-forward'));
    IconButton button(Finder f) => tester.widget<IconButton>(f);

    // Semana: hoy no se puede ir hacia adelante.
    expect(button(forward).onPressed, isNull);
    await tester.tap(back);
    await tester.pump();
    expect(find.text('Del 10 al 16 de noviembre'), findsOneWidget);
    expect(find.text(Strings.periodTotal(1500)), findsOneWidget);
    await tester.tap(back);
    await tester.pump();
    expect(find.text('Del 3 al 9 de noviembre'), findsOneWidget);
    await tester.tap(forward);
    await tester.tap(forward);
    await tester.pump();
    expect(find.text(Strings.lastSevenDays), findsOneWidget);

    // Mes: hasta abril, el primer día guardado. Antes no hay nada.
    await tester.tap(find.text(Strings.periodMonth));
    await tester.pump();
    for (var i = 0; i < 7; i++) {
      await tester.tap(back);
      await tester.pump();
    }
    expect(find.text('Abril 2026'), findsOneWidget);
    expect(find.text(Strings.periodTotal(800)), findsOneWidget);
    expect(button(back).onPressed, isNull);

    // Meses: de a 6; cambiar de pestaña vuelve al presente.
    await tester.tap(find.text(Strings.periodMonths));
    await tester.pump();
    expect(find.text(Strings.lastMonths(6)), findsOneWidget);
    await tester.tap(back);
    await tester.pump();
    expect(find.text('De diciembre de 2025 a mayo de 2026'), findsOneWidget);
    expect(button(back).onPressed, isNull);

    controller.dispose();
  });

  testWidgets('sin días de antes, no se puede ir hacia atrás', (tester) async {
    final controller = StepController(
      sensor: FakeSensor(),
      storage: FakeStorage(),
      clock: FakeClock(DateTime(2026, 11, 23, 10)),
      historyStorage: MemoryStepHistoryStorage({'2026-11-22': 4321}),
    );
    await controller.start();
    await tester.pumpWidget(
      MaterialApp(home: MyStepsScreen(controller: controller)),
    );
    final back = find.byKey(const ValueKey('history-back'));
    expect(tester.widget<IconButton>(back).onPressed, isNull);
    controller.dispose();
  });
}
