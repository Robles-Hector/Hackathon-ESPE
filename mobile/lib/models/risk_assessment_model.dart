import 'official_alert_model.dart';

/// Niveles de clasificación del indicador experimental y alerta oficial.
///
/// IMPORTANTE: [officialAlert] (Rojo) solo se asigna cuando existe una alerta
/// oficial vigente de una autoridad competente (INAMHI / SNGR). Nunca se activa
/// únicamente por pronóstico de lluvia de Open-Meteo.
enum RiskLevel {
  insufficientData,
  normal,
  caution,
  elevated,
  officialAlert,
}

/// Umbrales configurables para el indicador experimental de condiciones.
///
/// Justificación inicial de referencia (provisional para MVP del hackathon):
/// - **Precaución (Amarillo)**:
///   - `cautionCurrentRainMm = 0.5 mm`: inicio de lluvia perceptible/continua.
///   - `cautionAccumulated6hMm = 5.0 mm` / `cautionAccumulated24hMm = 15.0 mm`:
///     acumulación ligera-moderada que justifica seguimiento en zonas urbanas con
///     drenaje sensible.
///   - `cautionProbabilityPercent = 60%`: alta probabilidad de lluvia en 6 h.
///   - `elevatedWindSpeedKmh = 45.0 km/h`: ráfaga/viento fuerte sostenido
///     (escala Beaufort 6+), evaluado como factor de precaución (PR #15) y no
///     como detonante independiente de riesgo elevado de inundación.
/// - **Atención elevada (Naranja)**:
///   - `elevatedCurrentRainMm = 7.5 mm` / `elevatedPeakHourlyMm = 10.0 mm/h`:
///     lluvia fuerte según rangos meteorológicos de intensidad horaria (OMM/WMO,
///     > 7.6–10 mm/h), capaz de generar escorrentía rápida y encharcamientos.
///   - `elevatedAccumulated6hMm = 20.0 mm` / `elevatedAccumulated24hMm = 45.0 mm`:
///     acumulación importante en ventanas cortas y diarias que puede saturar
///     suelos o alcantarillado en sectores vulnerables de Costa y Sierra.
///
/// IMPORTANTE: Son parámetros experimentales configurables. No sustituyen un
/// modelo hidrológico ni deben calibrarse sin series históricas del INAMHI y
/// mapas de susceptibilidad de la SNGR.
class RiskThresholds {
  final double cautionCurrentRainMm;
  final double cautionAccumulated6hMm;
  final double cautionAccumulated24hMm;
  final int cautionProbabilityPercent;

  final double elevatedCurrentRainMm;
  final double elevatedPeakHourlyMm;
  final double elevatedAccumulated6hMm;
  final double elevatedAccumulated24hMm;
  final double elevatedWindSpeedKmh;

  const RiskThresholds({
    this.cautionCurrentRainMm = 0.5,
    this.cautionAccumulated6hMm = 5.0,
    this.cautionAccumulated24hMm = 15.0,
    this.cautionProbabilityPercent = 60,
    this.elevatedCurrentRainMm = 7.5,
    this.elevatedPeakHourlyMm = 10.0,
    this.elevatedAccumulated6hMm = 20.0,
    this.elevatedAccumulated24hMm = 45.0,
    this.elevatedWindSpeedKmh = 45.0,
  });
}

/// Resultado explicable de la evaluación de condiciones meteorológicas.
class RiskAssessment {
  final RiskLevel level;
  final String label;
  final String summary;
  final List<String> factors;
  final bool isOfficialAlert;
  final OfficialAlert? activeOfficialAlert;
  final String disclaimer;

  const RiskAssessment({
    required this.level,
    required this.label,
    required this.summary,
    required this.factors,
    required this.isOfficialAlert,
    this.activeOfficialAlert,
    required this.disclaimer,
  });
}
