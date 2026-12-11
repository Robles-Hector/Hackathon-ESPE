import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/alert_preferences_model.dart';
import '../models/community_report_model.dart';
import '../models/official_alert_model.dart';
import '../models/risk_assessment_model.dart';
import '../services/official_sources_service.dart';
import '../utils/prevention_recommendations.dart';
import '../widgets/risk_indicator.dart';

/// Pantalla de alertas oficiales, indicador experimental, reportes comunitarios
/// (HU10), configuración de avisos preventivos locales (HU11) y guía de prevención.
class AlertsScreen extends StatelessWidget {
  final RiskAssessment riskAssessment;
  final List<OfficialAlert> officialAlerts;
  final OfficialSourcesService officialSourcesService;
  final List<CommunityReport> communityReports;
  final AlertPreferences alertPreferences;
  final VoidCallback? onOpenReportForm;
  final ValueChanged<String>? onDeleteReport;
  final ValueChanged<AlertPreferences>? onUpdateAlertPreferences;
  final Future<bool> Function(Uri uri)? onOpenPortal;

  const AlertsScreen({
    super.key,
    required this.riskAssessment,
    required this.officialAlerts,
    required this.officialSourcesService,
    this.communityReports = const [],
    this.alertPreferences = const AlertPreferences(),
    this.onOpenReportForm,
    this.onDeleteReport,
    this.onUpdateAlertPreferences,
    this.onOpenPortal,
  });

  Future<void> _openOfficialPortal(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;

    final launched = onOpenPortal != null
        ? await onOpenPortal!(uri)
        : await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo abrir el portal oficial ($rawUrl).'),
        ),
      );
    }
  }

  Future<void> _openEmergencyDialer(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: '911');
    final launched = onOpenPortal != null
        ? await onOpenPortal!(uri)
        : await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir la app de teléfono en este dispositivo. Marca manualmente el 911.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final immediateActions =
        PreventionRecommendations.immediateActionsFor(riskAssessment.level);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Alertas oficiales (Ecuador)',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (officialAlerts.isEmpty)
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerHighest.withAlpha(110),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      officialSourcesService.hasLiveOfficialFeed
                          ? 'No existen alertas oficiales vigentes para esta zona.'
                          : 'Este MVP aún no cuenta con conexión API directa a los visores oficiales. '
                              'Por seguridad, no se muestran alertas oficiales simuladas. '
                              'Toca los portales oficiales abajo para verificar boletines del INAMHI y la SNGR.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...officialAlerts.map(
            (alert) => Card(
              elevation: 0,
              color: const Color(0xFFFFEBEE),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFFC62828)),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.campaign,
                  color: Color(0xFFB71C1C),
                ),
                title: Text(
                  '${alert.sourceName}: ${alert.title}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(alert.description),
              ),
            ),
          ),
        const SizedBox(height: 10),
        ...officialSourcesService.officialReferences.map(
          (ref) => Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: ListTile(
              onTap: () => _openOfficialPortal(context, ref.portalUrl),
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  ref.acronym.substring(0, 2),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              title: Text(
                '${ref.acronym} — ${ref.name}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(ref.description),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ref.portalUrl,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: Icon(
                Icons.open_in_new,
                size: 18,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Evaluación meteorológica experimental',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        RiskIndicator(assessment: riskAssessment),
        const SizedBox(height: 16),
        Text(
          'Avisos y notificaciones preventivas (HU11)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Activar notificaciones preventivas'),
                subtitle: const Text(
                  'Dentro de la app muestra un aviso interno. Fuera de la app consulta silenciosamente cada ~25 min (solo con internet) y envía una única notificación no acumulable al teléfono.',
                ),
                value: alertPreferences.enabled,
                onChanged: onUpdateAlertPreferences == null
                    ? null
                    : (val) => onUpdateAlertPreferences!(
                          alertPreferences.copyWith(enabled: val),
                        ),
              ),
              if (alertPreferences.enabled) ...[
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Avisar en Precaución (Amarillo)'),
                  value: alertPreferences.notifyOnCaution,
                  onChanged: onUpdateAlertPreferences == null
                      ? null
                      : (val) => onUpdateAlertPreferences!(
                            alertPreferences.copyWith(notifyOnCaution: val),
                          ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Avisar en Atención elevada (Naranja)'),
                  value: alertPreferences.notifyOnElevated,
                  onChanged: onUpdateAlertPreferences == null
                      ? null
                      : (val) => onUpdateAlertPreferences!(
                            alertPreferences.copyWith(notifyOnElevated: val),
                          ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Reportes comunitarios (HU10)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (onOpenReportForm != null)
              FilledButton.tonalIcon(
                onPressed: onOpenReportForm,
                icon: const Icon(Icons.add_alert_outlined, size: 18),
                label: const Text('Reportar'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Los reportes ciudadanos son locales/colaborativos y se muestran '
          'separados de las alertas oficiales del INAMHI y SNGR.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (communityReports.isEmpty)
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: const ListTile(
              leading: Icon(Icons.campaign_outlined),
              title: Text('Sin reportes comunitarios registrados'),
              subtitle: Text(
                'Usa el botón "Reportar" para registrar anegamientos o crecidas en tu sector.',
              ),
            ),
          )
        else
          ...communityReports.map(
            (report) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.purple.shade200),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.purple.shade50,
                  child: Icon(
                    Icons.report_problem_outlined,
                    color: Colors.purple.shade700,
                  ),
                ),
                title: Text(
                  '${report.displayLocation} · ${report.severity.label}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(report.description),
                    const SizedBox(height: 4),
                    Text(
                      'Reporte ciudadano (no oficial) · '
                      '${DateFormat('dd/MM HH:mm').format(report.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.purple.shade700,
                      ),
                    ),
                  ],
                ),
                trailing: onDeleteReport == null
                    ? null
                    : IconButton(
                        tooltip: 'Eliminar reporte',
                        onPressed: () => onDeleteReport!(report.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'Acciones recomendadas ahora',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: immediateActions
                  .map(
                    (action) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(action)),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Guía comunitaria de prevención',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...PreventionRecommendations.fullCommunityGuide.map(
          (section) => Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: ExpansionTile(
              title: Text(
                section.phase,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              children: section.items
                  .map(
                    (tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• '),
                          Expanded(child: Text(tip)),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Colors.red.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.red.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.emergency_outlined,
                      color: Colors.red.shade700,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Emergencias en Ecuador: ECU 911',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Ante inundaciones, deslizamientos o riesgo inminente, comuníquese al 9-1-1. '
                  'El botón abre el marcador con el 911 listo sin iniciar la llamada automáticamente.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _openEmergencyDialer(context),
                    icon: const Icon(Icons.dialpad),
                    label: const Text('Marcar 911'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
