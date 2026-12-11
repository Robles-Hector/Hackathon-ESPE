import 'location_model.dart';
import 'risk_assessment_model.dart';

/// Registro del historial básico de consultas meteorológicas recientes.
class QueryHistoryEntry {
  final AppLocation location;
  final double? temperature2m;
  final RiskLevel riskLevel;
  final DateTime consultedAt;

  const QueryHistoryEntry({
    required this.location,
    required this.temperature2m,
    required this.riskLevel,
    required this.consultedAt,
  });

  Map<String, dynamic> toJson() => {
        'name': location.name,
        'province': location.province,
        'latitude': location.latitude,
        'longitude': location.longitude,
        'isCurrentGps': location.isCurrentGps,
        'temperature2m': temperature2m,
        'riskLevel': riskLevel.name,
        'consultedAt': consultedAt.toIso8601String(),
      };

  factory QueryHistoryEntry.fromJson(Map<String, dynamic> json) {
    final levelName = json['riskLevel'] as String?;
    final parsedLevel = RiskLevel.values.firstWhere(
      (l) => l.name == levelName,
      orElse: () => RiskLevel.insufficientData,
    );

    return QueryHistoryEntry(
      location: AppLocation(
        name: (json['name'] as String?) ?? 'Localidad',
        province: (json['province'] as String?) ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
        isCurrentGps: (json['isCurrentGps'] as bool?) ?? false,
      ),
      temperature2m: (json['temperature2m'] as num?)?.toDouble(),
      riskLevel: parsedLevel,
      consultedAt: DateTime.tryParse((json['consultedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
