import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Servicio de notificaciones nativas a nivel de dispositivo (HU11).
///
/// Características:
/// - Usa siempre un ID fijo ([weatherAlertNotificationId]), garantizando que
///   las notificaciones NO se acumulen: cada aviso nuevo reemplaza al anterior.
/// - Solo se dispara desde el monitor en segundo plano cuando el usuario está
///   fuera de la aplicación; dentro de la app se muestra el banner interno.
class NotificationService {
  /// ID único fijo para evitar acumulación de notificaciones en el teléfono.
  static const int weatherAlertNotificationId = 1001;

  static const String _channelId = 'alerta_nino_preventive_alerts';
  static const String _channelName = 'Alertas preventivas Alerta Niño';
  static const String _channelDescription =
      'Avisos meteorológicos preventivos cuando la aplicación está en segundo plano.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  bool get _isAndroidSupported => !kIsWeb && Platform.isAndroid;

  /// Inicializa el plugin de notificaciones locales en Android.
  Future<void> initialize() async {
    if (!_isAndroidSupported || _initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    try {
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (_) {
      // Ignorar en entornos de prueba sin canal nativo
    }
  }

  /// Solicita el permiso estándar de notificaciones en Android 13+.
  Future<bool> requestPermissionIfNeeded() async {
    if (!_isAndroidSupported) return false;
    await initialize();
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Muestra una notificación nativa reemplazando cualquier aviso previo.
  Future<void> showOrReplaceWeatherAlert({
    required String title,
    required String body,
  }) async {
    if (!_isAndroidSupported) return;
    await initialize();

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      onlyAlertOnce: false,
      autoCancel: true,
    );
    const details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.show(
        id: weatherAlertNotificationId,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {
      // Fallo silencioso si no hay permiso o canal nativo
    }
  }

  /// Elimina la notificación activa (por ejemplo al abrir la app o bajar el riesgo).
  Future<void> clearWeatherAlert() async {
    if (!_isAndroidSupported) return;
    await initialize();
    try {
      await _plugin.cancel(id: weatherAlertNotificationId);
    } catch (_) {
      // Fallo silencioso
    }
  }
}
