import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import '../utils/weather_code_mapper.dart';

/// Tarjeta de pronóstico horario con probabilidad y cantidad de lluvia (HU03).
class ForecastCard extends StatelessWidget {
  final HourlyForecast forecast;

  const ForecastCard({
    super.key,
    required this.forecast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeLabel = DateFormat('HH:mm').format(forecast.time);
    final dateLabel = DateFormat('dd/MM').format(forecast.time);
    final precip = forecast.precipitation ?? forecast.rain ?? 0.0;
    final prob = forecast.precipitationProbability;
    final temp = forecast.temperature2m;
    final isHighRain = precip >= 5.0 || (prob != null && prob >= 70);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isHighRain
              ? Colors.orange.shade400
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    dateLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              WeatherCodeMapper.iconFor(forecast.weatherCode),
              color: isHighRain
                  ? Colors.orange.shade700
                  : theme.colorScheme.primary,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    WeatherCodeMapper.descriptionFor(forecast.weatherCode),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.water_drop,
                        size: 14,
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${precip.toStringAsFixed(1)} mm',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.umbrella_outlined,
                        size: 14,
                        color: Colors.indigo.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        prob != null ? '$prob%' : 'N/D',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              temp != null ? '${temp.toStringAsFixed(1)}°C' : '--°C',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
