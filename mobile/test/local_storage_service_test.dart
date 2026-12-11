import 'package:alerta_nino/models/alert_preferences_model.dart';
import 'package:alerta_nino/models/community_report_model.dart';
import 'package:alerta_nino/models/location_model.dart';
import 'package:alerta_nino/models/query_history_model.dart';
import 'package:alerta_nino/models/risk_assessment_model.dart';
import 'package:alerta_nino/services/local_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalStorageService', () {
    const storage = LocalStorageService();

    test('guarda y recupera reportes comunitarios (HU10)', () async {
      final report = CommunityReport(
        id: 'rep_1',
        locationName: 'Babahoyo',
        province: 'Los Ríos',
        latitude: -1.8022,
        longitude: -79.5344,
        severity: ReportSeverity.moderateFlood,
        description: 'Agua acumulada en la avenida principal.',
        createdAt: DateTime(2026, 12, 11, 7, 20),
      );

      await storage.saveCommunityReports([report]);
      final loaded = await storage.loadCommunityReports();

      expect(loaded, hasLength(1));
      expect(loaded.first.id, 'rep_1');
      expect(loaded.first.severity, ReportSeverity.moderateFlood);
      expect(loaded.first.description, contains('avenida principal'));
    });

    test('registra historial de consultas deduplicado y limitado', () async {
      const quito = AppLocation(
        name: 'Quito',
        province: 'Pichincha',
        latitude: -0.1807,
        longitude: -78.4678,
      );
      const guayaquil = AppLocation(
        name: 'Guayaquil',
        province: 'Guayas',
        latitude: -2.1894,
        longitude: -79.8891,
      );

      await storage.recordQueryHistory(
        QueryHistoryEntry(
          location: quito,
          temperature2m: 13.0,
          riskLevel: RiskLevel.normal,
          consultedAt: DateTime(2026, 12, 11, 7, 0),
        ),
      );
      await storage.recordQueryHistory(
        QueryHistoryEntry(
          location: guayaquil,
          temperature2m: 26.5,
          riskLevel: RiskLevel.elevated,
          consultedAt: DateTime(2026, 12, 11, 7, 5),
        ),
      );
      final updated = await storage.recordQueryHistory(
        QueryHistoryEntry(
          location: quito,
          temperature2m: 14.2,
          riskLevel: RiskLevel.caution,
          consultedAt: DateTime(2026, 12, 11, 7, 10),
        ),
      );

      expect(updated, hasLength(2));
      expect(updated.first.location.name, 'Quito');
      expect(updated.first.temperature2m, 14.2);
      expect(updated.last.location.name, 'Guayaquil');
    });

    test('persiste preferencias de avisos locales (HU11) y evalúa umbrales', () async {
      const prefs = AlertPreferences(
        enabled: true,
        notifyOnCaution: true,
        notifyOnElevated: true,
      );

      await storage.saveAlertPreferences(prefs);
      final loaded = await storage.loadAlertPreferences();

      expect(loaded.enabled, isTrue);
      expect(loaded.shouldNotifyFor(RiskLevel.normal), isFalse);
      expect(loaded.shouldNotifyFor(RiskLevel.caution), isTrue);
      expect(loaded.shouldNotifyFor(RiskLevel.elevated), isTrue);
      expect(loaded.shouldNotifyFor(RiskLevel.officialAlert), isTrue);

      final disabled = loaded.copyWith(enabled: false);
      expect(disabled.shouldNotifyFor(RiskLevel.elevated), isFalse);
    });
  });
}
