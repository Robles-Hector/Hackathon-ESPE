/// Severidad reportada por un habitante de la comunidad (HU10).
///
/// IMPORTANTE: Los reportes ciudadanos son colaborativos y locales en este MVP;
/// nunca reemplazan ni deben confundirse con alertas oficiales del INAMHI o SNGR.
enum ReportSeverity {
  waterlogging,
  moderateFlood,
  overflowOrLandslide,
}

extension ReportSeverityLabel on ReportSeverity {
  String get label {
    switch (this) {
      case ReportSeverity.waterlogging:
        return 'Encharcamiento / acumulación';
      case ReportSeverity.moderateFlood:
        return 'Inundación moderada';
      case ReportSeverity.overflowOrLandslide:
        return 'Desbordamiento o deslizamiento';
    }
  }
}

/// Reporte comunitario de incidente asociado a lluvias o inundaciones (HU10).
class CommunityReport {
  final String id;
  final String locationName;
  final String province;
  final double latitude;
  final double longitude;
  final ReportSeverity severity;
  final String description;
  final DateTime createdAt;

  const CommunityReport({
    required this.id,
    required this.locationName,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.severity,
    required this.description,
    required this.createdAt,
  });

  String get displayLocation =>
      province.isEmpty ? locationName : '$locationName, $province';

  Map<String, dynamic> toJson() => {
        'id': id,
        'locationName': locationName,
        'province': province,
        'latitude': latitude,
        'longitude': longitude,
        'severity': severity.name,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CommunityReport.fromJson(Map<String, dynamic> json) {
    final severityName = json['severity'] as String?;
    final parsedSeverity = ReportSeverity.values.firstWhere(
      (s) => s.name == severityName,
      orElse: () => ReportSeverity.waterlogging,
    );

    return CommunityReport(
      id: (json['id'] as String?) ?? '',
      locationName: (json['locationName'] as String?) ?? 'Ubicación sin nombre',
      province: (json['province'] as String?) ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      severity: parsedSeverity,
      description: (json['description'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
