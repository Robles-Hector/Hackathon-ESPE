import 'dart:convert';

import 'package:alerta_nino/main.dart';
import 'package:alerta_nino/services/weather_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('AlertaNinoApp renderiza clima actual, pronóstico y alertas', (
    WidgetTester tester,
  ) async {
    final mockService = WeatherService(
      client: MockClient((_) async {
        final payload = {
          'latitude': -0.3145,
          'longitude': -78.4426,
          'timezone': 'America/Guayaquil',
          'current': {
            'time': '2026-12-09T08:00',
            'temperature_2m': 16.5,
            'relative_humidity_2m': 82,
            'precipitation': 0.2,
            'rain': 0.2,
            'wind_speed_10m': 6.4,
            'weather_code': 3,
          },
          'hourly': {
            'time': ['2026-12-09T08:00', '2026-12-09T09:00'],
            'temperature_2m': [16.5, 17.2],
            'precipitation': [0.2, 0.0],
            'precipitation_probability': [40, 30],
            'rain': [0.2, 0.0],
            'weather_code': [3, 2],
          },
          'daily': {
            'time': ['2026-12-09'],
            'temperature_2m_max': [20.0],
            'temperature_2m_min': [10.0],
            'precipitation_sum': [2.5],
            'precipitation_probability_max': [45],
            'weather_code': [3],
          },
        };
        return http.Response(jsonEncode(payload), 200);
      }),
    );

    await tester.pumpWidget(AlertaNinoApp(weatherService: mockService));
    await tester.pumpAndSettle();

    expect(find.text('Alerta Niño'), findsOneWidget);
    expect(find.text('16.5 °C'), findsWidgets);
    expect(find.text('Condiciones normales (experimental)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('82%'), 200);
    expect(find.text('82%'), findsOneWidget);

    await tester.tap(find.text('Pronóstico'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pronóstico para'), findsOneWidget);

    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    expect(find.text('Alertas oficiales (Ecuador)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Guía comunitaria de prevención'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Guía comunitaria de prevención'), findsOneWidget);
  });
}
