# Product Backlog y Planificación Scrum — Alerta Niño

## 1. Equipo Scrum (4 integrantes)

| Integrante | Rol Scrum | Responsabilidades principales |
| --- | --- | --- |
| **Integrante 1** | Product Owner (PO) | Priorización del Product Backlog, historias y criterios de aceptación, fuentes oficiales (INAMHI/SNGR), recomendaciones preventivas y presentación |
| **Integrante 2** | Scrum Master / Developer | Repositorio GitHub (`T01`), configuración inicial Flutter (`T02`), tablero GitHub Projects (`T08`), revisión de PRs, integración (`T17`) y documentación README (`T23`) |
| **Integrante 3** | Mobile Developer | Estructura UI y pantallas Flutter (`T03`, `T04`), navegación, geolocalización (`T09`), tarjetas meteorológicas (`T12`) y mapa básico (`T18`) |
| **Integrante 4** | API / Data Developer | Investigar y probar Open-Meteo (`T05`), servicio meteorológico (`T06`), clima actual y pronóstico por hora (`T10`, `T11`), indicador experimental de riesgo (`T13`, `T20`) e integración de servicios (`T15`, `T17`) |

---

## 2. Product Backlog general (HU01–HU11) — Estado sincronizado

| ID | Historia de usuario | Prioridad | Story Points | Alcance | Estado actual |
| --- | --- | --- | :---: | --- | --- |
| HU01 | Consultar condiciones meteorológicas actuales | Alta | 3 | MVP | ✅ Implementada y probada |
| HU02 | Obtener ubicación del usuario (GPS + manual) | Alta | 3 | MVP | ✅ Implementada (pendiente prueba GPS en dispositivo físico) |
| HU03 | Consultar pronóstico de lluvia por hora y 3 días | Alta | 5 | MVP | ✅ Implementada y probada |
| HU04 | Visualizar indicadores meteorológicos | Alta | 3 | MVP | ✅ Implementada (pendiente pulido visual en dispositivo) |
| HU05 | Identificar condiciones de posible riesgo (experimental) | Alta | 5 | MVP | ✅ Implementada y ajustada (PR #15: viento fuerte → precaución; umbrales documentados) |
| HU06 | Mostrar recomendaciones preventivas | Alta | 2 | MVP | ✅ Implementada y probada |
| HU07 | Visualizar mapa de ubicación (OpenStreetMap) | Media | 5 | Should have | ✅ Implementada (`RiskMapScreen` con `flutter_map`, 13 localidades, selección por toque y botón GPS) |
| HU08 | Consultar zonas vulnerables | Media | 5 | Should have | ✅ Implementada (capa y listado interactivo de zonas históricas El Niño + enlace directo al visor oficial SNGR; capas GIS oficiales para fase posterior) |
| HU09 | Consultar alertas oficiales (INAMHI / SNGR) | Media | 5 | Should have | ✅ Referencias institucionales clickeables integradas con transparencia explícita (sin API oficial abierta; nunca se simulan alertas) |
| HU10 | Reportar inundaciones comunitarias | Baja | 8 | Could have | ✅ Implementada en prototipo local (`CommunityReportSheet` + persistencia local + marcadores en mapa y lista en Alertas, separados de alertas oficiales) |
| HU11 | Recibir notificaciones / avisos preventivos | Baja | 8 | Could have | ✅ Implementada en modalidad local in-app (`AlertPreferences` + `MaterialBanner` configurable; push remoto requiere backend/Firebase) |

---

## 3. Tareas del Sprint 1 — Fundamentos y diseño (Día 1)

**Sprint Goal**: Establecer la estructura técnica del proyecto, preparar el repositorio y conseguir una primera comunicación exitosa con Open-Meteo.

| ID | Tarea | Responsable | Estado |
| --- | --- | --- | --- |
| T01 | Crear repositorio GitHub (`Hackathon-ESPE`) y configurar rama `main` protegida | Integrante 2 | ✅ Completada |
| T02 | Configurar proyecto Flutter (`mobile/`, dependencias, Android/Web) | Integrantes 2 y 3 | ✅ Completada |
| T03 | Crear estructura de carpetas | Integrante 3 | ✅ Base lista para ajustes UI |
| T04 | Diseñar pantalla principal | Integrante 3 | ✅ Base funcional lista para revisión visual |
| T05 | Investigar y probar Open-Meteo | Integrante 4 | ✅ Completada (`docs/api-documentation.md` + `scripts/verify_open_meteo.py`) |
| T06 | Crear servicio meteorológico (`WeatherService` + `WeatherData`) | Integrante 4 | ✅ Completada (con pruebas `MockClient`) |
| T07 | Definir historias y criterios de aceptación | Integrante 1 | 🟡 En revisión de PO |
| T08 | Configurar tablero GitHub Projects (`Alerta Niño – Scrum Board`) | Integrante 2 | ✅ Completada ([Tablero Scrum](https://github.com/users/Robles-Hector/projects/1)) |

---

## 4. Tareas del Sprint 2 — Funcionalidades principales (Día 2)

| ID | Tarea | Responsable | Estado |
| --- | --- | --- | --- |
| T09 | Implementar geolocalización | Integrante 3 | ✅ Implementada (`LocationService` + 13 localidades manuales; falta prueba GPS física) |
| T10 | Obtener datos meteorológicos actuales | Integrante 4 | ✅ Completada |
| T11 | Procesar pronóstico por hora | Integrante 4 | ✅ Completada (72 h + resumen 3 días) |
| T12 | Mostrar tarjetas meteorológicas | Integrante 3 | ✅ Implementada (`WeatherCard`, `ForecastCard`) |
| T13 | Crear indicador de riesgo experimental | Integrantes 1 y 4 | ✅ Completada (ajustada con PR #15 y umbrales justificados) |
| T14 | Crear recomendaciones preventivas | Integrante 1 | ✅ Implementada (`PreventionRecommendations`) |
| T15 | Integrar servicios con interfaces | Integrantes 3 y 4 | ✅ Integrada en `MainShell` |
| T16 | Realizar pruebas de funcionamiento | Todo el equipo | ✅ Pruebas unitarias/widgets aprobadas + 5/5 ciudades en vivo |

---

## 5. Tareas del Sprint 3 — Integración, pruebas y presentación (Día 3)

| ID | Tarea | Responsable | Estado |
| --- | --- | --- | --- |
| T17 | Integrar todos los módulos | Integrantes 2, 3 y 4 | ✅ Base integrada en `main` |
| T18 | Implementar mapa básico | Integrante 3 | ⬜ Opcional post-MVP (`feature/risk-map`) |
| T19 | Investigar e incorporar información oficial disponible | Integrante 1 | 🟡 Referencias INAMHI/SNGR integradas explícitamente |
| T20 | Validar indicador de riesgo | Integrantes 1 y 4 | ✅ Validado con pruebas unitarias (incl. viento fuerte) y datos reales |
| T21 | Corregir errores de integración | Todo el equipo | ✅ Overflow en tarjetas diarias y clasificación de viento corregidos |
| T22 | Probar diferentes ubicaciones | Todo el equipo | ✅ Validado en Sangolquí, Quito, Guayaquil, Esmeraldas y Babahoyo (pendiente prueba en Android físico) |
| T23 | Documentar proyecto en README | Integrante 2 | ✅ Completada y actualizada |
| T24 | Preparar presentación y demo | Todo el equipo | 🟡 Guion en `docs/presentacion-demo.md`; falta APK y ensayo de demo |

---

## 6. Tablero Kanban en GitHub Projects (`T08`)

- **Nombre**: `Alerta Niño – Scrum Board`
- **Columnas (`Status`)**: `Backlog` → `To Do` → `In Progress` → `Code Review` → `Testing` → `Done`
- **Campos personalizados**: `Sprint`, `Prioridad`, `Responsable`, `Story Points`, `Tipo`, `Estado`

## 7. Definition of Done (DoD)
1. El código está implementado y cumple los criterios de aceptación.
2. Se ejecutaron `flutter analyze` y `flutter test` sin errores críticos.
3. El código fue revisado por otro integrante mediante Pull Request.
4. Los cambios están integrados en `main` y la aplicación puede ejecutarse.
