import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/community_report_model.dart';
import '../models/location_model.dart';
import '../models/risk_assessment_model.dart';
import '../models/weather_model.dart';
import '../utils/ecuador_locations.dart';
import '../utils/vulnerable_zones_reference.dart';
import '../widgets/vulnerable_zones_sheet.dart';

/// Pantalla de mapa interactivo con OpenStreetMap (HU07, HU08 y pines HU10).
///
/// Características:
/// - Marcadores fijos (no rotan al girar el mapa gracias a `rotate: true`).
/// - Botón de brújula para reorientar automáticamente el mapa al norte.
/// - Panel inferior colapsable estilo Google Maps (por toque o gesto vertical).
/// - Toque en cualquier ciudad o punto del mapa para consultar Open-Meteo.
/// - Capa activable de zonas referenciales históricas de El Niño y reportes HU10.
class RiskMapScreen extends StatefulWidget {
  final AppLocation location;
  final WeatherData? weatherData;
  final RiskAssessment riskAssessment;
  final List<CommunityReport> communityReports;
  final bool isLoading;
  final ValueChanged<AppLocation> onSelectLocation;
  final VoidCallback onRequestGps;
  final VoidCallback onViewHomeDetails;
  final VoidCallback? onOpenReportForm;
  final bool showTileLayer;
  final Future<bool> Function(Uri uri)? onOpenOfficialMap;

  const RiskMapScreen({
    super.key,
    required this.location,
    required this.weatherData,
    required this.riskAssessment,
    this.communityReports = const [],
    required this.isLoading,
    required this.onSelectLocation,
    required this.onRequestGps,
    required this.onViewHomeDetails,
    this.onOpenReportForm,
    this.showTileLayer = true,
    this.onOpenOfficialMap,
  });

  @override
  State<RiskMapScreen> createState() => _RiskMapScreenState();
}

class _RiskMapScreenState extends State<RiskMapScreen> {
  static const LatLng _ecuadorCenter = LatLng(-1.35, -78.80);
  static const double _cityZoom = 11.0;
  static const double _countryZoom = 6.3;

  final MapController _mapController = MapController();
  bool _showReferenceZones = true;
  bool _isSummaryExpanded = true;
  bool _mapReady = false;
  double _mapRotationDeg = 0.0;

  LatLng get _selectedLatLng =>
      LatLng(widget.location.latitude, widget.location.longitude);

  @override
  void didUpdateWidget(covariant RiskMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_mapReady &&
        (oldWidget.location.latitude != widget.location.latitude ||
            oldWidget.location.longitude != widget.location.longitude)) {
      _mapController.move(_selectedLatLng, _cityZoom);
    }
  }

  void _centerOnSelected() {
    if (!_mapReady) return;
    _mapController.move(_selectedLatLng, _cityZoom);
  }

  void _fitEcuador() {
    if (!_mapReady) return;
    _mapController.move(_ecuadorCenter, _countryZoom);
  }

  void _orientNorth() {
    if (!_mapReady) return;
    _mapController.rotate(0.0);
    setState(() {
      _mapRotationDeg = 0.0;
    });
  }

  Future<void> _openSngrMap() async {
    final uri = Uri.parse(EcuadorVulnerableZones.officialSngrMapUrl);
    final launched = widget.onOpenOfficialMap != null
        ? await widget.onOpenOfficialMap!(uri)
        : await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir el visor oficial de la SNGR.'),
        ),
      );
    }
  }

  void _openVulnerableZonesSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => VulnerableZonesSheet(
        onSelectZoneLocation: widget.onSelectLocation,
        onOpenOfficialSngrMap: _openSngrMap,
      ),
    );
  }

  void _showCommunityReportDetails(CommunityReport report) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reporte ciudadano (no oficial) en ${report.displayLocation}: '
          '${report.severity.label} — ${report.description}',
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _handleMapTap(TapPosition tapPosition, LatLng point) {
    final customLocation = AppLocation(
      name: 'Punto en mapa',
      province: 'Ecuador',
      latitude: double.parse(point.latitude.toStringAsFixed(4)),
      longitude: double.parse(point.longitude.toStringAsFixed(4)),
    );
    widget.onSelectLocation(customLocation);
  }

  void _toggleSummaryCard() {
    setState(() {
      _isSummaryExpanded = !_isSummaryExpanded;
    });
  }

  void _handleSummaryVerticalDrag(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > 180 && _isSummaryExpanded) {
      setState(() {
        _isSummaryExpanded = false;
      });
    } else if (velocity < -180 && !_isSummaryExpanded) {
      setState(() {
        _isSummaryExpanded = true;
      });
    }
  }

  Color _colorForRisk(RiskLevel level) {
    switch (level) {
      case RiskLevel.normal:
        return const Color(0xFF2E7D32);
      case RiskLevel.caution:
        return const Color(0xFFF9A825);
      case RiskLevel.elevated:
        return const Color(0xFFE65100);
      case RiskLevel.officialAlert:
        return const Color(0xFFC62828);
      case RiskLevel.insufficientData:
        return const Color(0xFF64748B);
    }
  }

  bool get _isCustomOrGpsLocation {
    return widget.location.isCurrentGps ||
        !EcuadorLocations.presetLocations.any(
          (loc) =>
              (loc.latitude - widget.location.latitude).abs() < 0.0005 &&
              (loc.longitude - widget.location.longitude).abs() < 0.0005,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final riskColor = _colorForRisk(widget.riskAssessment.level);
    final current = widget.weatherData?.current;

    final circles = <CircleMarker>[
      if (_showReferenceZones)
        ...EcuadorVulnerableZones.referenceZones.map(
          (zone) => CircleMarker(
            point: LatLng(zone.latitude, zone.longitude),
            radius: zone.radiusMeters,
            useRadiusInMeter: true,
            color: Colors.deepOrange.withAlpha(38),
            borderColor: Colors.deepOrange.shade700.withAlpha(140),
            borderStrokeWidth: 1.5,
          ),
        ),
      CircleMarker(
        point: _selectedLatLng,
        radius: 6500,
        useRadiusInMeter: true,
        color: riskColor.withAlpha(55),
        borderColor: riskColor,
        borderStrokeWidth: 2,
      ),
    ];

    final markers = <Marker>[
      ...EcuadorLocations.presetLocations.map((loc) {
        final isSelected =
            (loc.latitude - widget.location.latitude).abs() < 0.0005 &&
                (loc.longitude - widget.location.longitude).abs() < 0.0005;
        return Marker(
          point: LatLng(loc.latitude, loc.longitude),
          width: isSelected ? 46 : 36,
          height: isSelected ? 46 : 36,
          rotate: true,
          child: Tooltip(
            message: loc.displayName,
            child: GestureDetector(
              onTap: () => widget.onSelectLocation(loc),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? riskColor : theme.colorScheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? Colors.white
                        : theme.colorScheme.primary,
                    width: isSelected ? 3 : 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isSelected ? Icons.location_on : Icons.location_city,
                  size: isSelected ? 24 : 18,
                  color: isSelected
                      ? Colors.white
                      : theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        );
      }),
      if (_isCustomOrGpsLocation)
        Marker(
          point: _selectedLatLng,
          width: 46,
          height: 46,
          rotate: true,
          child: Tooltip(
            message: widget.location.displayName,
            child: Container(
              decoration: BoxDecoration(
                color: riskColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                widget.location.isCurrentGps
                    ? Icons.my_location
                    : Icons.push_pin,
                size: 22,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ...widget.communityReports.map(
        (report) => Marker(
          point: LatLng(report.latitude, report.longitude),
          width: 40,
          height: 40,
          rotate: true,
          child: Tooltip(
            message: 'Reporte ciudadano: ${report.severity.label}',
            child: GestureDetector(
              onTap: () => _showCommunityReportDetails(report),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.purple.shade700,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.report_problem_outlined,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    ];

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _selectedLatLng,
            initialZoom: _cityZoom,
            minZoom: 5.0,
            maxZoom: 17.0,
            onMapReady: () {
              _mapReady = true;
            },
            onPositionChanged: (camera, hasGesture) {
              if ((camera.rotation - _mapRotationDeg).abs() > 0.5) {
                setState(() {
                  _mapRotationDeg = camera.rotation;
                });
              }
            },
            onTap: _handleMapTap,
          ),
          children: [
            if (widget.showTileLayer)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'ec.edu.espe.alertanino.alerta_nino',
              ),
            CircleLayer(circles: circles),
            MarkerLayer(
              markers: markers,
              rotate: true,
            ),
            const SimpleAttributionWidget(
              source: Text('© OpenStreetMap contributors'),
              alignment: Alignment.topLeft,
            ),
          ],
        ),
        // Barra superior flotante: capas y acceso rápido a Ecuador/Zonas
        Positioned(
          top: 12,
          left: 12,
          right: 12,
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            children: [
              FilterChip(
                selected: _showReferenceZones,
                label: const Text('Zonas ref. El Niño'),
                avatar: Icon(
                  Icons.layers_outlined,
                  size: 18,
                  color: _showReferenceZones
                      ? Colors.deepOrange.shade800
                      : theme.colorScheme.onSurfaceVariant,
                ),
                onSelected: (value) {
                  setState(() {
                    _showReferenceZones = value;
                  });
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.list_alt, size: 18),
                label: Text(
                  'Zonas (${EcuadorVulnerableZones.referenceZones.length})',
                ),
                onPressed: _openVulnerableZonesSheet,
              ),
              ActionChip(
                avatar: const Icon(Icons.public, size: 18),
                label: const Text('Ver Ecuador'),
                onPressed: _fitEcuador,
              ),
            ],
          ),
        ),
        // Botones flotantes a la derecha (Brújula al Norte, Reportar, Centrar y GPS)
        AnimatedPositioned(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          right: 12,
          bottom: _isSummaryExpanded ? 210 : 88,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'map_north_btn',
                tooltip: 'Orientar mapa al norte',
                onPressed: _orientNorth,
                child: Transform.rotate(
                  angle: _mapRotationDeg * math.pi / 180,
                  child: const Icon(Icons.explore_outlined),
                ),
              ),
              const SizedBox(height: 8),
              if (widget.onOpenReportForm != null) ...[
                FloatingActionButton.small(
                  heroTag: 'map_report_btn',
                  tooltip: 'Reportar inundación (HU10)',
                  backgroundColor: Colors.purple.shade700,
                  foregroundColor: Colors.white,
                  onPressed: widget.onOpenReportForm,
                  child: const Icon(Icons.add_alert_outlined),
                ),
                const SizedBox(height: 8),
              ],
              FloatingActionButton.small(
                heroTag: 'map_center_btn',
                tooltip: 'Centrar en localidad actual',
                onPressed: _centerOnSelected,
                child: const Icon(Icons.center_focus_strong),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: 'map_gps_btn',
                tooltip: 'Usar mi ubicación GPS',
                onPressed: widget.onRequestGps,
                child: const Icon(Icons.my_location),
              ),
            ],
          ),
        ),
        // Tarjeta inferior colapsable estilo Google Maps
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: GestureDetector(
            onVerticalDragEnd: _handleSummaryVerticalDrag,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: riskColor, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Manija superior (handle) tocable para colapsar/expandir
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _toggleSummaryCard,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          children: [
                            Center(
                              child: Container(
                                width: 38,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.outlineVariant,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: riskColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    widget.location.displayName,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (widget.isLoading)
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                else
                                  Text(
                                    current?.temperature2m != null
                                        ? '${current!.temperature2m!.toStringAsFixed(1)} °C'
                                        : '-- °C',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                const SizedBox(width: 4),
                                Icon(
                                  _isSummaryExpanded
                                      ? Icons.keyboard_arrow_down
                                      : Icons.keyboard_arrow_up,
                                  semanticLabel: _isSummaryExpanded
                                      ? 'Colapsar resumen'
                                      : 'Expandir resumen',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 200),
                      crossFadeState: _isSummaryExpanded
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                      secondChild: const SizedBox.shrink(),
                      firstChild: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),
                          Text(
                            '${widget.riskAssessment.label} · '
                            'Lluvia: ${current?.precipitation != null ? '${current!.precipitation!.toStringAsFixed(1)} mm' : 'N/D'} · '
                            'Coord.: ${widget.location.formattedCoordinates}',
                            style: theme.textTheme.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Toca cualquier ciudad o punto del mapa para consultar Open-Meteo. '
                            '${EcuadorVulnerableZones.disclaimer}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 11,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _openSngrMap,
                                  icon: const Icon(Icons.open_in_new, size: 16),
                                  label: const Text('Mapa oficial SNGR'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                onPressed: widget.onViewHomeDetails,
                                icon: const Icon(
                                  Icons.analytics_outlined,
                                  size: 16,
                                ),
                                label: const Text('Detalle'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
