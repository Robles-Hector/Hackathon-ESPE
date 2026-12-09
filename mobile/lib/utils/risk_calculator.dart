import '../models/official_alert_model.dart';
import '../models/risk_assessment_model.dart';
import '../models/weather_model.dart';

/// Evaluador experimental de condiciones meteorológicas asociadas a riesgo
/// de lluvias intensas e inundaciones.
///
/// Principios de confiabilidad implementados:
/// 1. Una predicción de lluvia NO equivale automáticamente a una inundación.
/// 2. El indicador experimental siempre se diferencia de las alertas oficiales.
/// 3. El nivel rojo ([RiskLevel.officialAlert]) solo se activa con una alerta
///    oficial vigente emitida por una institución competente (INAMHI / SNGR).
/// 4. Si faltan datos meteorológicos suficientes, retorna [RiskLevel.insufficientData]
///    en lugar de mostrar una falsa sensación de seguridad.
class RiskCalculator {
  final RiskThresholds thresholds;

  static const String experimentalDisclaimer =
      'Indicador experimental basado en pronóstico meteorológico (Open-Meteo). '
      'No constituye una predicción hidrológica ni sustituye las alertas oficiales '
      'del INAMHI o la Secretaría Nacional de Gestión de Riesgos.';

  static const String officialAlertDisclaimer =
      'Esta alerta proviene de una fuente oficial registrada. Siga en todo '
      'momento las indicaciones de las autoridades locales, SNGR, INAMHI y ECU 911.';

  const RiskCalculator({
    this.thresholds = const RiskThresholds(),
  });

  RiskAssessment evaluate({
    required WeatherData? weatherData,
    List<OfficialAlert> officialAlerts = const [],
    DateTime? referenceTime,
  }) {
    final now = referenceTime ?? weatherData?.current.time ?? DateTime.now();

    // 1. Verificar primero si existe una alerta oficial vigente.
    final activeOfficialAlerts =
        officialAlerts.where((alert) => alert.isActiveAt(now)).toList();

    if (activeOfficialAlerts.isNotEmpty) {
      final primary = _pickHighestSeverity(activeOfficialAlerts);
      final factors = <String>[
        'Fuente oficial: ${primary.sourceName}.',
        primary.title,
        if (primary.affectedZones.isNotEmpty)
          'Zonas mencionadas: ${primary.affectedZones.join(', ')}.',
      ];

      if (weatherData != null) {
        final acc24h = weatherData.accumulatedPrecipitationNextHours(
          24,
          reference: now,
        );
        if (acc24h != null) {
          factors.add(
            'Pronóstico Open-Meteo (24 h): ${acc24h.toStringAsFixed(1)} mm acumulados.',
          );
        }
      }

      return RiskAssessment(
        level: RiskLevel.officialAlert,
        label: 'Alerta oficial vigente',
        summary: primary.description,
        factors: factors,
        isOfficialAlert: true,
        activeOfficialAlert: primary,
        disclaimer: officialAlertDisclaimer,
      );
    }

    // 2. Si no hay datos meteorológicos suficientes, NO inventar estado normal.
    if (weatherData == null) {
      return const RiskAssessment(
        level: RiskLevel.insufficientData,
        label: 'Sin información suficiente',
        summary:
            'No hay datos meteorológicos disponibles para evaluar las condiciones actuales.',
        factors: [
          'No se pudo obtener respuesta meteorológica vigente.',
        ],
        isOfficialAlert: false,
        disclaimer: experimentalDisclaimer,
      );
    }

    final currentPrecip =
        weatherData.current.precipitation ?? weatherData.current.rain;
    final acc6h = weatherData.accumulatedPrecipitationNextHours(
      6,
      reference: now,
    );
    final acc24h = weatherData.accumulatedPrecipitationNextHours(
      24,
      reference: now,
    );
    final peakHourly6h = weatherData.peakHourlyPrecipitationNextHours(
      6,
      reference: now,
    );
    final maxProb6h = weatherData.maxPrecipitationProbabilityNextHours(
      6,
      reference: now,
    );
    final windSpeed = weatherData.current.windSpeed10m;

    final hasMinimumInputs =
        currentPrecip != null && (acc6h != null || maxProb6h != null);

    if (!hasMinimumInputs) {
      return const RiskAssessment(
        level: RiskLevel.insufficientData,
        label: 'Sin información suficiente',
        summary:
            'Los datos meteorológicos recibidos están incompletos para calcular el indicador experimental.',
        factors: [
          'Faltan variables clave de precipitación actual o pronóstico horario.',
        ],
        isOfficialAlert: false,
        disclaimer: experimentalDisclaimer,
      );
    }

    final elevatedReasons = <String>[];
    final cautionReasons = <String>[];

    // Reglas para Atención elevada (Naranja - nunca Rojo sin fuente oficial)
    if (currentPrecip >= thresholds.elevatedCurrentRainMm) {
      elevatedReasons.add(
        'Precipitación actual intensa (${currentPrecip.toStringAsFixed(1)} mm).',
      );
    }
    if (peakHourly6h != null &&
        peakHourly6h >= thresholds.elevatedPeakHourlyMm) {
      elevatedReasons.add(
        'Pico horario previsto de ${peakHourly6h.toStringAsFixed(1)} mm/h en las próximas 6 horas.',
      );
    }
    if (acc6h != null && acc6h >= thresholds.elevatedAccumulated6hMm) {
      elevatedReasons.add(
        'Acumulación prevista de ${acc6h.toStringAsFixed(1)} mm en las próximas 6 horas.',
      );
    }
    if (acc24h != null && acc24h >= thresholds.elevatedAccumulated24hMm) {
      elevatedReasons.add(
        'Acumulación prevista de ${acc24h.toStringAsFixed(1)} mm en las próximas 24 horas.',
      );
    }
    if (windSpeed != null && windSpeed >= thresholds.elevatedWindSpeedKmh) {
      elevatedReasons.add(
        'Viento fuerte registrado (${windSpeed.toStringAsFixed(1)} km/h).',
      );
    }

    if (elevatedReasons.isNotEmpty) {
      return RiskAssessment(
        level: RiskLevel.elevated,
        label: 'Atención elevada (experimental)',
        summary:
            'Se pronostican precipitaciones importantes. En zonas vulnerables o cercanas a ríos y quebradas podrían presentarse condiciones favorables para anegamientos o inundaciones.',
        factors: elevatedReasons,
        isOfficialAlert: false,
        disclaimer: experimentalDisclaimer,
      );
    }

    // Reglas para Precaución (Amarillo)
    if (currentPrecip >= thresholds.cautionCurrentRainMm) {
      cautionReasons.add(
        'Precipitación actual detectada (${currentPrecip.toStringAsFixed(1)} mm).',
      );
    }
    if (acc6h != null && acc6h >= thresholds.cautionAccumulated6hMm) {
      cautionReasons.add(
        'Lluvia acumulada prevista de ${acc6h.toStringAsFixed(1)} mm en las próximas 6 horas.',
      );
    }
    if (acc24h != null && acc24h >= thresholds.cautionAccumulated24hMm) {
      cautionReasons.add(
        'Lluvia acumulada prevista de ${acc24h.toStringAsFixed(1)} mm en las próximas 24 horas.',
      );
    }
    if (maxProb6h != null && maxProb6h >= thresholds.cautionProbabilityPercent) {
      cautionReasons.add(
        'Probabilidad de precipitación de hasta $maxProb6h% en las próximas 6 horas.',
      );
    }

    if (cautionReasons.isNotEmpty) {
      return RiskAssessment(
        level: RiskLevel.caution,
        label: 'Precaución (experimental)',
        summary:
            'Se esperan lluvias en las próximas horas. Mantenga seguimiento del pronóstico y verifique los boletines oficiales de su cantón.',
        factors: cautionReasons,
        isOfficialAlert: false,
        disclaimer: experimentalDisclaimer,
      );
    }

    // Condiciones normales (Verde)
    final normalFactors = <String>[
      'Precipitación actual baja (${currentPrecip.toStringAsFixed(1)} mm).',
      if (acc6h != null)
        'Acumulación prevista en 6 h: ${acc6h.toStringAsFixed(1)} mm.',
      if (maxProb6h != null)
        'Probabilidad máxima de lluvia en 6 h: $maxProb6h%.',
    ];

    return RiskAssessment(
      level: RiskLevel.normal,
      label: 'Condiciones normales (experimental)',
      summary:
          'No se detectan indicadores meteorológicos relevantes de lluvia intensa en el pronóstico inmediato.',
      factors: normalFactors,
      isOfficialAlert: false,
      disclaimer: experimentalDisclaimer,
    );
  }

  OfficialAlert _pickHighestSeverity(List<OfficialAlert> alerts) {
    alerts.sort((a, b) => b.severity.index.compareTo(a.severity.index));
    return alerts.first;
  }
}
