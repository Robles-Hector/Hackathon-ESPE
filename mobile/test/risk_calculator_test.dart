import 'package:alerta_nino/models/official_alert_model.dart';
import 'package:alerta_nino/models/risk_assessment_model.dart';
import 'package:alerta_nino/models/weather_model.dart';
import 'package:alerta_nino/utils/risk_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

WeatherData _buildWeather({
  double? currentPrecip = 0.0,
  double? wind = 10.0,
  List<HourlyForecast>? hourly,
}) {
  final baseTime = DateTime(2026, 12, 9, 8, 0);
  return WeatherData(
    latitude: -0.1807,
    longitude: -78.4678,
    timezone: 'America/Guayaquil',
    elevation: 2850,
    fetchedAt: baseTime,
    current: CurrentWeather(
      time: baseTime,
      temperature2m: 18.0,
      relativeHumidity2m: 75,
      precipitation: currentPrecip,
      rain: currentPrecip,
      windSpeed10m: wind,
      weatherCode: 2,
    ),
    hourly: hourly ??
        List.generate(
          6,
          (i) => HourlyForecast(
            time: baseTime.add(Duration(hours: i)),
            temperature2m: 18.0,
            precipitation: 0.0,
            precipitationProbability: 15,
            rain: 0.0,
            weatherCode: 2,
          ),
        ),
    daily: const [],
  );
}

void main() {
  const calculator = RiskCalculator();
  final refTime = DateTime(2026, 12, 9, 8, 0);

  group('RiskCalculator', () {
    test('retorna insufficientData cuando no hay datos meteorológicos', () {
      final result = calculator.evaluate(
        weatherData: null,
        referenceTime: refTime,
      );

      expect(result.level, RiskLevel.insufficientData);
      expect(result.isOfficialAlert, isFalse);
    });

    test('retorna insufficientData si faltan variables clave de precipitación', () {
      final incomplete = _buildWeather(currentPrecip: null, hourly: const []);

      final result = calculator.evaluate(
        weatherData: incomplete,
        referenceTime: refTime,
      );

      expect(result.level, RiskLevel.insufficientData);
      expect(result.isOfficialAlert, isFalse);
    });

    test('clasifica condiciones normales (Verde) con lluvia y probabilidad bajas', () {
      final weather = _buildWeather(currentPrecip: 0.0);

      final result = calculator.evaluate(
        weatherData: weather,
        referenceTime: refTime,
      );

      expect(result.level, RiskLevel.normal);
      expect(result.isOfficialAlert, isFalse);
      expect(result.factors, isNotEmpty);
    });

    test('clasifica precaución (Amarillo) cuando hay probabilidad alta de lluvia', () {
      final weather = _buildWeather(
        currentPrecip: 0.8,
        hourly: List.generate(
          6,
          (i) => HourlyForecast(
            time: refTime.add(Duration(hours: i)),
            precipitation: 1.2,
            precipitationProbability: 75,
          ),
        ),
      );

      final result = calculator.evaluate(
        weatherData: weather,
        referenceTime: refTime,
      );

      expect(result.level, RiskLevel.caution);
      expect(result.isOfficialAlert, isFalse);
    });

    test('clasifica viento fuerte sin lluvia relevante como precaución (Amarillo) y no atención elevada (Naranja)', () {
      final windyDryWeather = _buildWeather(
        currentPrecip: 0.0,
        wind: 55.0,
        hourly: List.generate(
          6,
          (i) => HourlyForecast(
            time: refTime.add(Duration(hours: i)),
            precipitation: 0.0,
            precipitationProbability: 15,
          ),
        ),
      );

      final result = calculator.evaluate(
        weatherData: windyDryWeather,
        referenceTime: refTime,
      );

      expect(result.level, RiskLevel.caution);
      expect(result.level, isNot(RiskLevel.elevated));
      expect(result.isOfficialAlert, isFalse);
      expect(
        result.factors.any((f) => f.toLowerCase().contains('viento fuerte')),
        isTrue,
      );
    });

    test('clasifica atención elevada (Naranja) y NUNCA alerta roja solo por lluvia de Open-Meteo', () {
      final heavyRain = _buildWeather(
        currentPrecip: 12.0,
        hourly: List.generate(
          6,
          (i) => HourlyForecast(
            time: refTime.add(Duration(hours: i)),
            precipitation: 14.0,
            precipitationProbability: 100,
          ),
        ),
      );

      final result = calculator.evaluate(
        weatherData: heavyRain,
        referenceTime: refTime,
      );

      expect(result.level, RiskLevel.elevated);
      expect(result.level, isNot(RiskLevel.officialAlert));
      expect(result.isOfficialAlert, isFalse);
    });

    test('activa alerta oficial (Rojo) únicamente cuando existe alerta oficial vigente', () {
      final weather = _buildWeather(currentPrecip: 0.0);
      final officialAlert = OfficialAlert(
        id: 'SNGR-2026-01',
        sourceName: 'Secretaría Nacional de Gestión de Riesgos',
        title: 'Advertencia por crecida de ríos en Guayas',
        description: 'Se recomienda evacuación preventiva en zonas bajas.',
        severity: OfficialAlertSeverity.critical,
        issuedAt: refTime.subtract(const Duration(hours: 1)),
        expiresAt: refTime.add(const Duration(hours: 6)),
        referenceUrl:
            'https://www.gestionderiesgos.gob.ec/monitoreo-de-inundaciones/',
        affectedZones: const ['Milagro', 'Babahoyo'],
      );

      final result = calculator.evaluate(
        weatherData: weather,
        officialAlerts: [officialAlert],
        referenceTime: refTime,
      );

      expect(result.level, RiskLevel.officialAlert);
      expect(result.isOfficialAlert, isTrue);
      expect(result.activeOfficialAlert?.id, 'SNGR-2026-01');
    });

    test('ignora alertas oficiales expiradas y evalúa el pronóstico normalmente', () {
      final weather = _buildWeather(currentPrecip: 0.0);
      final expiredAlert = OfficialAlert(
        id: 'INAMHI-OLD',
        sourceName: 'INAMHI',
        title: 'Boletín expirado',
        description: 'Ya no vigente',
        severity: OfficialAlertSeverity.warning,
        issuedAt: refTime.subtract(const Duration(hours: 12)),
        expiresAt: refTime.subtract(const Duration(hours: 1)),
        referenceUrl: 'https://servicios.inamhi.gob.ec/',
      );

      final result = calculator.evaluate(
        weatherData: weather,
        officialAlerts: [expiredAlert],
        referenceTime: refTime,
      );

      expect(result.level, RiskLevel.normal);
      expect(result.isOfficialAlert, isFalse);
    });
  });
}
