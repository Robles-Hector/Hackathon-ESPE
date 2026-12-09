import 'package:alerta_nino/models/risk_assessment_model.dart';
import 'package:alerta_nino/utils/prevention_recommendations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PreventionRecommendations', () {
    test('provee recomendaciones no vacías para todos los niveles de riesgo', () {
      for (final level in RiskLevel.values) {
        final actions = PreventionRecommendations.immediateActionsFor(level);
        expect(actions, isNotEmpty, reason: 'Nivel sin recomendaciones: $level');
      }
    });

    test('la guía comunitaria cubre Antes, Durante y Después', () {
      final phases = PreventionRecommendations.fullCommunityGuide
          .map((section) => section.phase.toLowerCase())
          .toList();

      expect(phases.any((p) => p.contains('antes')), isTrue);
      expect(phases.any((p) => p.contains('durante')), isTrue);
      expect(phases.any((p) => p.contains('después')), isTrue);
    });
  });
}
