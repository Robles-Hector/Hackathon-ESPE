/// Condiciones meteorológicas actuales devueltas por Open-Meteo.
class CurrentWeather {
  final DateTime? time;
  final double? temperature2m;
  final int? relativeHumidity2m;
  final double? precipitation;
  final double? rain;
  final double? windSpeed10m;
  final int? weatherCode;

  const CurrentWeather({
    required this.time,
    required this.temperature2m,
    required this.relativeHumidity2m,
    required this.precipitation,
    required this.rain,
    required this.windSpeed10m,
    required this.weatherCode,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: _parseDateTime(json['time']),
      temperature2m: _toDouble(json['temperature_2m']),
      relativeHumidity2m: _toInt(json['relative_humidity_2m']),
      precipitation: _toDouble(json['precipitation']),
      rain: _toDouble(json['rain']),
      windSpeed10m: _toDouble(json['wind_speed_10m']),
      weatherCode: _toInt(json['weather_code']),
    );
  }

  /// Indica si existen las métricas clave para evaluar el clima actual.
  bool get hasEssentialData =>
      temperature2m != null &&
      relativeHumidity2m != null &&
      (precipitation != null || rain != null);
}

/// Registro de pronóstico meteorológico para una hora específica.
class HourlyForecast {
  final DateTime time;
  final double? temperature2m;
  final double? precipitation;
  final int? precipitationProbability;
  final double? rain;
  final int? weatherCode;

  const HourlyForecast({
    required this.time,
    this.temperature2m,
    this.precipitation,
    this.precipitationProbability,
    this.rain,
    this.weatherCode,
  });
}

/// Resumen diario de pronóstico meteorológico.
class DailyForecast {
  final DateTime date;
  final double? temperatureMax;
  final double? temperatureMin;
  final double? precipitationSum;
  final int? precipitationProbabilityMax;
  final int? weatherCode;

  const DailyForecast({
    required this.date,
    this.temperatureMax,
    this.temperatureMin,
    this.precipitationSum,
    this.precipitationProbabilityMax,
    this.weatherCode,
  });
}

/// Respuesta normalizada del endpoint `/v1/forecast` de Open-Meteo.
class WeatherData {
  final double latitude;
  final double longitude;
  final String timezone;
  final double? elevation;
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final DateTime fetchedAt;

  const WeatherData({
    required this.latitude,
    required this.longitude,
    required this.timezone,
    required this.elevation,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
  });

  factory WeatherData.fromOpenMeteoJson(
    Map<String, dynamic> json, {
    DateTime? fetchedAt,
  }) {
    final latitude = _toDouble(json['latitude']);
    final longitude = _toDouble(json['longitude']);
    final currentMap = json['current'];

    if (latitude == null || longitude == null || currentMap is! Map<String, dynamic>) {
      throw const FormatException(
        'La respuesta de Open-Meteo no contiene coordenadas ni datos actuales válidos.',
      );
    }

    final current = CurrentWeather.fromJson(currentMap);
    final hourly = _parseHourly(json['hourly']);
    final daily = _parseDaily(json['daily']);

    return WeatherData(
      latitude: latitude,
      longitude: longitude,
      timezone: (json['timezone'] as String?) ?? 'America/Guayaquil',
      elevation: _toDouble(json['elevation']),
      current: current,
      hourly: hourly,
      daily: daily,
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
  }

  /// Devuelve las próximas [hours] horas de pronóstico a partir de [reference].
  List<HourlyForecast> nextHours(int hours, {DateTime? reference}) {
    final now = reference ?? current.time ?? fetchedAt;
    final startOfCurrentHour = DateTime(now.year, now.month, now.day, now.hour);

    final upcoming = hourly
        .where((item) => !item.time.isBefore(startOfCurrentHour))
        .take(hours)
        .toList();

    if (upcoming.isNotEmpty) {
      return upcoming;
    }
    return hourly.take(hours).toList();
  }

  /// Precipitación acumulada prevista en las próximas [hours] horas (mm).
  double? accumulatedPrecipitationNextHours(int hours, {DateTime? reference}) {
    final slice = nextHours(hours, reference: reference);
    if (slice.isEmpty) return null;

    var hasAnyValue = false;
    var total = 0.0;
    for (final item in slice) {
      final value = item.precipitation ?? item.rain;
      if (value != null) {
        hasAnyValue = true;
        total += value;
      }
    }
    return hasAnyValue ? total : null;
  }

  /// Probabilidad máxima de precipitación en las próximas [hours] horas (%).
  int? maxPrecipitationProbabilityNextHours(int hours, {DateTime? reference}) {
    final slice = nextHours(hours, reference: reference);
    int? maxProb;
    for (final item in slice) {
      final prob = item.precipitationProbability;
      if (prob != null && (maxProb == null || prob > maxProb)) {
        maxProb = prob;
      }
    }
    return maxProb;
  }

  /// Intensidad máxima horaria de precipitación en las próximas [hours] horas (mm/h).
  double? peakHourlyPrecipitationNextHours(int hours, {DateTime? reference}) {
    final slice = nextHours(hours, reference: reference);
    double? peak;
    for (final item in slice) {
      final value = item.precipitation ?? item.rain;
      if (value != null && (peak == null || value > peak)) {
        peak = value;
      }
    }
    return peak;
  }

  static List<HourlyForecast> _parseHourly(dynamic hourlyRaw) {
    if (hourlyRaw is! Map<String, dynamic>) return const [];

    final times = hourlyRaw['time'];
    if (times is! List) return const [];

    final temps = hourlyRaw['temperature_2m'] as List?;
    final precips = hourlyRaw['precipitation'] as List?;
    final probs = hourlyRaw['precipitation_probability'] as List?;
    final rains = hourlyRaw['rain'] as List?;
    final codes = hourlyRaw['weather_code'] as List?;

    final result = <HourlyForecast>[];
    for (var i = 0; i < times.length; i++) {
      final parsedTime = _parseDateTime(times[i]);
      if (parsedTime == null) continue;

      result.add(
        HourlyForecast(
          time: parsedTime,
          temperature2m: _doubleAt(temps, i),
          precipitation: _doubleAt(precips, i),
          precipitationProbability: _intAt(probs, i),
          rain: _doubleAt(rains, i),
          weatherCode: _intAt(codes, i),
        ),
      );
    }
    return result;
  }

  static List<DailyForecast> _parseDaily(dynamic dailyRaw) {
    if (dailyRaw is! Map<String, dynamic>) return const [];

    final times = dailyRaw['time'];
    if (times is! List) return const [];

    final maxTemps = dailyRaw['temperature_2m_max'] as List?;
    final minTemps = dailyRaw['temperature_2m_min'] as List?;
    final precipSums = dailyRaw['precipitation_sum'] as List?;
    final maxProbs = dailyRaw['precipitation_probability_max'] as List?;
    final codes = dailyRaw['weather_code'] as List?;

    final result = <DailyForecast>[];
    for (var i = 0; i < times.length; i++) {
      final parsedDate = _parseDateTime(times[i]);
      if (parsedDate == null) continue;

      result.add(
        DailyForecast(
          date: parsedDate,
          temperatureMax: _doubleAt(maxTemps, i),
          temperatureMin: _doubleAt(minTemps, i),
          precipitationSum: _doubleAt(precipSums, i),
          precipitationProbabilityMax: _intAt(maxProbs, i),
          weatherCode: _intAt(codes, i),
        ),
      );
    }
    return result;
  }
}

DateTime? _parseDateTime(dynamic value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

double? _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _doubleAt(List? list, int index) {
  if (list == null || index >= list.length) return null;
  return _toDouble(list[index]);
}

int? _intAt(List? list, int index) {
  if (list == null || index >= list.length) return null;
  return _toInt(list[index]);
}
