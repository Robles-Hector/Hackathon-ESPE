import 'dart:convert';

import 'package:alerta_nino/models/alert_preferences_model.dart';
import 'package:alerta_nino/models/location_model.dart';
import 'package:alerta_nino/services/background_weather_monitor.dart';
import 'package:alerta_nino/services/local_storage_service.dart';
import 'package:alerta_nino/services/notification_service.dart';
import 'package:alerta_nino/services/official_sources_service.dart';
import 'package:alerta_nino/services/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _mockWeatherJson({
  required double currentPrecip,
  required double hourlyPrecip,
}) {
  return {
    'latitude': -2.1894,
    'longitude': -79.8891,
    'timezone': 'America/Guayaquil',
    'current': {
      'time': '2026-12-11T09:00',
      'temperature_2m': 25.0,
      'relative_humidity_2m': 92,
      'precipitation': currentPrecip,
      'rain': currentPrecip,
      'wind_speed_10m': 8.0,
      'weather_code': 63,
    },
    'hourly': {
      'time': [
        '2026-12-11T09:00',
        '2026-12-11T10:00',
        '2026-12-11T11:00',
      ],
      'temperature_2m': [25.0, 25.5, 26.0],
      'precipitation': [hourlyPrecip, hourlyPrecip, hourlyPrecip],
      'precipitation_probability': [90, 90, 90],
      'rain': [hourlyPrecip, hourlyPrecip, hourlyPrecip],
      'weather_code': [63, 65, 65],
    },
    'daily': {
      'time': ['2026-12-11'],
      'temperature_2m_max': [28.0],
      'temperature_2m_min': [23.0],
      'precipitation_sum': [hourlyPrecip * 3],
      'precipitation_probability_max': [90],
      'weather_code': [65],
    },
  };
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('BackgroundWeatherMonitor', () {
    const storage = LocalStorageService();

    test('omite verificación si las notificaciones están desactivadas', () async {
      await storage.saveAlertPreferences(
        const AlertPreferences(enabled: false),
      );
      var httpCalled = false;
      final weatherService = WeatherService(
        client: MockClient((_) async {
          httpCalled = true;
          return http.Response('{}', 200);
        }),
      );

      final outcome = await BackgroundWeatherMonitor.runBackgroundWeatherCheck(
        weatherService: weatherService,
        localStorageService: storage,
        notificationService: NotificationService(),
        officialSourcesService: const OfficialSourcesService(),
      );

      expect(outcome, BackgroundCheckOutcome.skippedDisabled);
      expect(httpCalled, isFalse);
    });

    test('no envía notificación del teléfono si la app está en primer plano', () async {
      await storage.saveAlertPreferences(
        const AlertPreferences(enabled: true, notifyOnElevated: true),
      );
      await storage.setAppInForeground(true);
      var notified = false;

      final weatherService = WeatherService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode(_mockWeatherJson(currentPrecip: 12.0, hourlyPrecip: 12.0)),
            200,
          ),
        ),
      );

      final outcome = await BackgroundWeatherMonitor.runBackgroundWeatherCheck(
        weatherService: weatherService,
        localStorageService: storage,
        notificationService: NotificationService(),
        officialSourcesService: const OfficialSourcesService(),
        onNotify: ({required title, required body}) async {
          notified = true;
        },
      );

      expect(outcome, BackgroundCheckOutcome.skippedAppInForeground);
      expect(notified, isFalse);
    });

    test('emite notificación reemplazable cuando está fuera de la app y hay atención elevada', () async {
      await storage.saveAlertPreferences(
        const AlertPreferences(enabled: true, notifyOnElevated: true),
      );
      await storage.setAppInForeground(false);
      await storage.saveMonitoredLocation(
        const AppLocation(
          name: 'Guayaquil',
          province: 'Guayas',
          latitude: -2.1894,
          longitude: -79.8891,
        ),
      );

      String? sentTitle;
      String? sentBody;
      final weatherService = WeatherService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode(_mockWeatherJson(currentPrecip: 10.0, hourlyPrecip: 12.0)),
            200,
          ),
        ),
      );

      final outcome = await BackgroundWeatherMonitor.runBackgroundWeatherCheck(
        weatherService: weatherService,
        localStorageService: storage,
        notificationService: NotificationService(),
        officialSourcesService: const OfficialSourcesService(),
        onNotify: ({required title, required body}) async {
          sentTitle = title;
          sentBody = body;
        },
      );

      expect(outcome, BackgroundCheckOutcome.notifiedSystemAlert);
      expect(sentTitle, contains('Guayaquil'));
      expect(sentBody, isNotEmpty);
    });

    test('limpia la notificación previa si las condiciones vuelven a normales', () async {
      await storage.saveAlertPreferences(
        const AlertPreferences(
          enabled: true,
          notifyOnCaution: false,
          notifyOnElevated: true,
        ),
      );
      await storage.setAppInForeground(false);
      var cleared = false;

      final weatherService = WeatherService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode(_mockWeatherJson(currentPrecip: 0.0, hourlyPrecip: 0.0)),
            200,
          ),
        ),
      );

      final outcome = await BackgroundWeatherMonitor.runBackgroundWeatherCheck(
        weatherService: weatherService,
        localStorageService: storage,
        notificationService: NotificationService(),
        officialSourcesService: const OfficialSourcesService(),
        onClearNotification: () async {
          cleared = true;
        },
      );

      expect(outcome, BackgroundCheckOutcome.clearedNoRisk);
      expect(cleared, isTrue);
    });
  });
}
