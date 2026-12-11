import 'dart:async';
import 'dart:convert';

import 'package:alerta_nino/main.dart';
import 'package:alerta_nino/models/location_model.dart';
import 'package:alerta_nino/models/risk_assessment_model.dart';
import 'package:alerta_nino/screens/alerts_screen.dart';
import 'package:alerta_nino/screens/risk_map_screen.dart';
import 'package:alerta_nino/services/official_sources_service.dart';
import 'package:alerta_nino/services/weather_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _weatherPayload({
  required double latitude,
  required double longitude,
  required double temp,
  int humidity = 82,
}) {
  return {
    'latitude': latitude,
    'longitude': longitude,
    'timezone': 'America/Guayaquil',
    'current': {
      'time': '2026-12-10T08:00',
      'temperature_2m': temp,
      'relative_humidity_2m': humidity,
      'precipitation': 0.2,
      'rain': 0.2,
      'wind_speed_10m': 6.4,
      'weather_code': 3,
    },
    'hourly': {
      'time': ['2026-12-10T08:00', '2026-12-10T09:00'],
      'temperature_2m': [temp, temp + 0.7],
      'precipitation': [0.2, 0.0],
      'precipitation_probability': [40, 30],
      'rain': [0.2, 0.0],
      'weather_code': [3, 2],
    },
    'daily': {
      'time': ['2026-12-10'],
      'temperature_2m_max': [temp + 3.5],
      'temperature_2m_min': [temp - 4.0],
      'precipitation_sum': [2.5],
      'precipitation_probability_max': [45],
      'weather_code': [3],
    },
  };
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('AlertaNinoApp renderiza clima actual, pronóstico y alertas', (
    WidgetTester tester,
  ) async {
    final mockService = WeatherService(
      client: MockClient((_) async {
        final payload = _weatherPayload(
          latitude: -0.3145,
          longitude: -78.4426,
          temp: 16.5,
        );
        return http.Response(jsonEncode(payload), 200);
      }),
    );

    await tester.pumpWidget(
      AlertaNinoApp(weatherService: mockService, showMapTiles: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alerta Niño'), findsOneWidget);
    expect(find.text('16.5 °C'), findsWidgets);
    expect(find.text('Condiciones normales (experimental)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('82%'), 200);
    expect(find.text('82%'), findsOneWidget);

    await tester.tap(find.text('Pronóstico'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pronóstico para'), findsOneWidget);
    expect(find.text('24 h'), findsNothing);
    expect(find.text('3 días'), findsNothing);
    expect(find.textContaining('desde ahora'), findsNothing);

    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();
    expect(find.text('Zonas ref. El Niño'), findsOneWidget);
    expect(find.text('Mapa oficial SNGR'), findsOneWidget);

    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    expect(find.text('Alertas oficiales (Ecuador)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Guía comunitaria de prevención'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Guía comunitaria de prevención'), findsOneWidget);
  });

  testWidgets('cambio rápido de localidad ignora respuestas obsoletas (H01)', (
    WidgetTester tester,
  ) async {
    final quitoCompleter = Completer<http.Response>();

    final mockService = WeatherService(
      client: MockClient((request) async {
        final lat = request.url.queryParameters['latitude'];
        if (lat == '-0.1807') {
          // Respuesta lenta de Quito retenida intencionalmente
          return quitoCompleter.future;
        }
        if (lat == '-2.1894') {
          // Respuesta rápida de Guayaquil
          return http.Response(
            jsonEncode(
              _weatherPayload(
                latitude: -2.1894,
                longitude: -79.8891,
                temp: 28.4,
                humidity: 88,
              ),
            ),
            200,
          );
        }
        // Carga inicial de Sangolquí (ESPE)
        return http.Response(
          jsonEncode(
            _weatherPayload(
              latitude: -0.3145,
              longitude: -78.4426,
              temp: 15.0,
            ),
          ),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      AlertaNinoApp(weatherService: mockService, showMapTiles: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('15.0 °C'), findsWidgets);

    // 1. Seleccionar Quito (su petición queda pendiente)
    await tester.tap(find.byTooltip('Cambiar localidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quito'));
    await tester.pump();

    // 2. Cambiar inmediatamente a Guayaquil (responde rápido)
    await tester.tap(find.byTooltip('Cambiar localidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guayaquil'));
    await tester.pumpAndSettle();

    expect(find.text('Guayaquil, Guayas'), findsOneWidget);
    expect(find.text('28.4 °C'), findsWidgets);

    // 3. Llega tarde la respuesta vieja de Quito: NO debe sobrescribir Guayaquil
    quitoCompleter.complete(
      http.Response(
        jsonEncode(
          _weatherPayload(
            latitude: -0.1807,
            longitude: -78.4678,
            temp: 11.2,
          ),
        ),
        200,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Guayaquil, Guayas'), findsOneWidget);
    expect(find.text('28.4 °C'), findsWidgets);
    expect(find.text('11.2 °C'), findsNothing);
  });

  testWidgets('AlertsScreen permite abrir enlaces oficiales INAMHI y SNGR (H06)', (
    WidgetTester tester,
  ) async {
    final launchedUris = <Uri>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AlertsScreen(
            riskAssessment: const RiskAssessment(
              level: RiskLevel.normal,
              label: 'Condiciones normales (experimental)',
              summary: 'Sin lluvia significativa.',
              factors: ['Precipitación baja.'],
              isOfficialAlert: false,
              disclaimer: 'Solo referencia experimental.',
            ),
            officialAlerts: const [],
            officialSourcesService: const OfficialSourcesService(),
            onOpenPortal: (uri) async {
              launchedUris.add(uri);
              return true;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.textContaining('INAMHI —'));
    await tester.pumpAndSettle();

    expect(launchedUris, hasLength(1));
    expect(launchedUris.first.toString(), 'https://servicios.inamhi.gob.ec/');

    await tester.scrollUntilVisible(
      find.text('Marcar 911'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Marcar 911'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marcar 911'));
    await tester.pumpAndSettle();

    expect(launchedUris, hasLength(2));
    expect(launchedUris.last.toString(), 'tel:911');
  });

  testWidgets('RiskMapScreen muestra controles, toggle de zonas y abre mapa SNGR (HU07)', (
    WidgetTester tester,
  ) async {
    final openedUris = <Uri>[];
    var detailPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RiskMapScreen(
            location: const AppLocation(
              name: 'Guayaquil',
              province: 'Guayas',
              latitude: -2.1894,
              longitude: -79.8891,
            ),
            weatherData: null,
            riskAssessment: const RiskAssessment(
              level: RiskLevel.caution,
              label: 'Precaución (experimental)',
              summary: 'Lluvia moderada prevista.',
              factors: ['Probabilidad de lluvia alta.'],
              isOfficialAlert: false,
              disclaimer: 'Solo referencia experimental.',
            ),
            isLoading: false,
            showTileLayer: false,
            onSelectLocation: (_) {},
            onRequestGps: () {},
            onViewHomeDetails: () {
              detailPressed = true;
            },
            onOpenOfficialMap: (uri) async {
              openedUris.add(uri);
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Guayaquil, Guayas'), findsOneWidget);
    expect(find.text('Zonas ref. El Niño'), findsOneWidget);
    expect(find.text('Ver Ecuador'), findsOneWidget);
    expect(find.byTooltip('Orientar mapa al norte'), findsOneWidget);

    await tester.tap(find.byTooltip('Orientar mapa al norte'));
    await tester.pumpAndSettle();

    // Colapsar y expandir la tarjeta inferior estilo Google Maps
    await tester.tap(find.text('Guayaquil, Guayas'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.keyboard_arrow_up), findsOneWidget);

    await tester.tap(find.text('Guayaquil, Guayas'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);

    await tester.tap(find.text('Zonas ref. El Niño'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mapa oficial SNGR'));
    await tester.pumpAndSettle();
    expect(openedUris, hasLength(1));
    expect(
      openedUris.first.toString(),
      'https://www.gestionderiesgos.gob.ec/monitoreo-de-inundaciones/',
    );

    await tester.tap(find.text('Detalle'));
    await tester.pumpAndSettle();
    expect(detailPressed, isTrue);
  });

  testWidgets('permite crear reporte comunitario (HU10) y ver zonas vulnerables (HU08)', (
    WidgetTester tester,
  ) async {
    final mockService = WeatherService(
      client: MockClient((_) async {
        final payload = _weatherPayload(
          latitude: -0.3145,
          longitude: -78.4426,
          temp: 16.0,
        );
        return http.Response(jsonEncode(payload), 200);
      }),
    );

    await tester.pumpWidget(
      AlertaNinoApp(weatherService: mockService, showMapTiles: false),
    );
    await tester.pumpAndSettle();

    // Ir a Mapa y abrir lista de zonas vulnerables (HU08)
    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Zonas ('));
    await tester.pumpAndSettle();
    expect(find.text('Zonas vulnerables referenciales (HU08)'), findsOneWidget);
    await tester.tap(find.text('Babahoyo y cuenca del río Babahoyo'));
    await tester.pumpAndSettle();

    // Abrir formulario de reporte comunitario (HU10) desde el Mapa
    await tester.tap(find.byTooltip('Reportar inundación (HU10)'));
    await tester.pumpAndSettle();
    expect(find.text('Reportar inundación o incidente (HU10)'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField),
      'Calle principal con agua estancada frente al parque.',
    );
    await tester.tap(find.text('Guardar reporte comunitario'));
    await tester.pumpAndSettle();

    // Verificar que el reporte aparece en Alertas
    await tester.tap(find.text('Alertas'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Calle principal con agua estancada'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.textContaining('Calle principal con agua estancada'),
      findsOneWidget,
    );
  });
}
