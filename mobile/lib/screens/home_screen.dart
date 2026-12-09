import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/location_model.dart';
import '../models/risk_assessment_model.dart';
import '../models/weather_model.dart';
import '../utils/prevention_recommendations.dart';
import '../utils/weather_code_mapper.dart';
import '../widgets/risk_indicator.dart';
import '../widgets/weather_card.dart';

/// Pantalla principal: ubicación, clima actual, indicadores y riesgo (HU01, HU02, HU04, HU05).
class HomeScreen extends StatelessWidget {
  final AppLocation location;
  final WeatherData? weatherData;
  final RiskAssessment riskAssessment;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenLocationSelector;
  final VoidCallback onRequestGps;

  const HomeScreen({
    super.key,
    required this.location,
    required this.weatherData,
    required this.riskAssessment,
    required this.isLoading,
    required this.errorMessage,
    required this.onRefresh,
    required this.onOpenLocationSelector,
    required this.onRequestGps,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = weatherData?.current;
    final updatedTime = current?.time ?? weatherData?.fetchedAt;
    final immediateActions =
        PreventionRecommendations.immediateActionsFor(riskAssessment.level);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _LocationHeader(
            location: location,
            onOpenLocationSelector: onOpenLocationSelector,
            onRequestGps: onRequestGps,
          ),
          const SizedBox(height: 12),
          if (errorMessage != null) ...[
            _ErrorBanner(
              message: errorMessage!,
              onRetry: onRefresh,
            ),
            const SizedBox(height: 12),
          ],
          if (isLoading && weatherData == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Consultando datos meteorológicos en Open-Meteo...'),
                  ],
                ),
              ),
            )
          else ...[
            _CurrentHeroCard(
              current: current,
              updatedTime: updatedTime,
              isLoading: isLoading,
            ),
            const SizedBox(height: 14),
            RiskIndicator(assessment: riskAssessment),
            const SizedBox(height: 14),
            Text(
              'Indicadores meteorológicos',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: [
                WeatherCard(
                  icon: Icons.thermostat_outlined,
                  title: 'Temperatura',
                  value: current?.temperature2m != null
                      ? '${current!.temperature2m!.toStringAsFixed(1)} °C'
                      : 'N/D',
                  subtitle: 'A 2 metros de altura',
                  accentColor: Colors.deepOrange,
                ),
                WeatherCard(
                  icon: Icons.water_drop_outlined,
                  title: 'Humedad',
                  value: current?.relativeHumidity2m != null
                      ? '${current!.relativeHumidity2m}%'
                      : 'N/D',
                  subtitle: 'Humedad relativa',
                  accentColor: Colors.blue,
                ),
                WeatherCard(
                  icon: Icons.umbrella_outlined,
                  title: 'Precipitación',
                  value: current?.precipitation != null
                      ? '${current!.precipitation!.toStringAsFixed(1)} mm'
                      : 'N/D',
                  subtitle: current?.rain != null
                      ? 'Lluvia: ${current!.rain!.toStringAsFixed(1)} mm'
                      : 'Sin lectura de lluvia',
                  accentColor: Colors.indigo,
                ),
                WeatherCard(
                  icon: Icons.air,
                  title: 'Viento',
                  value: current?.windSpeed10m != null
                      ? '${current!.windSpeed10m!.toStringAsFixed(1)} km/h'
                      : 'N/D',
                  subtitle: 'Velocidad a 10 m',
                  accentColor: Colors.teal,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Recomendación inmediata',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: immediateActions
                      .take(3)
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LocationHeader extends StatelessWidget {
  final AppLocation location;
  final VoidCallback onOpenLocationSelector;
  final VoidCallback onRequestGps;

  const _LocationHeader({
    required this.location,
    required this.onOpenLocationSelector,
    required this.onRequestGps,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withAlpha(110),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onOpenLocationSelector,
        leading: Icon(
          location.isCurrentGps ? Icons.gps_fixed : Icons.location_on_outlined,
          color: theme.colorScheme.primary,
        ),
        title: Text(
          location.displayName,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('Coord.: ${location.formattedCoordinates}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Actualizar con GPS',
              onPressed: onRequestGps,
              icon: const Icon(Icons.my_location),
            ),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }
}

class _CurrentHeroCard extends StatelessWidget {
  final CurrentWeather? current;
  final DateTime? updatedTime;
  final bool isLoading;

  const _CurrentHeroCard({
    required this.current,
    required this.updatedTime,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updatedLabel = updatedTime != null
        ? 'Actualizado: ${DateFormat('dd/MM/yyyy HH:mm').format(updatedTime!)}'
        : 'Sin fecha de actualización disponible';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                WeatherCodeMapper.iconFor(current?.weatherCode),
                color: Colors.white,
                size: 46,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      current?.temperature2m != null
                          ? '${current!.temperature2m!.toStringAsFixed(1)} °C'
                          : '-- °C',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      WeatherCodeMapper.descriptionFor(current?.weatherCode),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white.withAlpha(235),
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.schedule, color: Colors.white70, size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$updatedLabel · Fuente: Open-Meteo',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withAlpha(220),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorBanner({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.red.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.red.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.red.shade700),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: Colors.red.shade900),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
