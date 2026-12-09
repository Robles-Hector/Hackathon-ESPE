# ESTADO ACTUAL DEL PROYECTO — ALERTA NIÑO

- **Fecha de actualización**: 2026-12-09
- **Repositorio**: `https://github.com/Robles-Hector/Hackathon-ESPE`
- **Rama activa de desarrollo**: `Robles-Hector` (sin commits directos en `main`, conforme a GitHub Flow)

## 1. Funcionalidades implementadas (Sprint 2 y Sprint 4)
- [x] Estructura modular del proyecto Flutter (`mobile/lib/models`, `services`, `utils`, `widgets`, `screens`).
- [x] Integración completa con Open-Meteo (`WeatherService`) por coordenadas y zona horaria `America/Guayaquil`.
- [x] Modelos seguros para clima actual, pronóstico por hora (72 h) y pronóstico diario (3 días).
- [x] Manejo tipado de errores de conexión, timeout, HTTP, coordenadas inválidas y JSON corrupto.
- [x] Servicio de geolocalización GPS (`LocationService`) + catálogo manual de 13 localidades de Ecuador (`EcuadorLocations`).
- [x] Indicador experimental de riesgo (`RiskCalculator`) con explicación de factores, estado `Sin información suficiente` y separación estricta respecto a alertas oficiales.
- [x] Recomendaciones preventivas contextuales y guía comunitaria Antes / Durante / Después (`PreventionRecommendations`).
- [x] Pantallas integradas (`HomeScreen`, `ForecastScreen`, `AlertsScreen`) y navegación principal (`MainShell`).
- [x] Pruebas unitarias en `mobile/test/` + script de verificación en vivo `scripts/verify_open_meteo.py` (5/5 ciudades ecuatorianas validadas).
- [x] Documentación técnica completa (`README.md`, arquitectura, Product Backlog, API, plan de pruebas y guion de demo).

## 2. Tareas pendientes para integración del equipo (Sprint 1 / Sprint 3)
- [ ] Ejecutar `flutter create --platforms=android,ios .` dentro de `mobile/` en una máquina con Flutter SDK para generar los wrappers nativos Android/iOS y probar en emulador o dispositivo real.
- [ ] Integrar mapa interactivo de ubicación y zonas vulnerables (HU07 / HU08) en una rama `feature/risk-map`.
- [ ] Revisar y fusionar la rama `Robles-Hector` hacia `main` mediante Pull Request.
- [ ] Crear el tablero `Alerta Niño – Scrum Board` en GitHub Projects y registrar HU01–HU11 como Issues.

## 3. Decisiones técnicas registradas
- **Sin backend en el MVP**: consumo directo de Open-Meteo desde Flutter mediante `package:http` para maximizar velocidad y confiabilidad durante el hackathon.
- **Compatibilidad Flutter**: uso de `Color.withAlpha(...)` en widgets en lugar de APIs experimentales o deprecadas para compilar limpiamente en cualquier versión de Flutter 3.x.
- **Transparencia de fuentes oficiales**: `OfficialSourcesService` declara `hasLiveOfficialFeed = false` y muestra enlaces a INAMHI y SNGR sin fabricar alertas simuladas.
