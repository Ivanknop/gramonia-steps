import 'dart:math';

import '../data/juego.dart' as data;
import 'clock.dart';
import 'step_state.dart';

/// Reglas para convertir lecturas del sensor en pasos de hoy y total.
class StepTracker {
  const StepTracker({
    this.maxStepsPerDay = data.maxStepsPerDay,
    this.lateGrace = data.lateStepsGrace,
  });

  /// Tope de pasos por día transcurrido desde la última lectura.
  final int maxStepsPerDay;

  /// Margen de la medianoche ([data.lateStepsGrace]).
  final Duration lateGrace;

  /// Cuántos pasos puede traer de golpe una lectura que llega en [now]:
  /// [maxStepsPerDay] por día desde la anterior (ver docs/codigo.md).
  int maxStepsFor(StepState state, DateTime now) {
    final since = state.lastReadingAt ?? _dayStart(state.todayDate);
    if (since == null) return maxStepsPerDay;
    final days = now.difference(since).inMinutes / Duration.minutesPerDay;
    return (maxStepsPerDay * max(1.0, days)).ceil();
  }

  static DateTime? _dayStart(String date) => DateTime.tryParse(date);

  /// Aplica una lectura de TYPE_STEP_COUNTER (pasos desde el último reinicio).
  StepState applyReading(StepState state, int reading, DateTime now) =>
      read(state, reading, now).state;

  /// Como [applyReading], pero si es la primera lectura del día, llega
  /// dentro de [lateGrace] y la anterior fue de ayer, sus pasos son de ayer:
  /// van al total, no a los de hoy, y vuelven en `late` (para el historial).
  ({StepState state, int late}) read(
    StepState state,
    int reading,
    DateTime now,
  ) {
    final next = _apply(state, reading, now);
    final at = state.lastReadingAt;
    final yesterday = dateKey(now.subtract(lateGrace));
    final isLate =
        at != null && yesterday != dateKey(now) && dateKey(at) == yesterday;
    if (!isLate) return (state: next, late: 0);
    final today = refreshDay(state, now).todaySteps;
    final late = next.todaySteps - today;
    return (
      // Sin pasos nuevos (por ejemplo, la lectura de al abrir), la hora no
      // cambia: la próxima en el margen también puede traer pasos de ayer.
      state: late == 0
          ? StepState(
              lastReading: next.lastReading,
              totalSteps: next.totalSteps,
              todaySteps: today,
              todayDate: next.todayDate,
              lastReadingAt: at,
            )
          : next.copyWith(todaySteps: today),
      late: late,
    );
  }

  StepState _apply(StepState state, int reading, DateTime now) {
    // El tope se calcula con el estado de antes de cambiar de día.
    final limit = maxStepsFor(state, now);
    final current = refreshDay(state, now).copyWith(lastReadingAt: now);
    final last = current.lastReading;

    final int delta;
    if (last == null) {
      delta = 0; // Primera lectura: solo es la base.
    } else if (reading >= last) {
      delta = reading - last;
    } else {
      delta = reading; // El celular se reinició: el sensor volvió a cero.
    }

    if (delta > limit) {
      // Lectura absurda: no se suma, solo se toma como base nueva.
      return current.copyWith(lastReading: reading);
    }

    return current.copyWith(
      lastReading: reading,
      totalSteps: current.totalSteps + delta,
      todaySteps: current.todaySteps + delta,
    );
  }

  /// Suma pasos a mano (botón de debug). No toca la lectura del sensor.
  StepState addDebugSteps(StepState state, int steps, DateTime now) {
    final current = refreshDay(state, now);
    return current.copyWith(
      totalSteps: current.totalSteps + steps,
      todaySteps: current.todaySteps + steps,
    );
  }

  /// Si cambió el día, pone en cero los pasos de hoy. El total no cambia.
  StepState refreshDay(StepState state, DateTime now) {
    final today = dateKey(now);
    if (state.todayDate == today) return state;
    return state.copyWith(todaySteps: 0, todayDate: today);
  }
}
