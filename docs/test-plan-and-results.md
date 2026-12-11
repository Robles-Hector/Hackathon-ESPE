# Plan y Resultados de Pruebas — Alerta Niño (Integrantes 2 y 4)

## 1. Matriz de casos de prueba del MVP

| ID | Caso de prueba | Resultado esperado | Cobertura automatizada |
| --- | --- | --- | --- |
| CP01 | GPS habilitado | Obtiene latitud/longitud del dispositivo y consulta clima | `LocationService.getCurrentLocation()` |
| CP02 | GPS deshabilitado o permiso denegado | Informa al usuario sin bloquear y permite elegir entre 13 ciudades ecuatorianas | `LocationServiceException` + `LocationSelectorSheet` |
| CP03 | Internet disponible (Open-Meteo HTTP 200) | Parsea clima actual, 72 h horarias y 3 días | `mobile/test/weather_service_test.dart`, `mobile/test/weather_model_test.dart` |
| CP04 | Internet desconectado / error de red | Lanza `WeatherServiceErrorType.noConnection`, muestra banner de error + botón Reintentar | `mobile/test/weather_service_test.dart` |
| CP05 | Respuesta HTTP 500 o JSON malformado | Lanza `httpError` / `invalidData` sin cerrar la app | `mobile/test/weather_service_test.dart` |
| CP06 | Coordenadas fuera de rango | Lanza `invalidCoordinates` antes de llamar a red | `mobile/test/weather_service_test.dart` |
| CP07 | Pronóstico de lluvia por hora y 3 días | Muestra mm/h, probabilidad % y acumulados de 6 h / 24 h / 72 h | `mobile/test/weather_model_test.dart` + `ForecastScreen` |
| CP08 | Datos meteorológicos incompletos o nulos | Retorna `RiskLevel.insufficientData` (nunca inventa estado normal ni alerta) | `mobile/test/risk_calculator_test.dart` |
| CP09 | Lluvia intensa sin alerta oficial | Clasifica máximo como `RiskLevel.elevated` (Naranja), nunca `officialAlert` (Rojo) | `mobile/test/risk_calculator_test.dart` |
| CP10 | Alerta oficial vigente (INAMHI / SNGR) | Clasifica como `RiskLevel.officialAlert` (Rojo) con `isOfficialAlert == true` e identifica la fuente | `mobile/test/risk_calculator_test.dart` |
| CP11 | Alerta oficial expirada | Se ignora la alerta vencida y se evalúa el pronóstico normalmente | `mobile/test/risk_calculator_test.dart` |
| CP12 | Recomendaciones preventivas | Todos los niveles retornan acciones claras y la guía cubre Antes / Durante / Después | `mobile/test/prevention_recommendations_test.dart` |
| CP13 | Viento fuerte (`>= 45 km/h`) sin lluvia relevante | Clasifica como `RiskLevel.caution` (Amarillo) y **no** activa `RiskLevel.elevated` (Naranja) | `mobile/test/risk_calculator_test.dart` |
| CP14 | Escenarios de geolocalización GPS (H03 / D-M02) | Cubre GPS desactivado, permiso denegado, denegado permanente, timeout, error genérico y lectura exitosa | `mobile/test/location_service_test.dart` |
| CP15 | Cambio rápido de localidad sin race condition (H01 / D-M01) | Respuesta lenta anterior se descarta y prevalece la última localidad elegida | `mobile/test/widget_test.dart` |
| CP16 | Enlaces oficiales INAMHI y SNGR clickeables (H06 / D-B02) | Tocar la tarjeta institucional invoca la apertura del portal oficial | `mobile/test/widget_test.dart` |
| CP17 | Mapa interactivo OpenStreetMap y zonas de referencia (HU07 / HU08) | Renderiza mapa, controles, toggle de zonas El Niño, listado `VulnerableZonesSheet`, enlace a mapa SNGR y navegación a detalle | `mobile/test/widget_test.dart` |
| CP18 | Reportes comunitarios locales (HU10) | Formulario guarda reporte persistido en `shared_preferences`, aparece en mapa y en `Alertas` como *Reporte ciudadano (no oficial)* | `mobile/test/local_storage_service_test.dart`, `mobile/test/widget_test.dart` |
| CP19 | Avisos preventivos locales (HU11) e historial de consultas | Persiste preferencias de avisos, evalúa umbrales y deduplica historial reciente | `mobile/test/local_storage_service_test.dart` |
| CP20 | Monitoreo silencioso en segundo plano (~25 min) y notificaciones nativas reemplazables | No notifica al teléfono si está en primer plano; cuando está fuera reemplaza notificación única (ID 1001) y la limpia al normalizarse | `mobile/test/background_weather_monitor_test.dart` |

---

## 2. Evidencia de verificación en vivo contra Open-Meteo

Ejecutada con `python scripts/verify_open_meteo.py` el **2026-12-09 07:39 (America/Guayaquil)**:

```text
=== Verificación en vivo Open-Meteo (2026-12-09T07:39:29) ===
[OK] Sangolquí (ESPE)   | Temp:  14.0°C | Hum:  86% | Lluvia: 0.00 mm | Viento:  3.9 km/h | Horas: 72 | Riesgo: Condiciones normales (Verde - experimental)
[OK] Quito              | Temp:  12.4°C | Hum:  90% | Lluvia: 0.03 mm | Viento:  2.7 km/h | Horas: 72 | Riesgo: Condiciones normales (Verde - experimental)
[OK] Guayaquil          | Temp:  24.7°C | Hum:  99% | Lluvia: 0.48 mm | Viento:  2.2 km/h | Horas: 72 | Riesgo: Atención elevada (Naranja - experimental)
[OK] Esmeraldas         | Temp:  25.4°C | Hum:  97% | Lluvia: 0.18 mm | Viento:  5.3 km/h | Horas: 72 | Riesgo: Precaución (Amarillo - experimental)
[OK] Babahoyo           | Temp:  24.4°C | Hum:  99% | Lluvia: 0.60 mm | Viento:  4.0 km/h | Horas: 72 | Riesgo: Atención elevada (Naranja - experimental)

Resultado final: 5/5 localidades validadas correctamente.
```

### Observaciones clave
- Las 5 localidades retornaron HTTP 200, zona horaria `America/Guayaquil`, 72 registros horarios y 3 días de pronóstico.
- El evaluador experimental diferenció correctamente entre Sierra (Verde) y Costa/Litoral con mayor humedad y lluvia acumulada prevista (Amarillo y Naranja), respetando en todos los casos la regla de no activar alerta oficial Roja sin boletín institucional.

---

## 3. Evidencia de pruebas unitarias y de widgets Flutter (`flutter test`)

Ejecutadas con **Flutter 3.50.2 / Dart 3.14.2** el **2026-12-11** (HU01–HU11 completos + mapa mejorado + notificaciones nativas Android + WorkManager 25 min):

```text
00:00 +36: All tests passed!
```

- `mobile/test/background_weather_monitor_test.dart` — 4/4 pruebas aprobadas (desactivado, en primer plano, fuera de app con alerta reemplazable y limpieza al normalizarse)
- `mobile/test/local_storage_service_test.dart` — 3/3 pruebas aprobadas (HU10 reportes, historial de consultas y HU11 preferencias de avisos)
- `mobile/test/location_service_test.dart` — 6/6 pruebas aprobadas (GPS off, denegado, denegado permanente, timeout, error sensor y éxito)
- `mobile/test/prevention_recommendations_test.dart` — 2/2 pruebas aprobadas
- `mobile/test/risk_calculator_test.dart` — 8/8 pruebas aprobadas (incluye CP13: viento fuerte sin lluvia → precaución)
- `mobile/test/weather_model_test.dart` — 2/2 pruebas aprobadas
- `mobile/test/weather_service_test.dart` — 6/6 pruebas aprobadas
- `mobile/test/widget_test.dart` — 5/5 pruebas de integración de pantallas (4 pestañas, Pronóstico limpio, Mapa con brújula/colapsable/HU07/HU08, ECU 911 `tel:911`, H01 race condition y HU10 reporte comunitario) aprobadas sin errores de layout

Para volver a ejecutarlas en cualquier equipo con Flutter SDK:

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
```
