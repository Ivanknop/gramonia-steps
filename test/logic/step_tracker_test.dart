import 'package:rpg/data/juego.dart';
import 'package:rpg/logic/step_state.dart';
import 'package:rpg/logic/step_tracker.dart';
import 'package:test/test.dart';

void main() {
  const tracker = StepTracker();
  final day1 = DateTime(2026, 11, 22, 10);
  final day1Later = DateTime(2026, 11, 22, 23, 59);
  final day2 = DateTime(2026, 11, 23, 9);

  StepState started(int reading) =>
      tracker.applyReading(const StepState.initial(), reading, day1);

  test('la primera lectura da 0 pasos y queda como base', () {
    final s = started(12345);
    expect(s.lastReading, 12345);
    expect(s.totalSteps, 0);
    expect(s.todaySteps, 0);
    expect(s.todayDate, '2026-11-22');
  });

  test('las lecturas que suben suman la diferencia', () {
    var s = started(100);
    s = tracker.applyReading(s, 150, day1);
    s = tracker.applyReading(s, 400, day1Later);
    expect(s.totalSteps, 300);
    expect(s.todaySteps, 300);
    expect(s.lastReading, 400);
  });

  test('una lectura igual a la anterior no cambia nada', () {
    final s = tracker.applyReading(started(100), 150, day1);
    expect(tracker.applyReading(s, 150, day1), s);
  });

  test('una lectura menor (reinicio) suma la lectura completa', () {
    var s = tracker.applyReading(started(5000), 5200, day1);
    s = tracker.applyReading(s, 30, day1);
    expect(s.totalSteps, 230);
    expect(s.todaySteps, 230);
    expect(s.lastReading, 30);
  });

  test('el cambio de día pone hoy en 0 y no toca el total', () {
    var s = tracker.applyReading(started(100), 600, day1);
    s = tracker.applyReading(s, 650, day2);
    expect(s.todayDate, '2026-11-23');
    expect(s.todaySteps, 50);
    expect(s.totalSteps, 550);
  });

  test('cambio de día y reinicio a la vez', () {
    var s = tracker.applyReading(started(1000), 1800, day1);
    s = tracker.applyReading(s, 70, day2);
    expect(s.todaySteps, 70);
    expect(s.totalSteps, 870);
    expect(s.lastReading, 70);
  });

  test('una lectura de más del tope suma solo el tope', () {
    var s = tracker.applyReading(started(100), 200, day1);
    s = tracker.applyReading(s, 200 + maxStepsPerDay + 1, day1);
    expect(s.totalSteps, 100 + maxStepsPerDay);
    expect(s.todaySteps, 100 + maxStepsPerDay);
    expect(s.lastReading, 200 + maxStepsPerDay + 1);
    // La siguiente lectura normal se cuenta desde la lectura nueva.
    s = tracker.applyReading(s, 200 + maxStepsPerDay + 11, day1);
    expect(s.totalSteps, 110 + maxStepsPerDay);
  });

  test('justo en el tope de un día, la lectura sí se suma', () {
    final s = tracker.applyReading(started(0), maxStepsPerDay, day1);
    expect(s.totalSteps, maxStepsPerDay);
  });

  test('un reinicio con más del tope suma solo el tope', () {
    var s = started(900000);
    s = tracker.applyReading(s, maxStepsPerDay + 1, day1);
    expect(s.totalSteps, maxStepsPerDay);
    expect(s.lastReading, maxStepsPerDay + 1);
  });

  test('reinicio con la lectura nueva más alta que la vieja: se sabe por la '
      'hora del arranque y suma la lectura completa', () {
    var s = started(3000);
    final boot = day1.add(const Duration(hours: 14));
    s = tracker.applyReading(s, 8000, day2, boot: boot);
    expect(s.totalSteps, 8000);
    expect(s.lastReading, 8000);
    // Las siguientes, con el mismo arranque, suman la diferencia.
    s = tracker.applyReading(s, 8500, day2, boot: boot);
    expect(s.totalSteps, 8500);
  });

  test('si el celular se prendió antes de la última lectura, no es un '
      'reinicio', () {
    final s = tracker.applyReading(
      started(3000),
      8000,
      day2,
      boot: day1.subtract(const Duration(days: 2)),
    );
    expect(s.totalSteps, 5000);
  });

  test('el arranque se compara con un margen (la hora se calcula)', () {
    final s = tracker.applyReading(
      started(3000),
      8000,
      day2,
      boot: day1.add(const Duration(seconds: 30)),
    );
    expect(s.totalSteps, 5000);
  });

  test('10 días sin abrir la app: los 50.000 pasos se suman (A2)', () {
    var s = started(1000);
    s = tracker.applyReading(s, 51000, day1.add(const Duration(days: 10)));
    expect(s.totalSteps, 50000);
    expect(s.todaySteps, 50000); // Van al día en que se abre la app.
  });

  test('el tope crece con los días: 3 días, hasta 3 veces el tope', () {
    final later = day1.add(const Duration(days: 3));
    final ok = tracker.applyReading(started(0), 3 * maxStepsPerDay, later);
    expect(ok.totalSteps, 3 * maxStepsPerDay);
    final tooMany = tracker.applyReading(
      started(0),
      3 * maxStepsPerDay + 1,
      later,
    );
    expect(tooMany.totalSteps, 3 * maxStepsPerDay);
  });

  test('aunque pase poco tiempo, el tope es de al menos un día', () {
    final s = started(0);
    expect(
      tracker.maxStepsFor(s, day1.add(const Duration(minutes: 5))),
      maxStepsPerDay,
    );
  });

  test('cada lectura guarda su hora; el botón de debug no', () {
    var s = started(0);
    expect(s.lastReadingAt, day1);
    s = tracker.applyReading(s, 50, day1Later);
    expect(s.lastReadingAt, day1Later);
    s = tracker.addDebugSteps(s, 1000, day2);
    expect(s.lastReadingAt, day1Later);
  });

  test('partidas de antes (sin hora): se cuenta desde el día guardado', () {
    const old = StepState(
      lastReading: 1000,
      totalSteps: 0,
      todaySteps: 0,
      todayDate: '2026-11-12',
    );
    // Del 12 al 22 a las 10: 10 días y 10 horas.
    expect(tracker.maxStepsFor(old, day1), greaterThan(10 * maxStepsPerDay));
    final s = tracker.applyReading(old, 51000, day1);
    expect(s.totalSteps, 50000);
  });

  test('debug suma a hoy y al total sin tocar la lectura del sensor', () {
    var s = started(100);
    s = tracker.addDebugSteps(s, debugStepBonus, day1);
    expect(s.todaySteps, debugStepBonus);
    expect(s.totalSteps, debugStepBonus);
    expect(s.lastReading, 100);
    s = tracker.applyReading(s, 130, day1);
    expect(s.totalSteps, debugStepBonus + 30);
  });

  test('debug en un día nuevo reinicia hoy primero', () {
    var s = tracker.addDebugSteps(started(0), 500, day1);
    s = tracker.addDebugSteps(s, 1000, day2);
    expect(s.todaySteps, 1000);
    expect(s.totalSteps, 1500);
  });

  group('refreshDay', () {
    late StepState s;
    setUp(() => s = tracker.applyReading(started(0), 40, day1));

    test('el mismo día no cambia nada', () {
      expect(tracker.refreshDay(s, day1Later), s);
    });

    test('al día siguiente pone hoy en 0', () {
      final r = tracker.refreshDay(s, day2);
      expect(r.todaySteps, 0);
      expect(r.totalSteps, 40);
      expect(r.lastReading, 40);
    });
  });

  group('margen de la medianoche', () {
    final justAfter = DateTime(2026, 11, 23, 0, 10);
    final afterGrace = DateTime(2026, 11, 23).add(lateStepsGrace);

    test('la primera lectura del día, en el margen: sus pasos son de ayer', () {
      var s = tracker.applyReading(started(100), 600, day1Later);
      final r = tracker.read(s, 900, justAfter);
      expect(r.late, 300);
      expect(r.state.todayDate, '2026-11-23');
      expect(r.state.todaySteps, 0);
      expect(r.state.totalSteps, 800); // El total no pierde nada.
      // La siguiente ya es de hoy, aunque siga en el margen.
      s = r.state;
      final next = tracker.read(
        s,
        950,
        justAfter.add(const Duration(minutes: 5)),
      );
      expect(next.late, 0);
      expect(next.state.todaySteps, 50);
      expect(next.state.totalSteps, 850);
    });

    test('una lectura sin pasos nuevos en el margen no gasta el margen', () {
      final s = tracker.applyReading(started(100), 600, day1Later);
      final same = tracker.read(s, 600, justAfter);
      expect(same.late, 0);
      expect(same.state.lastReadingAt, day1Later);
      final r = tracker.read(same.state, 700, justAfter);
      expect(r.late, 100);
      expect(r.state.todaySteps, 0);
      expect(r.state.lastReadingAt, justAfter);
    });

    test('pasado el margen, los pasos son de hoy', () {
      final s = tracker.applyReading(started(100), 600, day1Later);
      final r = tracker.read(s, 900, afterGrace);
      expect(r.late, 0);
      expect(r.state.todaySteps, 300);
    });

    test('si la lectura anterior es de antes de ayer, son de hoy', () {
      final s = tracker.applyReading(started(100), 600, day1Later);
      final r = tracker.read(s, 900, DateTime(2026, 11, 24, 0, 10));
      expect(r.late, 0);
      expect(r.state.todaySteps, 300);
    });

    test('una lectura de más del tope en el margen suma solo el tope, para '
        'ayer', () {
      final s = tracker.applyReading(started(100), 600, day1Later);
      final r = tracker.read(s, 600 + 10 * maxStepsPerDay, justAfter);
      expect(r.late, maxStepsPerDay);
      expect(r.state.totalSteps, 500 + maxStepsPerDay);
      expect(r.state.todaySteps, 0);
    });
  });
}
