import 'dart:math';

import 'package:gramonia_core/logica.dart';

import '../data/juego.dart' as data;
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

  /// Margen para comparar la última lectura con el arranque del celular
  /// (la hora del arranque se calcula y puede correrse unos milisegundos).
  static const rebootMargin = Duration(minutes: 1);

  /// Aplica una lectura de TYPE_STEP_COUNTER (pasos desde el último reinicio).
  /// [boot]: cuándo se prendió el celular, si se sabe.
  StepState applyReading(
    StepState state,
    int reading,
    DateTime now, {
    DateTime? boot,
  }) => read(state, reading, now, boot: boot).state;

  /// Como [applyReading], pero los pasos que cuentan para ayer (dentro de
  /// [lateGrace]) van al total, no a los de hoy, y vuelven en `late`.
  ({StepState state, int late}) read(
    StepState state,
    int reading,
    DateTime now, {
    DateTime? boot,
  }) {
    final next = _apply(state, reading, now, boot);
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

  /// Si el celular se reinició desde la última lectura: el sensor volvió a
  /// cero. Se sabe porque la lectura bajó o porque el celular se prendió
  /// después de la última lectura (la lectura puede haber vuelto a subir).
  static bool rebooted(StepState state, int reading, DateTime? boot) {
    final last = state.lastReading;
    if (last != null && reading < last) return true;
    final at = state.lastReadingAt;
    return boot != null &&
        at != null &&
        at.isBefore(boot.subtract(rebootMargin));
  }

  StepState _apply(StepState state, int reading, DateTime now, DateTime? boot) {
    // El tope se calcula con el estado de antes de cambiar de día.
    final limit = maxStepsFor(state, now);
    final current = refreshDay(state, now).copyWith(lastReadingAt: now);
    final last = current.lastReading;

    final int delta;
    if (last == null) {
      delta = 0; // Primera lectura: solo es la base.
    } else if (rebooted(state, reading, boot)) {
      delta = reading; // Desde el reinicio.
    } else {
      delta = reading - last;
    }

    // Más de lo que se puede caminar: se suma hasta el tope (no se pierde
    // todo por una lectura rara).
    final counted = min(delta, limit);
    return current.copyWith(
      lastReading: reading,
      totalSteps: current.totalSteps + counted,
      todaySteps: current.todaySteps + counted,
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
