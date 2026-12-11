/// Zona referencial históricamente monitoreada durante eventos de El Niño
/// en Ecuador.
///
/// IMPORTANTE: Estos polígonos/radios son únicamente referencias geográficas
/// orientativas para el MVP del hackathon y NO constituyen una capa GIS oficial
/// de la Secretaría Nacional de Gestión de Riesgos (SNGR).
class VulnerableZoneReference {
  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final String note;

  const VulnerableZoneReference({
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.note,
  });
}

class EcuadorVulnerableZones {
  EcuadorVulnerableZones._();

  static const String officialSngrMapUrl =
      'https://www.gestionderiesgos.gob.ec/monitoreo-de-inundaciones/';

  static const String disclaimer =
      'Zonas referenciales orientativas por historial de lluvias intensas en '
      'El Niño. No sustituyen las capas oficiales de amenaza de la SNGR.';

  static const List<VulnerableZoneReference> referenceZones = [
    VulnerableZoneReference(
      name: 'Cuenca baja del Guayas (Guayaquil)',
      province: 'Guayas',
      latitude: -2.1894,
      longitude: -79.8891,
      radiusMeters: 18000,
      note: 'Zona costera con historial de anegamientos por lluvias intensas y marea alta.',
    ),
    VulnerableZoneReference(
      name: 'Babahoyo y cuenca del río Babahoyo',
      province: 'Los Ríos',
      latitude: -1.8022,
      longitude: -79.5344,
      radiusMeters: 16000,
      note: 'Planicie fluvial frecuentemente monitoreada por crecidas estacionales.',
    ),
    VulnerableZoneReference(
      name: 'Milagro y zonas agrícolas bajas',
      province: 'Guayas',
      latitude: -2.1340,
      longitude: -79.5942,
      radiusMeters: 14000,
      note: 'Sector vulnerable a desbordamientos de esteros y ríos locales.',
    ),
    VulnerableZoneReference(
      name: 'Chone y valle del río Chone',
      province: 'Manabí',
      latitude: -0.6982,
      longitude: -80.0936,
      radiusMeters: 15000,
      note: 'Cantón con historial recurrente de inundaciones durante El Niño.',
    ),
    VulnerableZoneReference(
      name: 'Esmeraldas y desembocadura',
      province: 'Esmeraldas',
      latitude: 0.9682,
      longitude: -79.6517,
      radiusMeters: 14000,
      note: 'Zona costera norte monitoreada por crecidas de ríos y deslizamientos.',
    ),
    VulnerableZoneReference(
      name: 'Machala y perfil costero sur',
      province: 'El Oro',
      latitude: -3.2581,
      longitude: -79.9554,
      radiusMeters: 13000,
      note: 'Sector urbano-costero con drenaje sensible a lluvias acumuladas.',
    ),
  ];
}
