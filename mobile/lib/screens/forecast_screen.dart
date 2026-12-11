import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../utils/weather_code_mapper.dart';
import '../widgets/forecast_card.dart';

/// Pantalla de pronóstico de precipitaciones por hora y próximos 3 días (HU03).
class ForecastScreen extends StatefulWidget {
  final AppLocation location;
  final WeatherData? weatherData;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  const ForecastScreen({
    super.key,
    required this.location,
    required this.weatherData,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  int _selectedHoursWindow = 24;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = widget.weatherData;

    if (widget.isLoading && data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (data == null || data.hourly.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              const Text(
                'No hay datos de pronóstico disponibles para esta ubicación.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: widget.onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Actualizar pronóstico'),
              ),
            ],
          ),
        ),
      );
    }

    final hourlySlice = data.nextHours(_selectedHoursWindow);
    final accumulated =
        data.accumulatedPrecipitationNextHours(_selectedHoursWindow);
    final maxProb =
        data.maxPrecipitationProbabilityNextHours(_selectedHoursWindow);

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Pronóstico para ${widget.location.displayName}',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Próximas ${hourlySlice.length} h desde ahora · '
            'Precipitación acumulada: '
            '${accumulated != null ? '${accumulated.toStringAsFixed(1)} mm' : 'N/D'}'
            ' · Probabilidad máx.: ${maxProb != null ? '$maxProb%' : 'N/D'}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (data.daily.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Resumen de los próximos 3 días',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 162,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: data.daily.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final day = data.daily[index];
                  return _DailySummaryTile(day: day);
                },
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Detalle por hora',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 24, label: Text('24 h')),
                  ButtonSegment(value: 72, label: Text('3 días')),
                ],
                selected: {_selectedHoursWindow},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedHoursWindow = selection.first;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...hourlySlice.map((item) => ForecastCard(forecast: item)),
        ],
      ),
    );
  }
}

class _DailySummaryTile extends StatelessWidget {
  final DailyForecast day;

  const _DailySummaryTile({required this.day});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateLabel = DateFormat('dd/MM').format(day.date);

    return Container(
      width: 148,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(110),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                WeatherCodeMapper.iconFor(day.weatherCode),
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
          Text(
            '${day.temperatureMin?.toStringAsFixed(0) ?? '--'}° / '
            '${day.temperatureMax?.toStringAsFixed(0) ?? '--'}°C',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lluvia: ${day.precipitationSum?.toStringAsFixed(1) ?? 'N/D'} mm',
                style: theme.textTheme.bodySmall,
              ),
              Text(
                'Prob. máx.: ${day.precipitationProbabilityMax != null ? '${day.precipitationProbabilityMax}%' : 'N/D'}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
