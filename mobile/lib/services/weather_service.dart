import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

/// Categorías de error al consultar Open-Meteo.
enum WeatherServiceErrorType {
  invalidCoordinates,
  noConnection,
  timeout,
  httpError,
  invalidData,
}

/// Excepción controlada para informar errores de consulta meteorológica a la UI.
class WeatherServiceException implements Exception {
  final WeatherServiceErrorType type;
  final String message;
  final int? statusCode;

  const WeatherServiceException({
    required this.type,
    required this.message,
    this.statusCode,
  });

  @override
  String toString() => 'WeatherServiceException($type): $message';
}

/// Servicio HTTP para consumir la API pública de Open-Meteo (`/v1/forecast`).
class WeatherService {
  static const String baseHost = 'api.open-meteo.com';
  static const String forecastPath = '/v1/forecast';
  static const String defaultTimezone = 'America/Guayaquil';

  static const String _currentVariables =
      'temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m,weather_code';
  static const String _hourlyVariables =
      'temperature_2m,precipitation,precipitation_probability,rain,weather_code';
  static const String _dailyVariables =
      'temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,weather_code';

  final http.Client _client;
  final Duration timeout;

  WeatherService({
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
  }) : _client = client ?? http.Client();

  /// Construye la URI de consulta a Open-Meteo para unas coordenadas dadas.
  Uri buildForecastUri({
    required double latitude,
    required double longitude,
    int forecastDays = 3,
    String timezone = defaultTimezone,
  }) {
    if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
      throw const WeatherServiceException(
        type: WeatherServiceErrorType.invalidCoordinates,
        message: 'Las coordenadas geográficas están fuera del rango válido.',
      );
    }

    final clampedDays = forecastDays.clamp(1, 16);

    return Uri.https(
      baseHost,
      forecastPath,
      <String, String>{
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'current': _currentVariables,
        'hourly': _hourlyVariables,
        'daily': _dailyVariables,
        'forecast_days': clampedDays.toString(),
        'timezone': timezone,
      },
    );
  }

  /// Obtiene clima actual, pronóstico por hora y pronóstico diario por coordenadas.
  Future<WeatherData> fetchWeather({
    required double latitude,
    required double longitude,
    int forecastDays = 3,
    String timezone = defaultTimezone,
  }) async {
    final uri = buildForecastUri(
      latitude: latitude,
      longitude: longitude,
      forecastDays: forecastDays,
      timezone: timezone,
    );

    try {
      final response = await _client.get(uri).timeout(timeout);

      if (response.statusCode != 200) {
        throw WeatherServiceException(
          type: WeatherServiceErrorType.httpError,
          statusCode: response.statusCode,
          message:
              'El servicio meteorológico respondió con error HTTP ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherServiceException(
          type: WeatherServiceErrorType.invalidData,
          message: 'El formato de respuesta recibido de Open-Meteo no es válido.',
        );
      }

      if (decoded['error'] == true) {
        final reason = decoded['reason']?.toString() ?? 'Error desconocido';
        throw WeatherServiceException(
          type: WeatherServiceErrorType.httpError,
          message: 'Open-Meteo reportó un error: $reason',
        );
      }

      return WeatherData.fromOpenMeteoJson(decoded);
    } on WeatherServiceException {
      rethrow;
    } on SocketException {
      throw const WeatherServiceException(
        type: WeatherServiceErrorType.noConnection,
        message:
            'Sin conexión a internet. Verifica tu red e intenta actualizar nuevamente.',
      );
    } on TimeoutException {
      throw const WeatherServiceException(
        type: WeatherServiceErrorType.timeout,
        message:
            'La consulta meteorológica tardó demasiado tiempo. Intenta nuevamente.',
      );
    } on http.ClientException {
      throw const WeatherServiceException(
        type: WeatherServiceErrorType.noConnection,
        message:
            'No se pudo establecer comunicación con el servidor de Open-Meteo.',
      );
    } on FormatException catch (e) {
      throw WeatherServiceException(
        type: WeatherServiceErrorType.invalidData,
        message: 'No fue posible procesar los datos meteorológicos: ${e.message}',
      );
    }
  }

  /// Conveniencia para obtener únicamente la lista de pronóstico por hora (HU03).
  Future<List<HourlyForecast>> getHourlyForecast({
    required double latitude,
    required double longitude,
    int forecastDays = 3,
  }) async {
    final data = await fetchWeather(
      latitude: latitude,
      longitude: longitude,
      forecastDays: forecastDays,
    );
    return data.hourly;
  }

  void dispose() {
    _client.close();
  }
}
