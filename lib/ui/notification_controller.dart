import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../logic/notification_summary.dart';
import '../services/system_notifier.dart';
import 'step_controller.dart';

/// Notificaciones del celular con el juego fuera de la vista. Solo llegan si
/// Android sigue entregando los pasos (ver docs/codigo.md).
class NotificationController extends ChangeNotifier {
  NotificationController({
    required this.notifier,
    required this.steps,
    this.prefs = const PrefsNotificationPrefs(),
    this.delay = const Duration(seconds: 15),
  });

  final SystemNotifier notifier;
  final NotificationPrefs prefs;
  final StepController steps;

  /// Se espera esto después del primer evento para juntar los que vienen
  /// de golpe en una sola notificación.
  final Duration delay;

  bool _enabled = false;
  bool get enabled => _enabled;

  var _foreground = true;
  final _summary = NotificationSummary();
  StreamSubscription<ChapterEvents>? _events;
  StreamSubscription<Object>? _missions;
  Timer? _timer;
  bool _disposed = false;

  Future<void> start() async {
    _events = steps.events.listen(_onEvents);
    _missions = steps.missionsDone.listen((_) => _onMission());
    final enabled = await prefs.loadEnabled();
    if (_disposed) return;
    _enabled = enabled;
    notifyListeners();
  }

  /// Interruptor de "Mis pasos". Al activar se pide el permiso; si se niega
  /// (o el celular da un error), queda apagado y devuelve false. Nunca
  /// tira el error: quien espera la respuesta tiene que poder seguir.
  Future<bool> setEnabled(bool enabled) async {
    if (enabled && !await _askPermission()) return false;
    if (_disposed) return false;
    _enabled = enabled;
    notifyListeners();
    await prefs.saveEnabled(enabled);
    if (!enabled) await _reset();
    return true;
  }

  Future<bool> _askPermission() async {
    try {
      return await notifier.requestPermission();
    } catch (error) {
      debugPrint('[avisos] no se pudo pedir el permiso: $error');
      return false;
    }
  }

  /// La app pasa a segundo plano (o se apaga la pantalla).
  void onPause() => _foreground = false;

  /// Se volvió al juego: ya se ve todo adentro.
  Future<void> onResume() async {
    _foreground = true;
    await _reset();
  }

  Future<void> _reset() async {
    _timer?.cancel();
    _timer = null;
    final had = !_summary.isEmpty;
    _summary.clear();
    if (had && _enabled) {
      try {
        await notifier.cancel();
      } catch (error) {
        debugPrint('[avisos] no se pudo sacar la notificación: $error');
      }
    }
  }

  void _onEvents(ChapterEvents batch) {
    if (!_enabled || _foreground) return;
    _summary.add(batch.chapter, batch.events);
    if (_summary.isEmpty) return; // Solo gemas.
    _timer ??= Timer(delay, _post);
  }

  void _onMission() {
    if (!_enabled || _foreground) return;
    _summary.addMission();
    _timer ??= Timer(delay, _post);
  }

  void _post() {
    _timer = null;
    if (!_enabled || _foreground || _summary.isEmpty) return;
    notifier.show(_summary.build()).catchError((Object error) {
      debugPrint('[avisos] no se pudo mostrar la notificación: $error');
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _events?.cancel();
    _missions?.cancel();
    super.dispose();
  }
}
