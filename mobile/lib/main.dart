import 'package:flutter/material.dart';

import 'models/location_model.dart';
import 'models/official_alert_model.dart';
import 'models/risk_assessment_model.dart';
import 'models/weather_model.dart';
import 'screens/alerts_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/home_screen.dart';
import 'screens/risk_map_screen.dart';
import 'services/location_service.dart';
import 'services/official_sources_service.dart';
import 'services/weather_service.dart';
import 'utils/ecuador_locations.dart';
import 'utils/risk_calculator.dart';
import 'widgets/location_selector_sheet.dart';

void main() {
  runApp(const AlertaNinoApp());
}

class AlertaNinoApp extends StatelessWidget {
  final WeatherService? weatherService;
  final LocationService? locationService;
  final OfficialSourcesService? officialSourcesService;
  final bool showMapTiles;

  const AlertaNinoApp({
    super.key,
    this.weatherService,
    this.locationService,
    this.officialSourcesService,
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
        showMapTiles: showMapTiles,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final WeatherService? weatherService;
  final LocationService? locationService;
  final OfficialSourcesService? officialSourcesService;
  final bool showMapTiles;

  const MainShell({
    super.key,
    this.weatherService,
    this.locationService,
    this.officialSourcesService,
    this.showMapTiles = true,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final WeatherService _weatherService;
  late final LocationService _locationService;
  late final OfficialSourcesService _officialSourcesService;
  late final bool _ownsWeatherService;
  final RiskCalculator _riskCalculator = const RiskCalculator();

  int _selectedIndex = 0;
  AppLocation _currentLocation = EcuadorLocations.defaultLocation;
  WeatherData? _weatherData;
  List<OfficialAlert> _officialAlerts = const [];
  RiskAssessment _riskAssessment = const RiskCalculator().evaluate(
    weatherData: null,
  );
  bool _isLoading = false;
  String? _errorMessage;
  int _latestRequestId = 0;

  @override
  void initState() {
    super.initState();
    _ownsWeatherService = widget.weatherService == null;
    _weatherService = widget.weatherService ?? WeatherService();
    _locationService = widget.locationService ?? const LocationService();
    _officialSourcesService =
        widget.officialSourcesService ?? const OfficialSourcesService();
    _loadDataForLocation(_currentLocation);
  }

  @override
  void dispose() {
    if (_ownsWeatherService) {
      _weatherService.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDataForLocation(AppLocation location) async {
    final requestId = ++_latestRequestId;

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

      if (!mounted || requestId != _latestRequestId) return;
      setState(() {
        _currentLocation = location;
        _weatherData = weather;
        _officialAlerts = alerts;
        _riskAssessment = assessment;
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
        onSelectLocation: (selected) {
          _loadDataForLocation(selected);
        },
        onUseGps: _useCurrentGpsLocation,
      ),
    );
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
        isLoading: _isLoading,
        showTileLayer: widget.showMapTiles,
        onSelectLocation: _loadDataForLocation,
        onRequestGps: _useCurrentGpsLocation,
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
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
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
