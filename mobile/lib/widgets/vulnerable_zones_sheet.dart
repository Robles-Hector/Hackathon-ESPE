import 'package:flutter/material.dart';

import '../models/location_model.dart';
import '../utils/vulnerable_zones_reference.dart';

/// Hoja modal para consultar zonas vulnerables referenciales de Ecuador (HU08).
class VulnerableZonesSheet extends StatelessWidget {
  final ValueChanged<AppLocation> onSelectZoneLocation;
  final VoidCallback onOpenOfficialSngrMap;

  const VulnerableZonesSheet({
    super.key,
    required this.onSelectZoneLocation,
    required this.onOpenOfficialSngrMap,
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
              'Zonas vulnerables referenciales (HU08)',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              EcuadorVulnerableZones.disclaimer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: EcuadorVulnerableZones.referenceZones.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final zone = EcuadorVulnerableZones.referenceZones[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepOrange.withAlpha(32),
                      child: Icon(
                        Icons.water_damage_outlined,
                        color: Colors.deepOrange.shade800,
                      ),
                    ),
                    title: Text(
                      zone.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${zone.province} · ${zone.note}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectZoneLocation(
                        AppLocation(
                          name: zone.name,
                          province: zone.province,
                          latitude: zone.latitude,
                          longitude: zone.longitude,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onOpenOfficialSngrMap();
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Consultar capas oficiales en portal SNGR'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
