import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../utils/ecuador_locations.dart';
import '../utils/risk_calculator.dart';
import 'local_storage_service.dart';
import 'notification_service.dart';
import 'official_sources_service.dart';
import 'weather_service.dart';

/// Resultado de una ejecución silenciosa de monitoreo en segundo plano.
enum BackgroundCheckOutcome {
  skippedDisabled,
  skippedAppInForeground,
  notifiedSystemAlert,
  clearedNoRisk,
  failedNetworkOrData,
}

/// Punto de entrada nativo ejecutado por Android WorkManager cada ~25 minutos.
@pragma('vm:entry-point')
void alertaNinoBackgroundDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    final weatherService = WeatherService();
    try {
      await BackgroundWeatherMonitor.runBackgroundWeatherCheck(
        weatherService: weatherService,
        localStorageService: const LocalStorageService(),
        notificationService: NotificationService(),
        officialSourcesService: const OfficialSourcesService(),
      );
      return true;
    } catch (_) {
      return true;
    } finally {
      weatherService.dispose();
    }
  });
}

/// Gestiona la actualización periódica silenciosa en segundo plano (~25 min)
/// mediante Android WorkManager (eficiente en batería y sin notificaciones de
/// descarga/actualización).
class BackgroundWeatherMonitor {
  BackgroundWeatherMonitor._();

  static const String uniqueTaskName = 'alerta_nino_periodic_weather_check';
  static const String taskName = 'alerta_nino_weather_check';

  /// Frecuencia de 25 minutos (dentro del rango eficiente de 20–30 minutos).
  static const Duration syncFrequency = Duration(minutes: 25);
  static const Duration syncFlexInterval = Duration(minutes: 5);

  static bool get _isAndroidSupported => !kIsWeb && Platform.isAndroid;

  /// Inicializa WorkManager y programa el monitoreo silencioso periódico.
  static Future<void> initializeAndSchedule({bool enabled = true}) async {
    if (!_isAndroidSupported) return;
    try {
      await Workmanager().initialize(alertaNinoBackgroundDispatcher);
      if (enabled) {
        await registerPeriodicSync();
      } else {
        await cancelPeriodicSync();
      }
    } catch (_) {
      // Evita fallos en entornos de prueba sin canal nativo
    }
  }

  /// Registra la tarea periódica silenciosa (solo con internet y batería no baja).
  static Future<void> registerPeriodicSync() async {
    if (!_isAndroidSupported) return;
    try {
      await Workmanager().registerPeriodicTask(
        uniqueTaskName,
        taskName,
        frequency: syncFrequency,
        flexInterval: syncFlexInterval,
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: true,
        ),
      );
    } catch (_) {
      // Ignorar si no está disponible en el entorno actual
    }
  }

  /// Cancela la sincronización periódica cuando el usuario desactiva los avisos.
  static Future<void> cancelPeriodicSync() async {
    if (!_isAndroidSupported) return;
    try {
      await Workmanager().cancelByUniqueName(uniqueTaskName);
    } catch (_) {
      // Ignorar si no está disponible
    }
  }

  /// Ejecuta una verificación meteorológica de fondo con dependencias inyectables.
  ///
  /// Reglas:
  /// 1. Si los avisos están desactivados → no realiza peticiones HTTP (0 batería).
  /// 2. Si el usuario está dentro de la app → no emite notificación de sistema
  ///    (el aviso interno de la pantalla ya se encarga).
  /// 3. Si el usuario está fuera y se cumple el umbral configurado → emite/reemplaza
  ///    la única notificación del teléfono (ID fijo, nunca acumulable).
  /// 4. Si las condiciones volvieron a normales → limpia la notificación previa.
  static Future<BackgroundCheckOutcome> runBackgroundWeatherCheck({
    required WeatherService weatherService,
    required LocalStorageService localStorageService,
    required NotificationService notificationService,
    required OfficialSourcesService officialSourcesService,
    RiskCalculator riskCalculator = const RiskCalculator(),
    Future<void> Function({required String title, required String body})?
        onNotify,
    Future<void> Function()? onClearNotification,
  }) async {
    final prefs = await localStorageService.loadAlertPreferences();
    if (!prefs.enabled) {
      return BackgroundCheckOutcome.skippedDisabled;
    }

    final inForeground = await localStorageService.isAppInForeground();
    if (inForeground) {
      return BackgroundCheckOutcome.skippedAppInForeground;
    }

    final location = await localStorageService.loadMonitoredLocation() ??
        EcuadorLocations.defaultLocation;

    try {
      final weather = await weatherService.fetchWeather(
        latitude: location.latitude,
        longitude: location.longitude,
        forecastDays: 3,
      );
      final officialAlerts =
          await officialSourcesService.fetchActiveOfficialAlerts();
      final assessment = riskCalculator.evaluate(
        weatherData: weather,
        officialAlerts: officialAlerts,
      );

      if (prefs.shouldNotifyFor(assessment.level)) {
        final title = '${assessment.label} — ${location.name}';
        final firstFactor = assessment.factors.isNotEmpty
            ? ' ${assessment.factors.first}'
            : '';
        final body = '${assessment.summary}$firstFactor';

        if (onNotify != null) {
          await onNotify(title: title, body: body);
        } else {
          await notificationService.showOrReplaceWeatherAlert(
            title: title,
            body: body,
          );
        }
        return BackgroundCheckOutcome.notifiedSystemAlert;
      } else {
        if (onClearNotification != null) {
          await onClearNotification();
        } else {
          await notificationService.clearWeatherAlert();
        }
        return BackgroundCheckOutcome.clearedNoRisk;
      }
    } catch (_) {
      return BackgroundCheckOutcome.failedNetworkOrData;
    }
  }
}
