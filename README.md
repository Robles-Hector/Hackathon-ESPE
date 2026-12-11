# Alerta Niño — Hackathon ESPE

Aplicación móvil en **Flutter (Dart)** para el monitoreo meteorológico, pronóstico de lluvias y prevención comunitaria ante posibles escenarios de inundación asociados al **Fenómeno de El Niño en Ecuador**.

---

## Principios del proyecto

- **Utilidad comunitaria y claridad**: transformar datos meteorológicos en información accionable para familias y comunidades ecuatorianas.
- **Rigor y confiabilidad**: una predicción de lluvia **no equivale automáticamente** a una predicción de inundación.
- **Separación estricta de niveles**: la app distingue explícitamente entre:
  1. **Pronóstico meteorológico** ([Open-Meteo](https://open-meteo.com/en/docs)).
  2. **Indicador experimental de condiciones** (reglas configurables basadas en lluvia actual, acumulada, probabilidad y viento).
  3. **Alertas oficiales** emitidas únicamente por instituciones competentes (**INAMHI** y **Secretaría Nacional de Gestión de Riesgos — SNGR**). Nunca se declara una alerta roja oficial solo por lluvia pronosticada.
- **Transparencia ante datos faltantes**: si falla la conexión o faltan variables, se muestra `Sin información suficiente` en lugar de una falsa sensación de seguridad.

---

## Estructura del repositorio

```text
Hackathon-ESPE/
├── README.md
├── .gitignore
├── docs/
│   ├── CONTEXTO_GENERAL_ALERTA_NINO.md
│   ├── ESTADO_ACTUAL_DEL_PROYECTO.md
│   ├── architecture.md
│   ├── product-backlog.md
│   ├── api-documentation.md
│   ├── test-plan-and-results.md
│   └── presentacion-demo.md
├── scripts/
│   └── verify_open_meteo.py
└── mobile/
    ├── pubspec.yaml
    ├── analysis_options.yaml
    ├── lib/
    │   ├── main.dart
    │   ├── models/
    │   │   ├── location_model.dart
    │   │   ├── weather_model.dart
    │   │   ├── risk_assessment_model.dart
    │   │   └── official_alert_model.dart
    │   ├── services/
    │   │   ├── weather_service.dart
    │   │   ├── location_service.dart
    │   │   └── official_sources_service.dart
    │   ├── utils/
    │   │   ├── ecuador_locations.dart
    │   │   ├── weather_code_mapper.dart
    │   │   ├── risk_calculator.dart
    │   │   ├── prevention_recommendations.dart
    │   │   └── vulnerable_zones_reference.dart
    │   ├── widgets/
    │   │   ├── weather_card.dart
    │   │   ├── forecast_card.dart
    │   │   ├── risk_indicator.dart
    │   │   └── location_selector_sheet.dart
    │   └── screens/
    │       ├── home_screen.dart
    │       ├── forecast_screen.dart
    │       ├── risk_map_screen.dart
    │       └── alerts_screen.dart
    └── test/
        ├── location_service_test.dart
        ├── weather_model_test.dart
        ├── weather_service_test.dart
        ├── risk_calculator_test.dart
        ├── prevention_recommendations_test.dart
        └── widget_test.dart
```

---

## Cómo ejecutar el proyecto

### 1. Requisitos previos
- **Flutter SDK** (`>= 3.19` / Dart `>= 3.3.0`)
- Dispositivo físico Android/iOS o emulador configurado (`flutter doctor`)

### 2. Instalar dependencias y ejecutar la aplicación

Las plataformas `android/` y `web/` ya están generadas (incluyendo permisos de internet y ubicación en `AndroidManifest.xml`):

```bash
cd mobile
flutter pub get
flutter test
flutter run -d edge   # o flutter run en dispositivo/emulador Android
```

---

## Organización Scrum del equipo

| Integrante | Rol | Entregables principales |
| --- | --- | --- |
| Integrante 1 | Product Owner (PO) | Product Backlog (`T07`), recomendaciones (`T14`), fuentes oficiales (`T19`), pitch (`T24`) |
| Integrante 2 | Scrum Master / Developer | Repositorio (`T01`), setup Flutter (`T02`), tablero GitHub Projects (`T08`), integración (`T17`) y README (`T23`) |
| Integrante 3 | Mobile Developer | Estructura y pantallas UI (`T03`, `T04`), geolocalización (`T09`), tarjetas (`T12`), mapa (`T18`) |
| Integrante 4 | API / Data Developer | Open-Meteo (`T05`, `T06`), clima actual y pronóstico horario (`T10`, `T11`), indicador de riesgo (`T13`, `T20`) |

### 3. Verificación en vivo de Open-Meteo (T05)

```bash
python scripts/verify_open_meteo.py
```

---

## Flujo de trabajo en GitHub (GitHub Flow)

1. **Nunca hacer commits directamente en `main`**.
2. Trabajar en ramas independientes (ejemplo: `Robles-Hector`, `feature/weather-api`, `feature/risk-map`).
3. Usar **Conventional Commits** (`feat:`, `fix:`, `docs:`, `test:`, `refactor:`).
4. Integrar a `main` únicamente mediante **Pull Request** revisado y probado.

---

## Documentación adicional

- [Arquitectura del sistema](docs/architecture.md)
- [Product Backlog y Sprints Scrum](docs/product-backlog.md)
- [Documentación de Open-Meteo y fuentes oficiales](docs/api-documentation.md)
- [Plan y resultados de pruebas](docs/test-plan-and-results.md)
- [Guion de demostración y presentación](docs/presentacion-demo.md)
- [Contexto general del proyecto](docs/CONTEXTO_GENERAL_ALERTA_NINO.md)
- [Estado actual del proyecto](docs/ESTADO_ACTUAL_DEL_PROYECTO.md)
