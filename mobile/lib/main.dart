import 'package:flutter/material.dart';

import 'models/alert_preferences_model.dart';
import 'models/community_report_model.dart';
import 'models/location_model.dart';
import 'models/official_alert_model.dart';
import 'models/query_history_model.dart';
import 'models/risk_assessment_model.dart';
import 'models/weather_model.dart';
import 'screens/alerts_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/home_screen.dart';
import 'screens/risk_map_screen.dart';
import 'services/background_weather_monitor.dart';
import 'services/local_storage_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/official_sources_service.dart';
import 'services/weather_service.dart';
import 'utils/ecuador_locations.dart';
import 'utils/risk_calculator.dart';
import 'widgets/community_report_sheet.dart';
import 'widgets/location_selector_sheet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const storage = LocalStorageService();
  final prefs = await storage.loadAlertPreferences();
  await BackgroundWeatherMonitor.initializeAndSchedule(enabled: prefs.enabled);
  runApp(const AlertaNinoApp());
}

class AlertaNinoApp extends StatelessWidget {
  final WeatherService? weatherService;
  final LocationService? locationService;
  final OfficialSourcesService? officialSourcesService;
  final LocalStorageService? localStorageService;
  final bool showMapTiles;

  const AlertaNinoApp({
    super.key,
    this.weatherService,
    this.locationService,
    this.officialSourcesService,
    this.localStorageService,
    this.showMapTiles = true,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alerta Niño Ecuador',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B6E99),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: MainShell(
        weatherService: weatherService,
        locationService: locationService,
        officialSourcesService: officialSourcesService,
        localStorageService: localStorageService,
        showMapTiles: showMapTiles,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final WeatherService? weatherService;
  final LocationService? locationService;
  final OfficialSourcesService? officialSourcesService;
  final LocalStorageService? localStorageService;
  final bool showMapTiles;

  const MainShell({
    super.key,
    this.weatherService,
    this.locationService,
    this.officialSourcesService,
    this.localStorageService,
    this.showMapTiles = true,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  late final WeatherService _weatherService;
  late final LocationService _locationService;
  late final OfficialSourcesService _officialSourcesService;
  late final LocalStorageService _localStorageService;
  final NotificationService _notificationService = NotificationService();
  late final bool _ownsWeatherService;
  final RiskCalculator _riskCalculator = const RiskCalculator();

  int _selectedIndex = 0;
  AppLocation _currentLocation = EcuadorLocations.defaultLocation;
  WeatherData? _weatherData;
  List<OfficialAlert> _officialAlerts = const [];
  List<CommunityReport> _communityReports = const [];
  List<QueryHistoryEntry> _queryHistory = const [];
  AlertPreferences _alertPreferences = const AlertPreferences();
  RiskAssessment _riskAssessment = const RiskCalculator().evaluate(
    weatherData: null,
  );
  bool _isLoading = false;
  String? _errorMessage;
  String? _localAlertBannerMessage;
  int _latestRequestId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsWeatherService = widget.weatherService == null;
    _weatherService = widget.weatherService ?? WeatherService();
    _locationService = widget.locationService ?? const LocationService();
    _officialSourcesService =
        widget.officialSourcesService ?? const OfficialSourcesService();
    _localStorageService =
        widget.localStorageService ?? const LocalStorageService();
    _localStorageService.setAppInForeground(true);
    _notificationService.requestPermissionIfNeeded();
    _notificationService.clearWeatherAlert();
    _hydrateLocalData();
    _loadDataForLocation(_currentLocation);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final inForeground = state == AppLifecycleState.resumed;
    _localStorageService.setAppInForeground(inForeground);
    if (inForeground) {
      // Al volver dentro de la app, limpiamos la notificación del teléfono
      // para mostrar únicamente el banner interno.
      _notificationService.clearWeatherAlert();
    }
  }

  Future<void> _hydrateLocalData() async {
    final results = await Future.wait<dynamic>([
      _localStorageService.loadCommunityReports(),
      _localStorageService.loadQueryHistory(),
      _localStorageService.loadAlertPreferences(),
    ]);
    if (!mounted) return;
    setState(() {
      _communityReports = results[0] as List<CommunityReport>;
      _queryHistory = results[1] as List<QueryHistoryEntry>;
      _alertPreferences = results[2] as AlertPreferences;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _localStorageService.setAppInForeground(false);
    if (_ownsWeatherService) {
      _weatherService.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDataForLocation(AppLocation location) async {
    final requestId = ++_latestRequestId;
    _localStorageService.saveMonitoredLocation(location);

    setState(() {
      _currentLocation = location;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        _weatherService.fetchWeather(
          latitude: location.latitude,
          longitude: location.longitude,
          forecastDays: 3,
        ),
        _officialSourcesService.fetchActiveOfficialAlerts(),
      ]);

      final weather = results[0] as WeatherData;
      final alerts = results[1] as List<OfficialAlert>;
      final assessment = _riskCalculator.evaluate(
        weatherData: weather,
        officialAlerts: alerts,
      );

      final updatedHistory = await _localStorageService.recordQueryHistory(
        QueryHistoryEntry(
          location: location,
          temperature2m: weather.current.temperature2m,
          riskLevel: assessment.level,
          consultedAt: DateTime.now(),
        ),
      );

      if (!mounted || requestId != _latestRequestId) return;

      final shouldAlert = _alertPreferences.shouldNotifyFor(assessment.level);
      setState(() {
        _currentLocation = location;
        _weatherData = weather;
        _officialAlerts = alerts;
        _queryHistory = updatedHistory;
        _riskAssessment = assessment;
        _localAlertBannerMessage = shouldAlert
            ? 'Aviso preventivo local (${location.name}): ${assessment.label}.'
            : null;
        _isLoading = false;
      });
    } on WeatherServiceException catch (e) {
      if (!mounted || requestId != _latestRequestId) return;
      setState(() {
        _weatherData = null;
        _riskAssessment = _riskCalculator.evaluate(
          weatherData: null,
          officialAlerts: _officialAlerts,
        );
        _localAlertBannerMessage = null;
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _latestRequestId) return;
      setState(() {
        _weatherData = null;
        _riskAssessment = _riskCalculator.evaluate(
          weatherData: null,
          officialAlerts: _officialAlerts,
        );
        _localAlertBannerMessage = null;
        _errorMessage =
            'Ocurrió un error inesperado al consultar el clima. Intenta nuevamente.';
        _isLoading = false;
      });
    }
  }

  Future<void> _useCurrentGpsLocation() async {
    try {
      final gpsLocation = await _locationService.getCurrentLocation();
      await _loadDataForLocation(gpsLocation);
    } on LocationServiceException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  void _openLocationSelector() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => LocationSelectorSheet(
        currentLocation: _currentLocation,
        recentQueries: _queryHistory,
        onSelectLocation: (selected) {
          _loadDataForLocation(selected);
        },
        onUseGps: _useCurrentGpsLocation,
      ),
    );
  }

  void _openCommunityReportSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => CommunityReportSheet(
        currentLocation: _currentLocation,
        onSubmit: (report) async {
          final updated = [report, ..._communityReports];
          setState(() {
            _communityReports = updated;
          });
          await _localStorageService.saveCommunityReports(updated);
          if (!mounted) return;
          ScaffoldMessenger.of(this.context).showSnackBar(
            const SnackBar(
              content: Text(
                'Reporte comunitario guardado localmente y visible en el mapa.',
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteCommunityReport(String reportId) async {
    final updated =
        _communityReports.where((report) => report.id != reportId).toList();
    setState(() {
      _communityReports = updated;
    });
    await _localStorageService.saveCommunityReports(updated);
  }

  Future<void> _updateAlertPreferences(AlertPreferences updated) async {
    setState(() {
      _alertPreferences = updated;
      if (!updated.shouldNotifyFor(_riskAssessment.level)) {
        _localAlertBannerMessage = null;
      }
    });
    await _localStorageService.saveAlertPreferences(updated);
    if (updated.enabled) {
      await _notificationService.requestPermissionIfNeeded();
      await BackgroundWeatherMonitor.registerPeriodicSync();
    } else {
      await BackgroundWeatherMonitor.cancelPeriodicSync();
      await _notificationService.clearWeatherAlert();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        location: _currentLocation,
        weatherData: _weatherData,
        riskAssessment: _riskAssessment,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRefresh: () => _loadDataForLocation(_currentLocation),
        onOpenLocationSelector: _openLocationSelector,
        onRequestGps: _useCurrentGpsLocation,
      ),
      ForecastScreen(
        location: _currentLocation,
        weatherData: _weatherData,
        isLoading: _isLoading,
        onRefresh: () => _loadDataForLocation(_currentLocation),
      ),
      RiskMapScreen(
        location: _currentLocation,
        weatherData: _weatherData,
        riskAssessment: _riskAssessment,
        communityReports: _communityReports,
        isLoading: _isLoading,
        showTileLayer: widget.showMapTiles,
        onSelectLocation: _loadDataForLocation,
        onRequestGps: _useCurrentGpsLocation,
        onOpenReportForm: _openCommunityReportSheet,
        onViewHomeDetails: () {
          setState(() {
            _selectedIndex = 0;
          });
        },
      ),
      AlertsScreen(
        riskAssessment: _riskAssessment,
        officialAlerts: _officialAlerts,
        officialSourcesService: _officialSourcesService,
        communityReports: _communityReports,
        alertPreferences: _alertPreferences,
        onOpenReportForm: _openCommunityReportSheet,
        onDeleteReport: _deleteCommunityReport,
        onUpdateAlertPreferences: _updateAlertPreferences,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerta Niño'),
        actions: [
          IconButton(
            tooltip: 'Cambiar localidad',
            onPressed: _openLocationSelector,
            icon: const Icon(Icons.location_on_outlined),
          ),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _isLoading
                ? null
                : () => _loadDataForLocation(_currentLocation),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_localAlertBannerMessage != null)
            MaterialBanner(
              backgroundColor: Colors.orange.shade50,
              leading: Icon(
                Icons.notifications_active_outlined,
                color: Colors.orange.shade900,
              ),
              content: Text(
                _localAlertBannerMessage!,
                style: TextStyle(
                  color: Colors.orange.shade900,
                  fontWeight: FontWeight.w600,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedIndex = 3;
                      _localAlertBannerMessage = null;
                    });
                  },
                  child: const Text('Ver alertas'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _localAlertBannerMessage = null;
                    });
                  },
                  child: const Text('Ocultar'),
                ),
              ],
            ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: screens,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            selectedIcon: Icon(Icons.cloud),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(Icons.water_drop),
            label: 'Pronóstico',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'Alertas',
          ),
        ],
      ),
    );
  }
}
