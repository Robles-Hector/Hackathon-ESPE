# ESTADO ACTUAL DEL PROYECTO — ALERTA NIÑO

- **Fecha de actualización**: 2026-12-10
- **Repositorio**: `https://github.com/Robles-Hector/Hackathon-ESPE`
- **Rama principal protegida**: `main` (Default branch con Ruleset `Protect main`: PR obligatorio, 1 aprobación, bloqueo de force push y eliminación)
- **Ramas activas del equipo**: `Lima-Angel`, `Robles-Hector` (siguiendo GitHub Flow: sin commits directos a `main`)
- **Tablero Scrum**: [Alerta Niño – Scrum Board](https://github.com/users/Robles-Hector/projects/1)

---

## 1. Integraciones recientes en `main`
- [x] Estructura base del MVP en Flutter (`mobile/` con Android y Web), integración con Open-Meteo, geolocalización + 13 localidades manuales, indicador experimental y guía preventiva.
- [x] **PR #15 y PR #16 fusionados en `main`**: ajuste de viento fuerte a precaución (Amarillo), prueba unitaria específica, justificación de umbrales y documentación sincronizada.
- [x] **Auditoría QA en dispositivo físico (Xiaomi Redmi Note 12, Android 15)**: veredicto `LISTA CON OBSERVACIONES` (0 críticos, 0 altos, APK release 49.5 MB compilado).
- [x] **Correcciones post-auditoría**: protección contra race condition en cambio rápido de localidad (`_latestRequestId`, D-M01), 6 pruebas unitarias para `LocationService` (D-M02), enlaces oficiales INAMHI/SNGR clickeables con `url_launcher` (D-B02) y mejoras cosméticas (`H02` / `D-B03`). Total: **27/27 pruebas Flutter aprobadas**.

---

## 2. Estado de funcionalidades del MVP
- [x] **HU01 — Clima actual**: temperatura, humedad, precipitación/lluvia, viento, código WMO y hora de actualización vía Open-Meteo.
- [x] **HU02 — Ubicación**: `LocationService` (`geolocator`) + catálogo manual de 13 localidades ecuatorianas.
- [x] **HU03 — Pronóstico de lluvias**: vista de 24 h / 72 h por hora y resumen diario de 3 días.
- [x] **HU04 — Indicadores meteorológicos**: tarjetas visuales con unidades claras (`°C`, `%`, `mm`, `km/h`).
- [x] **HU05 — Indicador experimental de riesgo**: reglas explicables (`normal`, `caution`, `elevated`, `insufficientData`) separadas estrictamente de alertas oficiales (`officialAlert` solo con boletín oficial INAMHI/SNGR).
- [x] **HU06 — Recomendaciones preventivas**: acciones inmediatas por nivel + guía comunitaria Antes / Durante / Después + ECU 911.
- [x] **HU07 — Mapa interactivo (OpenStreetMap)**: 4.ª pestaña `Mapa` (`RiskMapScreen` con `flutter_map` + `latlong2`), ubicación GPS/manual con halo de color según riesgo, marcadores de las 13 localidades ecuatorianas, consulta directa al tocar cualquier punto del mapa, capa activable de zonas referenciales históricas de El Niño (HU08 orientativo) y acceso directo al visor oficial de la SNGR.

---

## 3. Pendientes prioritarios antes de la entrega final
- [ ] **Prueba física en dispositivo Android (Redmi)**: verificar permisos GPS, coordenadas obtenidas, manejo de errores sin internet, carga y actualización real.
- [ ] **Revisión visual y UX en dispositivo**: validar pantallas `Inicio`, `Pronóstico` y `Alertas` en pantalla real y aplicar mejoras de diseño si se detectan detalles.
- [ ] **Validación en múltiples localidades**: comprobar comportamiento con distintas ciudades y condiciones meteorológicas en el APK instalado.
- [ ] **Generación de APK y ensayo de demostración**: compilar APK (`flutter build apk --release`), instalarlo en el celular y ensayar el pitch de 5 minutos (`docs/presentacion-demo.md`).

---

## 4. Funcionalidades adicionales (post-MVP / si sobra tiempo)
- [ ] Capas GIS oficiales descargables de zonas vulnerables de la SNGR (HU08 avanzado — actualmente se muestran zonas referenciales históricas con aviso explícito + acceso directo al visor oficial SNGR).
- [ ] Integración automatizada de alertas oficiales INAMHI/SNGR (HU09 — actualmente `OfficialSourcesService` mantiene `hasLiveOfficialFeed = false` y muestra referencias explícitas sin fabricar alertas).
- [ ] Reportes comunitarios de inundaciones (HU10) y notificaciones push (HU11).
