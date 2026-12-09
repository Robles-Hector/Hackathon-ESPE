# ESTADO ACTUAL DEL PROYECTO — ALERTA NIÑO

- **Fecha de actualización**: 2026-12-09
- **Repositorio**: `https://github.com/Robles-Hector/Hackathon-ESPE`
- **Rama de trabajo**: `Robles-Hector` (sin commits directos en `main`, siguiendo GitHub Flow)
- **Roles asumidos en esta rama**: **Integrante 2 (Scrum Master / Developer)** e **Integrante 4 (API / Data Developer)**

## 1. Tareas de Integrante 2 completadas
- [x] **T01**: Creación del repositorio público en GitHub (`Robles-Hector/Hackathon-ESPE`).
- [x] **T02**: Configuración completa del proyecto Flutter (`mobile/pubspec.yaml`, plataformas Android/Web, permisos GPS/Internet, análisis estático).
- [x] **T08**: Plantillas de Issues/PR en `.github/` y tablero Kanban `Alerta Niño – Scrum Board` en GitHub Projects.
- [x] **T17 / T23**: Integración base del MVP y documentación completa (`README.md`, arquitectura, Product Backlog, guía de demo).

## 2. Tareas de Integrante 4 completadas
- [x] **T05**: Investigación y validación en vivo de la API **Open-Meteo** (`/v1/forecast`, zona horaria `America/Guayaquil`) en 5 localidades ecuatorianas (`scripts/verify_open_meteo.py`).
- [x] **T06**: Servicio meteorológico modular (`WeatherService`) con manejo tipado de errores de conexión, timeout, HTTP, coordenadas inválidas y JSON corrupto.
- [x] **T10 / T11**: Modelos y procesamiento de clima actual, pronóstico por horas (72 h) y resumen de 3 días (`WeatherData`, `CurrentWeather`, `HourlyForecast`, `DailyForecast`).
- [x] **T13 / T20**: Indicador experimental de riesgo (`RiskCalculator`) con explicación de factores, estado `Sin información suficiente` y separación estricta respecto a alertas oficiales (INAMHI / SNGR).
- [x] **T15 / T16 / T21 / T22**: Integración de servicios con la app Flutter y verificación de **18/18 pruebas** (`flutter test`).

## 3. Tareas abiertas para colaboración del equipo (Integrantes 1 y 3)
- [ ] **Integrante 1 (PO)**: Validar criterios de aceptación (T07), ajustar textos preventivos (T14), investigar boletines oficiales INAMHI/SNGR (T19) y afinar el pitch final (T24).
- [ ] **Integrante 3 (Mobile UI)**: Personalizar el diseño visual en Figma/Flutter (T03, T04, T12), probar GPS en dispositivo físico (T09) e implementar mapa interactivo en `feature/risk-map` (T18).
- [ ] **Todo el equipo**: Revisar Pull Request desde `Robles-Hector` hacia `main` y mover las tarjetas en `Alerta Niño – Scrum Board`.

## 4. Decisiones técnicas registradas
- **Sin backend en el MVP**: Flutter consume Open-Meteo directamente vía `package:http` para garantizar un MVP funcional dentro del tiempo del hackathon.
- **Respaldo sin GPS**: catálogo de 13 localidades ecuatorianas (`EcuadorLocations`) para pruebas inmediatas en web/emulador y usuarios sin permisos GPS.
- **Transparencia de alertas oficiales**: `OfficialSourcesService` declara `hasLiveOfficialFeed = false` y muestra portales de INAMHI y SNGR sin fabricar alertas falsas.
