import 'package:flutter/services.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

enum SensorPermission { granted, denied, permanentlyDenied }

/// El sensor no existe en este celular.
class StepSensorUnavailable implements Exception {
  const StepSensorUnavailable(this.message);
  final String message;

  @override
  String toString() => 'StepSensorUnavailable: $message';
}

/// Una lectura del contador que Android guardó con el juego cerrado
/// (`LeerPasosWorker`, cada 15 minutos más o menos).
class BackgroundReading {
  const BackgroundReading(this.steps, this.at, {this.boot});

  /// Pasos desde que se prendió el celular.
  final int steps;

  /// Cuándo se leyó.
  final DateTime at;

  /// Cuándo se había prendido el celular (para saber si se reinició).
  final DateTime? boot;

  @override
  String toString() => 'BackgroundReading($steps, $at, boot: $boot)';
}

/// Acceso al sensor de pasos y a su permiso.
abstract interface class StepSensor {
  Future<SensorPermission> checkPermission();
  Future<SensorPermission> requestPermission();
  Future<void> openSettings();

  /// Lecturas de TYPE_STEP_COUNTER: pasos desde el último reinicio.
  /// Si no hay sensor, el stream da un error [StepSensorUnavailable].
  Stream<int> readings();

  /// Cuándo se prendió el celular, o null si no se sabe.
  Future<DateTime?> bootTime();

  /// Las lecturas guardadas con el juego cerrado, de la más vieja a la más
  /// nueva.
  Future<List<BackgroundReading>> backgroundReadings();

  /// Borra las lecturas guardadas hasta [upTo] (incluida).
  Future<void> clearBackgroundReadings(DateTime upTo);
}

class DeviceStepSensor implements StepSensor {
  const DeviceStepSensor();

  static const _permission = Permission.activityRecognition;

  /// Lo atiende MainActivity.kt (y lo guarda LeerPasosWorker.kt).
  static const _channel = MethodChannel('gramonia/pasos');

  @override
  Future<DateTime?> bootTime() async {
    try {
      final ms = await _channel.invokeMethod<int>('arranque');
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } on Exception {
      return null;
    }
  }

  @override
  Future<List<BackgroundReading>> backgroundReadings() async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'lecturas',
    );
    return [
      for (final r in list ?? const <Map<Object?, Object?>>[])
        BackgroundReading(
          r['pasos']! as int,
          DateTime.fromMillisecondsSinceEpoch(r['hora']! as int),
          boot: DateTime.fromMillisecondsSinceEpoch(r['arranque']! as int),
        ),
    ];
  }

  @override
  Future<void> clearBackgroundReadings(DateTime upTo) => _channel
      .invokeMethod<void>('borrarLecturas', upTo.millisecondsSinceEpoch);

  @override
  Future<SensorPermission> checkPermission() async =>
      _map(await _permission.status);

  @override
  Future<SensorPermission> requestPermission() async =>
      _map(await _permission.request());

  @override
  Future<void> openSettings() => openAppSettings();

  @override
  Stream<int> readings() => Pedometer.stepCountStream
      .map((event) => event.steps)
      .handleError((Object error) {
        // El paquete pedometer usa el código "1" cuando no hay sensor.
        if (error is PlatformException && error.code == '1') {
          throw StepSensorUnavailable(error.message ?? '');
        }
        throw error;
      });

  SensorPermission _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) return SensorPermission.granted;
    if (status.isPermanentlyDenied || status.isRestricted) {
      return SensorPermission.permanentlyDenied;
    }
    return SensorPermission.denied;
  }
}
