import 'package:flutter/material.dart';

import '../models/community_report_model.dart';
import '../models/location_model.dart';

/// Formulario modal para registrar un reporte comunitario de inundación (HU10).
class CommunityReportSheet extends StatefulWidget {
  final AppLocation currentLocation;
  final ValueChanged<CommunityReport> onSubmit;

  const CommunityReportSheet({
    super.key,
    required this.currentLocation,
    required this.onSubmit,
  });

  @override
  State<CommunityReportSheet> createState() => _CommunityReportSheetState();
}

class _CommunityReportSheetState extends State<CommunityReportSheet> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  ReportSeverity _severity = ReportSeverity.waterlogging;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final now = DateTime.now();
    final report = CommunityReport(
      id: 'rep_${now.microsecondsSinceEpoch}',
      locationName: widget.currentLocation.name,
      province: widget.currentLocation.province,
      latitude: widget.currentLocation.latitude,
      longitude: widget.currentLocation.longitude,
      severity: _severity,
      description: _descriptionController.text.trim(),
      createdAt: now,
    );

    widget.onSubmit(report);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Reportar inundación o incidente (HU10)',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ubicación: ${widget.currentLocation.displayName} '
                  '(${widget.currentLocation.formattedCoordinates})',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Nivel del incidente',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<ReportSeverity>(
                  initialValue: _severity,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: ReportSeverity.values
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _severity = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  maxLength: 200,
                  decoration: const InputDecoration(
                    labelText: 'Descripción breve del sector',
                    hintText:
                        'Ej.: Calle anegada cerca del puente, agua alcanza la vereda.',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 5) {
                      return 'Describe brevemente la situación (mínimo 5 caracteres).';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Text(
                    'Reporte ciudadano local (no oficial). En caso de emergencia '
                    'real comuníquese de inmediato al ECU 911.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.send),
                    label: const Text('Guardar reporte comunitario'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
