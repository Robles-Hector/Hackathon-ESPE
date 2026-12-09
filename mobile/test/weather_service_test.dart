import 'dart:convert';
import 'dart:io';

import 'package:alerta_nino/services/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('WeatherService', () {
    test('construye correctamente la URI para Open-Meteo en America/Guayaquil', () {
      final service = WeatherService(client: MockClient((_) async => http.Response('{}', 200)));
      final uri = service.buildForecastUri(
        latitude: -0.1807,
        longitude: -78.4678,
        forecastDays: 3,
      );

      expect(uri.host, 'api.open-meteo.com');
      expect(uri.path, '/v1/forecast');
      expect(uri.queryParameters['latitude'], '-0.1807');
      expect(uri.queryParameters['longitude'], '-78.4678');
      expect(uri.queryParameters['forecast_days'], '3');
      expect(uri.queryParameters['timezone'], 'America/Guayaquil');
      expect(uri.queryParameters['current'], contains('temperature_2m'));
      expect(uri.queryParameters['hourly'], contains('precipitation_probability'));
    });

    test('rechaza coordenadas inválidas con WeatherServiceException', () {
      final service = WeatherService(client: MockClient((_) async => http.Response('{}', 200)));

      expect(
        () => service.buildForecastUri(latitude: 120.0, longitude: -78.0),
        throwsA(
          isA<WeatherServiceException>().having(
            (e) => e.type,
            'type',
            WeatherServiceErrorType.invalidCoordinates,
          ),
        ),
      );
    });

    test('consulta y decodifica respuesta válida 200 de Open-Meteo', () async {
      final mockClient = MockClient((request) async {
        final payload = {
          'latitude': -2.1894,
          'longitude': -79.8891,
          'timezone': 'America/Guayaquil',
          'current': {
            'time': '2026-12-09T07:30',
            'temperature_2m': 27.3,
            'relative_humidity_2m': 81,
            'precipitation': 0.0,
            'rain': 0.0,
            'wind_speed_10m': 11.5,
            'weather_code': 2,
          },
          'hourly': {
            'time': ['2026-12-09T07:00', '2026-12-09T08:00'],
            'temperature_2m': [27.0, 28.1],
            'precipitation': [0.0, 0.4],
            'precipitation_probability': [20, 35],
            'rain': [0.0, 0.4],
            'weather_code': [2, 3],
          },
          'daily': {
            'time': ['2026-12-09'],
            'temperature_2m_max': [31.0],
            'temperature_2m_min': [23.5],
            'precipitation_sum': [3.2],
            'precipitation_probability_max': [50],
            'weather_code': [80],
          },
        };
        return http.Response(jsonEncode(payload), 200);
      });

      final service = WeatherService(client: mockClient);
      final data = await service.fetchWeather(
        latitude: -2.1894,
        longitude: -79.8891,
      );

      expect(data.current.temperature2m, 27.3);
      expect(data.hourly, hasLength(2));
      expect(data.daily, hasLength(1));
    });

    test('maneja error HTTP 500 con tipo httpError', () async {
      final service = WeatherService(
        client: MockClient((_) async => http.Response('Server Error', 500)),
      );

      await expectLater(
        service.fetchWeather(latitude: -0.1807, longitude: -78.4678),
        throwsA(
          isA<WeatherServiceException>()
              .having((e) => e.type, 'type', WeatherServiceErrorType.httpError)
              .having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('maneja falta de internet (SocketException) con tipo noConnection', () async {
      final service = WeatherService(
        client: MockClient((_) async {
          throw const SocketException('Failed host lookup');
        }),
      );

      await expectLater(
        service.fetchWeather(latitude: -0.1807, longitude: -78.4678),
        throwsA(
          isA<WeatherServiceException>().having(
            (e) => e.type,
            'type',
            WeatherServiceErrorType.noConnection,
          ),
        ),
      );
    });

    test('maneja JSON corrupto con tipo invalidData', () async {
      final service = WeatherService(
        client: MockClient((_) async => http.Response('{malformed', 200)),
      );

      await expectLater(
        service.fetchWeather(latitude: -0.1807, longitude: -78.4678),
        throwsA(
          isA<WeatherServiceException>().having(
            (e) => e.type,
            'type',
            WeatherServiceErrorType.invalidData,
          ),
        ),
      );
    });
  });
}
