import 'package:flutter/material.dart';

import '../models/location_model.dart';
import '../utils/ecuador_locations.dart';

/// Hoja modal para elegir una localidad de Ecuador manualmente o usar GPS (HU02).
class LocationSelectorSheet extends StatelessWidget {
  final AppLocation currentLocation;
  final ValueChanged<AppLocation> onSelectLocation;
  final VoidCallback onUseGps;

  const LocationSelectorSheet({
    super.key,
    required this.currentLocation,
    required this.onSelectLocation,
    required this.onUseGps,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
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
              'Seleccionar ubicación',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onUseGps();
                },
                icon: const Icon(Icons.my_location),
                label: const Text('Usar mi ubicación actual (GPS)'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Localidades de Ecuador',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: EcuadorLocations.presetLocations.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final loc = EcuadorLocations.presetLocations[index];
                  final isSelected = loc == currentLocation;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      isSelected ? Icons.location_on : Icons.location_city,
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    title: Text(loc.name),
                    subtitle: Text(
                      '${loc.province} (${loc.formattedCoordinates})',
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check,
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectLocation(loc);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
