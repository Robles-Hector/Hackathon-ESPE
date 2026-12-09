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
    │   │   └── prevention_recommendations.dart
    │   ├── widgets/
    │   │   ├── weather_card.dart
    │   │   ├── forecast_card.dart
    │   │   ├── risk_indicator.dart
    │   │   └── location_selector_sheet.dart
    │   └── screens/
    │       ├── home_screen.dart
    │       ├── forecast_screen.dart
    │       └── alerts_screen.dart
    └── test/
        ├── weather_model_test.dart
        ├── weather_service_test.dart
        ├── risk_calculator_test.dart
        └── prevention_recommendations_test.dart
```

---

## Cómo ejecutar el proyecto

### 1. Requisitos previos
- **Flutter SDK** (`>= 3.19` / Dart `>= 3.3.0`)
- Dispositivo físico Android/iOS o emulador configurado (`flutter doctor`)

### 2. Instalar dependencias y generar plataformas nativas (primera vez)
Si clonas el proyecto por primera vez y deseas generar las carpetas `android/` e `ios/` en tu entorno local:

```bash
cd mobile
flutter create --platforms=android,ios --org ec.edu.espe.alertanino .
flutter pub get
```

> **Nota sobre permisos de geolocalización (HU02)**:
> - En **Android** (`mobile/android/app/src/main/AndroidManifest.xml`), agrega:
>   - `android.permission.INTERNET`
>   - `android.permission.ACCESS_COARSE_LOCATION`
>   - `android.permission.ACCESS_FINE_LOCATION`
> - En **iOS** (`mobile/ios/Runner/Info.plist`), agrega `NSLocationWhenInUseUsageDescription`.
> - Incluso sin permisos GPS, la app permite seleccionar manualmente 13 localidades de Ecuador (incluida **Sangolquí – ESPE**, Quito, Guayaquil, Esmeraldas, Portoviejo, Chone, Babahoyo, etc.).

### 3. Ejecutar la aplicación

```bash
cd mobile
flutter run
```

### 4. Ejecutar pruebas

```bash
# Pruebas unitarias en Flutter/Dart
cd mobile
flutter test

# Verificación en vivo de Open-Meteo en 5 localidades ecuatorianas (Python 3)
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
