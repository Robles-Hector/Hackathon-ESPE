/// Severidad de una alerta oficial emitida por una institución competente.
enum OfficialAlertSeverity {
  advisory,
  warning,
  critical,
}

/// Representa una alerta emitida exclusivamente por fuentes oficiales
/// (como INAMHI o Secretaría Nacional de Gestión de Riesgos).
class OfficialAlert {
  final String id;
  final String sourceName;
  final String title;
  final String description;
  final OfficialAlertSeverity severity;
  final DateTime issuedAt;
  final DateTime? expiresAt;
  final String referenceUrl;
  final List<String> affectedZones;

  const OfficialAlert({
    required this.id,
    required this.sourceName,
    required this.title,
    required this.description,
    required this.severity,
    required this.issuedAt,
    this.expiresAt,
    required this.referenceUrl,
    this.affectedZones = const [],
  });

  bool isActiveAt(DateTime timestamp) {
    if (expiresAt == null) return true;
    return !timestamp.isAfter(expiresAt!);
  }
}

/// Referencia a un portal institucional ecuatoriano de monitoreo oficial.
class OfficialSourceReference {
  final String name;
  final String acronym;
  final String description;
  final String portalUrl;
  final bool hasAutomatedApiFeed;

  const OfficialSourceReference({
    required this.name,
    required this.acronym,
    required this.description,
    required this.portalUrl,
    required this.hasAutomatedApiFeed,
  });
}
