# Product Backlog y Planificación Scrum — Alerta Niño

## 1. Equipo Scrum (4 integrantes)

| Integrante | Rol | Responsabilidades clave |
| --- | --- | --- |
| Integrante 1 | Product Owner (PO) | Priorización del Product Backlog, criterios de aceptación, fuentes oficiales (INAMHI/SNGR), presentación |
| Integrante 2 | Scrum Master / Developer | Repositorio GitHub, tablero Kanban, configuración Flutter, revisión de PRs, integración y documentación |
| Integrante 3 | Mobile Developer | Pantallas Flutter, navegación, widgets reutilizables, geolocalización y mapa |
| Integrante 4 | API / Data Developer | Integración Open-Meteo, modelos JSON, pronóstico horario, cálculo experimental de riesgo y pruebas |

---

## 2. Product Backlog

| ID | Historia de usuario | Prioridad | Story Points | Alcance | Estado en rama `Robles-Hector` |
| --- | --- | --- | :---: | --- | --- |
| HU01 | Consultar clima actual de mi localidad | Alta | 3 | MVP | Implementada |
| HU02 | Obtener ubicación del usuario (GPS + manual) | Alta | 3 | MVP | Implementada |
| HU03 | Consultar pronóstico de lluvia por hora y 3 días | Alta | 5 | MVP | Implementada |
| HU04 | Visualizar indicadores meteorológicos | Alta | 3 | MVP | Implementada |
| HU05 | Identificar condiciones de posible riesgo (experimental) | Alta | 5 | MVP | Implementada |
| HU06 | Mostrar recomendaciones preventivas | Alta | 2 | MVP | Implementada |
| HU07 | Visualizar mapa de ubicación | Media | 5 | Should have | Pendiente (Sprint 3) |
| HU08 | Consultar zonas vulnerables | Media | 5 | Should have | Pendiente (depende de capas GIS) |
| HU09 | Consultar alertas oficiales (INAMHI / SNGR) | Media | 5 | Should have | Referencias integradas (sin API oficial directa) |
| HU10 | Reportar inundaciones comunitarias | Baja | 8 | Could have | Fuera del MVP |
| HU11 | Recibir notificaciones push | Baja | 8 | Could have | Fuera del MVP |

---

## 3. Detalle de entregables cubiertos por Sprint 2 y Sprint 4

### Sprint 2 — Integración meteorológica y lógica principal
- Integración completa con Open-Meteo (`/v1/forecast`) por coordenadas geográficas.
- Modelos de datos para clima actual, pronóstico por horas (72 h) y resumen diario (3 días).
- Visualización de temperatura, humedad, precipitación/lluvia, viento y código meteorológico WMO en español.
- Servicio de geolocalización GPS con respaldo de 13 localidades ecuatorianas manuales.
- Manejo tipado de errores de conexión, timeout, HTTP y JSON incompleto.
- Indicador experimental de riesgo separado de alertas oficiales, con explicación de factores y estado `Sin información suficiente`.
- Recomendaciones preventivas contextualizadas y guía Antes / Durante / Después.

### Sprint 4 — Integración, pruebas, documentación y entrega
- Integración completa de servicios, utilidades, widgets y pantallas en `MainShell`.
- Suite de pruebas unitarias (`mobile/test/`) con simulación HTTP (`MockClient`) y validación de reglas de riesgo.
- Script de verificación en vivo de Open-Meteo (`scripts/verify_open_meteo.py`) ejecutado sobre 5 localidades ecuatorianas.
- Documentación técnica completa (`README.md`, arquitectura, API, pruebas y guion de demo/presentación).

---

## 4. Tablero Kanban recomendado (GitHub Projects)

- **Nombre**: `Alerta Niño – Scrum Board`
- **Columnas**: `Backlog` → `To Do` → `In Progress` → `Code Review` → `Testing` → `Done`
- **Campos personalizados**: `Sprint`, `Prioridad`, `Responsable`, `Story Points`, `Tipo`, `Estado`

## 5. Definition of Done (DoD)
1. Código implementado y estructurado según la arquitectura del proyecto.
2. Cumple todos los criterios de aceptación de la historia de usuario.
3. Pruebas unitarias y/o funcionales ejecutadas sin fallos críticos.
4. Revisión mediante Pull Request antes de fusionar en `main`.
5. Documentación actualizada.
