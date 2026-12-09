import 'package:alerta_nino/models/weather_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WeatherData.fromOpenMeteoJson', () {
    test('parsea correctamente clima actual, horario y diario de Open-Meteo', () {
      final sampleJson = <String, dynamic>{
        'latitude': -0.1807,
        'longitude': -78.4678,
        'timezone': 'America/Guayaquil',
        'elevation': 2850.0,
        'current': {
          'time': '2026-12-09T07:30',
          'temperature_2m': 14.5,
          'relative_humidity_2m': 84,
          'precipitation': 1.2,
          'rain': 1.2,
          'wind_speed_10m': 8.4,
          'weather_code': 61,
        },
        'hourly': {
          'time': [
            '2026-12-09T07:00',
            '2026-12-09T08:00',
            '2026-12-09T09:00',
          ],
          'temperature_2m': [14.0, 15.0, 16.0],
          'precipitation': [1.0, 4.5, 2.5],
          'precipitation_probability': [60, 85, 70],
          'rain': [1.0, 4.5, 2.5],
          'weather_code': [61, 63, 80],
        },
        'daily': {
          'time': ['2026-12-09', '2026-12-10'],
          'temperature_2m_max': [18.0, 17.5],
          'temperature_2m_min': [10.0, 9.8],
          'precipitation_sum': [12.4, 24.0],
          'precipitation_probability_max': [90, 95],
          'weather_code': [81, 82],
        },
      };

      final data = WeatherData.fromOpenMeteoJson(sampleJson);

      expect(data.latitude, -0.1807);
      expect(data.longitude, -78.4678);
      expect(data.current.temperature2m, 14.5);
      expect(data.current.relativeHumidity2m, 84);
      expect(data.current.hasEssentialData, isTrue);
      expect(data.hourly, hasLength(3));
      expect(data.daily, hasLength(2));

      final ref = DateTime(2026, 12, 9, 7, 30);
      expect(
        data.accumulatedPrecipitationNextHours(3, reference: ref),
        closeTo(8.0, 0.001),
      );
      expect(
        data.maxPrecipitationProbabilityNextHours(3, reference: ref),
        85,
      );
      expect(
        data.peakHourlyPrecipitationNextHours(3, reference: ref),
        closeTo(4.5, 0.001),
      );
    });

    test('lanza FormatException si faltan coordenadas o bloque current', () {
      expect(
        () => WeatherData.fromOpenMeteoJson(<String, dynamic>{
          'latitude': -0.1807,
        }),
        throwsFormatException,
      );
    });
  });
}
