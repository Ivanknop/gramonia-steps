import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/textos.dart';
import '../logic/notification_summary.dart';

/// Notificaciones del celular (fuera del juego).
abstract interface class SystemNotifier {
  /// Pide el permiso POST_NOTIFICATIONS (Android 13 o superior). En
  /// versiones anteriores no hace falta: devuelve true.
  Future<bool> requestPermission();

  /// Muestra (o actualiza) la notificación del juego.
  Future<void> show(GameNotification notification);

  /// Saca la notificación del juego.
  Future<void> cancel();

  /// Ajustes de la app, para dar el permiso si se negó.
  Future<void> openSettings();
}

/// Dónde se guarda si las notificaciones están activadas.
abstract interface class NotificationPrefs {
  Future<bool> loadEnabled();
  Future<void> saveEnabled(bool enabled);
}

class LocalSystemNotifier implements SystemNotifier {
  LocalSystemNotifier();

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  /// Siempre la misma: se actualiza en vez de sumar otra.
  static const _id = 1;
  static const _channelId = 'objetos_y_etapas';

  /// Si falla (por ejemplo, porque falta el ícono), se vuelve a probar la
  /// próxima vez en vez de quedar fallando para siempre.
  Future<void> _init() => _ready ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          // android/app/src/main/res/drawable/ic_notification.xml. Lo guarda
          // android/app/src/main/res/raw/keep.xml: sin eso, el build de
          // release lo borra y las notificaciones no arrancan.
          android: AndroidInitializationSettings('ic_notification'),
        ),
      )
      .catchError((Object error) {
        _ready = null;
        throw error;
      });

  /// El permiso se pide con permission_handler: no depende de que el
  /// plugin de notificaciones haya arrancado (si le faltara el ícono, por
  /// ejemplo, igual se puede responder). En Android 12 o anterior no hay
  /// pedido: dice si las notificaciones de la app están activadas.
  @override
  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();
    if (!status.isGranted) return false;
    // Arranca el plugin ahora, para que un problema se vea al activar.
    await _init();
    return true;
  }

  @override
  Future<void> show(GameNotification notification) async {
    await _init();
    await _plugin.show(
      id: _id,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          Strings.notificationChannel,
          channelDescription: Strings.notificationChannelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          // Sin sonido ni vibración si solo se sumaron objetos.
          silent: !notification.alert,
          styleInformation: InboxStyleInformation(
            notification.lines,
            contentTitle: notification.title,
          ),
        ),
      ),
    );
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _id);
  }

  @override
  Future<void> openSettings() => openAppSettings();
}

class PrefsNotificationPrefs implements NotificationPrefs {
  const PrefsNotificationPrefs();

  static const key = 'notifications_enabled';

  @override
  Future<bool> loadEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(key) ?? false;

  @override
  Future<void> saveEnabled(bool enabled) async =>
      (await SharedPreferences.getInstance()).setBool(key, enabled);
}
