# CONTEXTO GENERAL DEL PROYECTO: ALERTA NIÑO

## 1. Información general
- **Nombre del proyecto**: Alerta Niño.
- **Tipo de proyecto**: Aplicación móvil para prevención y gestión de riesgos naturales.
- **Contexto geográfico**: Ecuador.
- **Problema principal**: Riesgos asociados al fenómeno de El Niño, especialmente lluvias intensas, inundaciones y posibles desbordamientos de ríos.
- **Contexto de desarrollo**: Hackathon (ESPE).
- **Tamaño del equipo**: 4 integrantes.
- **Metodología de desarrollo**: Scrum.
- **Control de versiones**: Git y GitHub, utilizando GitHub Flow.
- **Tecnología móvil**: Flutter (Dart).
- **Nivel de experiencia del equipo**: Intermedio.

## 2. Descripción y objetivo general
Desarrollar una aplicación móvil que permita consultar las condiciones meteorológicas actuales, visualizar pronósticos de precipitaciones e identificar condiciones que podrían aumentar el riesgo de inundaciones, proporcionando información preventiva comprensible a las comunidades ecuatorianas.

## 3. Alcance del MVP
- **Must have**: clima actual (Open-Meteo), ubicación por GPS o selección manual, pronóstico de lluvias por hora y 3 días, tarjetas de indicadores meteorológicos, indicador experimental de riesgo explicable y recomendaciones preventivas.
- **Should have**: mapa interactivo, zonas vulnerables con datos geográficos disponibles, consulta de alertas oficiales (INAMHI / SNGR).
- **Could have (futuro)**: reportes comunitarios, notificaciones push, autenticación, backend propio (FastAPI / Firebase / PostgreSQL) y modelos hidrológicos calibrados.

## 4. Fuentes de información
- **Open-Meteo**: `https://api.open-meteo.com/v1/forecast` (variables `temperature_2m`, `relative_humidity_2m`, `precipitation`, `precipitation_probability`, `rain`, `wind_speed_10m`, `weather_code`).
- **INAMHI**: `https://servicios.inamhi.gob.ec/` (referencia oficial).
- **Secretaría Nacional de Gestión de Riesgos (SNGR)**: `https://www.gestionderiesgos.gob.ec/monitoreo-de-inundaciones/` (referencia oficial).

## 5. Principios de desarrollo
1. Priorizar un MVP funcional sobre funcionalidades incompletas.
2. Utilizar Flutter y Dart como tecnología móvil principal.
3. Mantener estrictamente separadas las predicciones meteorológicas, el indicador experimental y las alertas oficiales.
4. No inventar datos meteorológicos ni alertas oficiales; mostrar `Sin información suficiente` cuando falten datos.
5. Mantener una arquitectura modular, aplicar Scrum y GitHub Flow (sin commits directos en `main`).
