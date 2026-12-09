# Product Backlog y Planificación Scrum — Alerta Niño

## 1. Equipo Scrum (4 integrantes)

| Integrante | Rol Scrum | Responsabilidades principales |
| --- | --- | --- |
| **Integrante 1** | Product Owner (PO) | Priorización del Product Backlog, historias y criterios de aceptación, fuentes oficiales (INAMHI/SNGR), recomendaciones preventivas y presentación |
| **Integrante 2** *(Héctor Robles)* | Scrum Master / Developer | Repositorio GitHub (`T01`), configuración inicial Flutter (`T02`), tablero GitHub Projects (`T08`), revisión de PRs, integración (`T17`) y documentación README (`T23`) |
| **Integrante 3** | Mobile Developer | Estructura UI y pantallas Flutter (`T03`, `T04`), navegación, geolocalización (`T09`), tarjetas meteorológicas (`T12`) y mapa básico (`T18`) |
| **Integrante 4** *(Héctor Robles)* | API / Data Developer | Investigar y probar Open-Meteo (`T05`), servicio meteorológico (`T06`), clima actual y pronóstico por hora (`T10`, `T11`), indicador experimental de riesgo (`T13`, `T20`) e integración de servicios (`T15`, `T17`) |

---

## 2. Tareas del Sprint 1 — Fundamentos y diseño (Día 1)

**Sprint Goal**: Establecer la estructura técnica del proyecto, preparar el repositorio y conseguir una primera comunicación exitosa con Open-Meteo.

| ID | Tarea | Responsable | Estado |
| --- | --- | --- | --- |
| **T01** | Crear repositorio GitHub (`Hackathon-ESPE`) | **Integrante 2** | ✅ Completada |
| **T02** | Configurar proyecto Flutter (`mobile/`, dependencias, Android/Web) | **Integrantes 2 y 3** | ✅ Completada (base lista) |
| T03 | Crear estructura de carpetas | Integrante 3 | ✅ Base lista para personalización UI |
| T04 | Diseñar pantalla principal | Integrante 3 | ✅ Base funcional lista para ajustes UI |
| **T05** | Investigar y probar Open-Meteo | **Integrante 4** | ✅ Completada (`docs/api-documentation.md` + `scripts/verify_open_meteo.py`) |
| **T06** | Crear servicio meteorológico (`WeatherService` + `WeatherData`) | **Integrante 4** | ✅ Completada (con pruebas `MockClient`) |
| T07 | Definir historias y criterios de aceptación | Integrante 1 | Pendiente validación PO |
| **T08** | Configurar tablero GitHub Projects (`Alerta Niño – Scrum Board`) | **Integrante 2** | ✅ Completada ([Tablero Scrum](https://github.com/users/Robles-Hector/projects/1)) |

---

## 3. Tareas del Sprint 2 — Funcionalidades principales (Día 2)

| ID | Tarea | Responsable | Estado |
| --- | --- | --- | --- |
| T09 | Implementar geolocalización | Integrante 3 | Base implementada (`LocationService` + 13 localidades manuales) |
| **T10** | Obtener datos meteorológicos actuales | **Integrante 4** | ✅ Completada |
| **T11** | Procesar pronóstico por hora | **Integrante 4** | ✅ Completada (72 h + resumen 3 días) |
| T12 | Mostrar tarjetas meteorológicas | Integrante 3 | Base implementada (`WeatherCard`, `ForecastCard`) |
| **T13** | Crear indicador de riesgo experimental | **Integrantes 1 y 4** | ✅ Implementada (`RiskCalculator` + separación oficial) |
| T14 | Crear recomendaciones preventivas | Integrante 1 | Base implementada (`PreventionRecommendations`) |
| **T15** | Integrar servicios con interfaces | **Integrantes 3 y 4** | ✅ Integración base funcionando |
| **T16** | Realizar pruebas de funcionamiento | **Todo el equipo** | ✅ 18/18 pruebas Flutter + 5/5 ciudades en vivo |

---

## 4. Tareas del Sprint 3 — Integración, pruebas y presentación (Día 3)

| ID | Tarea | Responsable | Estado |
| --- | --- | --- | --- |
| **T17** | Integrar todos los módulos | **Integrantes 2, 3 y 4** | ✅ Base integrada |
| T18 | Implementar mapa básico | Integrante 3 | Pendiente (`feature/risk-map`) |
| T19 | Investigar e incorporar información oficial disponible | Integrante 1 | Referencias INAMHI/SNGR integradas |
| **T20** | Validar indicador de riesgo | **Integrantes 1 y 4** | ✅ Validado con pruebas unitarias y datos reales |
| **T21** | Corregir errores de integración | **Todo el equipo** | ✅ Overflow en tarjetas diarias corregido |
| **T22** | Probar diferentes ubicaciones | **Todo el equipo** | ✅ Validado en Sangolquí, Quito, Guayaquil, Esmeraldas y Babahoyo |
| **T23** | Documentar proyecto en README | **Integrante 2** | ✅ Completada |
| **T24** | Preparar presentación y demo | **Todo el equipo** | ✅ Guion base en `docs/presentacion-demo.md` |

---

## 5. Product Backlog general (HU01–HU11)

| ID | Historia de usuario | Prioridad | Story Points | Alcance |
| --- | --- | --- | :---: | --- |
| HU01 | Consultar condiciones meteorológicas actuales | Alta | 3 | MVP |
| HU02 | Obtener ubicación del usuario (GPS + manual) | Alta | 3 | MVP |
| HU03 | Consultar pronóstico de lluvia por hora | Alta | 5 | MVP |
| HU04 | Visualizar indicadores meteorológicos | Alta | 3 | MVP |
| HU05 | Identificar condiciones de posible riesgo | Alta | 5 | MVP |
| HU06 | Mostrar recomendaciones preventivas | Alta | 2 | MVP |
| HU07 | Visualizar mapa de ubicación | Media | 5 | Should have |
| HU08 | Consultar zonas vulnerables | Media | 5 | Should have |
| HU09 | Consultar alertas oficiales | Media | 5 | Should have |
| HU10 | Reportar inundaciones | Baja | 8 | Could have |
| HU11 | Recibir notificaciones push | Baja | 8 | Could have |

---

## 6. Tablero Kanban en GitHub Projects (`T08`)

- **Nombre**: `Alerta Niño – Scrum Board`
- **Columnas (`Status`)**: `Backlog` → `To Do` → `In Progress` → `Code Review` → `Testing` → `Done`
- **Campos personalizados**: `Sprint`, `Prioridad`, `Responsable`, `Story Points`, `Tipo`, `Estado`

## 7. Definition of Done (DoD)
1. El código está implementado y cumple los criterios de aceptación.
2. Se realizaron pruebas básicas (`flutter test`) sin errores críticos.
3. El código fue revisado por otro integrante mediante Pull Request.
4. Los cambios están integrados en `main` y la aplicación puede ejecutarse.
