import 'package:flutter/material.dart';

import '../models/risk_assessment_model.dart';

/// Componente visual del indicador experimental de riesgo y alertas oficiales (HU05).
class RiskIndicator extends StatelessWidget {
  final RiskAssessment assessment;
  final bool showFactors;

  const RiskIndicator({
    super.key,
    required this.assessment,
    this.showFactors = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _paletteFor(assessment.level);

    return Card(
      elevation: 0,
      color: palette.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.border, width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(palette.icon, color: palette.foreground, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assessment.isOfficialAlert
                            ? 'ALERTA OFICIAL'
                            : 'INDICADOR EXPERIMENTAL',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.foreground,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        assessment.label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: palette.foreground,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              assessment.summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (showFactors && assessment.factors.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Factores evaluados:',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              ...assessment.factors.map(
                (factor) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• ',
                        style: TextStyle(
                          color: palette.foreground,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          factor,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(180),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                assessment.disclaimer,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _RiskPalette _paletteFor(RiskLevel level) {
    switch (level) {
      case RiskLevel.normal:
        return _RiskPalette(
          background: const Color(0xFFEAF7EE),
          border: const Color(0xFF2E7D32),
          foreground: const Color(0xFF1B5E20),
          icon: Icons.check_circle_outline,
        );
      case RiskLevel.caution:
        return _RiskPalette(
          background: const Color(0xFFFFF8E1),
          border: const Color(0xFFF9A825),
          foreground: const Color(0xFF8D5B00),
          icon: Icons.warning_amber_rounded,
        );
      case RiskLevel.elevated:
        return _RiskPalette(
          background: const Color(0xFFFFF0E0),
          border: const Color(0xFFE65100),
          foreground: const Color(0xFFBF360C),
          icon: Icons.flood_outlined,
        );
      case RiskLevel.officialAlert:
        return _RiskPalette(
          background: const Color(0xFFFFEBEE),
          border: const Color(0xFFC62828),
          foreground: const Color(0xFFB71C1C),
          icon: Icons.campaign_outlined,
        );
      case RiskLevel.insufficientData:
        return _RiskPalette(
          background: const Color(0xFFF1F5F9),
          border: const Color(0xFF64748B),
          foreground: const Color(0xFF334155),
          icon: Icons.info_outline,
        );
    }
  }
}

class _RiskPalette {
  final Color background;
  final Color border;
  final Color foreground;
  final IconData icon;

  const _RiskPalette({
    required this.background,
    required this.border,
    required this.foreground,
    required this.icon,
  });
}
