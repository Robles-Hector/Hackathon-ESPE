import 'risk_assessment_model.dart';

/// Preferencias de avisos preventivos locales dentro de la aplicación (HU11).
///
/// Nota de transparencia: en el MVP sin servidor/Firebase, estas alertas operan
/// de manera local al consultar o actualizar el clima en la aplicación.
class AlertPreferences {
  final bool enabled;
  final bool notifyOnCaution;
  final bool notifyOnElevated;

  const AlertPreferences({
    this.enabled = true,
    this.notifyOnCaution = false,
    this.notifyOnElevated = true,
  });

  AlertPreferences copyWith({
    bool? enabled,
    bool? notifyOnCaution,
    bool? notifyOnElevated,
  }) {
    return AlertPreferences(
      enabled: enabled ?? this.enabled,
      notifyOnCaution: notifyOnCaution ?? this.notifyOnCaution,
      notifyOnElevated: notifyOnElevated ?? this.notifyOnElevated,
    );
  }

  /// Determina si debe mostrarse un aviso preventivo in-app para [level].
  bool shouldNotifyFor(RiskLevel level) {
    if (!enabled) return false;
    switch (level) {
      case RiskLevel.officialAlert:
        return true;
      case RiskLevel.elevated:
        return notifyOnElevated;
      case RiskLevel.caution:
        return notifyOnCaution;
      case RiskLevel.normal:
      case RiskLevel.insufficientData:
        return false;
    }
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'notifyOnCaution': notifyOnCaution,
        'notifyOnElevated': notifyOnElevated,
      };

  factory AlertPreferences.fromJson(Map<String, dynamic> json) {
    return AlertPreferences(
      enabled: (json['enabled'] as bool?) ?? true,
      notifyOnCaution: (json['notifyOnCaution'] as bool?) ?? false,
      notifyOnElevated: (json['notifyOnElevated'] as bool?) ?? true,
    );
  }
}
