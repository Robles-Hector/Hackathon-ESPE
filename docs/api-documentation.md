# Documentación de APIs y Fuentes de Datos — Alerta Niño

## 1. Open-Meteo Forecast API (Fuente meteorológica principal)

- **Documentación oficial**: https://open-meteo.com/en/docs
- **Endpoint**: `GET https://api.open-meteo.com/v1/forecast`
- **Autenticación**: No requiere API key para uso no comercial / prototipo de hackathon.
- **Zona horaria usada**: `America/Guayaquil`

### Parámetros consultados por `WeatherService`

| Parámetro | Valor | Descripción |
| --- | --- | --- |
| `latitude` | ej. `-0.3145` | Latitud decimal (`[-90, 90]`) |
| `longitude` | ej. `-78.4426` | Longitud decimal (`[-180, 180]`) |
| `current` | `temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m,weather_code` | Condiciones actuales |
| `hourly` | `temperature_2m,precipitation,precipitation_probability,rain,weather_code` | Pronóstico horario (72 registros para 3 días) |
| `daily` | `temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,weather_code` | Resumen diario |
| `forecast_days` | `3` | Horizonte de 3 días (configurable entre 1 y 16) |
| `timezone` | `America/Guayaquil` | Hora local de Ecuador continental |

### Ejemplo de consulta real (Quito)

```http
GET https://api.open-meteo.com/v1/forecast?latitude=-0.1807&longitude=-78.4678&current=temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m,weather_code&hourly=temperature_2m,precipitation,precipitation_probability,rain,weather_code&daily=temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,weather_code&forecast_days=3&timezone=America%2FGuayaquil
```

### Ejemplo de respuesta JSON (extracto validado)

```json
{
  "latitude": -0.1807,
  "longitude": -78.4678,
  "timezone": "America/Guayaquil",
  "elevation": 2850.0,
  "current": {
    "time": "2026-12-09T07:30",
    "interval": 900,
    "temperature_2m": 12.4,
    "relative_humidity_2m": 90,
    "precipitation": 0.03,
    "rain": 0.03,
    "wind_speed_10m": 2.7,
    "weather_code": 51
  },
  "hourly": {
    "time": ["2026-12-09T00:00", "2026-12-09T01:00"],
    "temperature_2m": [11.5, 10.9],
    "precipitation": [0.2, 0.0],
    "precipitation_probability": [44, 45],
    "rain": [0.2, 0.0],
    "weather_code": [51, 3]
  },
  "daily": {
    "time": ["2026-12-09", "2026-12-10", "2026-12-11"],
    "temperature_2m_max": [17.0, 16.8, 19.1],
    "temperature_2m_min": [10.0, 10.2, 10.3],
    "precipitation_sum": [11.5, 31.1, 8.7],
    "precipitation_probability_max": [100, 100, 100],
    "weather_code": [81, 81, 81]
  }
}
```

### Gestión de errores en `WeatherService`

| Tipo (`WeatherServiceErrorType`) | Causa | Comportamiento en la app |
| --- | --- | --- |
| `invalidCoordinates` | Latitud o longitud fuera de rango | Detiene la petición antes de salir a red |
| `noConnection` | `SocketException` / `ClientException` | Banner de error con botón Reintentar + estado `Sin información suficiente` |
| `timeout` | Excede 12 segundos | Informa demora de red y permite reintentar |
| `httpError` | Código HTTP distinto de 200 o `error: true` | Muestra código HTTP sin romper la interfaz |
| `invalidData` | JSON malformado o sin `current` | Evita fallos de parseo y pasa a `Sin información suficiente` |

---

## 2. Fuentes oficiales ecuatorianas (Referencia y fase siguiente)

| Institución | Portal oficial | Rol en Alerta Niño |
| --- | --- | --- |
| **INAMHI** (Instituto Nacional de Meteorología e Hidrología) | https://servicios.inamhi.gob.ec/ | Boletines, advertencias meteorológicas y datos hidrometeorológicos oficiales |
| **SNGR** (Secretaría Nacional de Gestión de Riesgos) | https://www.gestionderiesgos.gob.ec/monitoreo-de-inundaciones/ | Mapas de amenaza por inundación y alertas oficiales por cantón |

> **Nota técnica**: La existencia de visores web oficiales no garantiza una API pública abierta. Por ello, `OfficialSourcesService` mantiene explícitamente `hasLiveOfficialFeed = false` en el MVP, muestra los portales oficiales para verificación humana y **nunca simula ni inventa alertas oficiales**.

---

## 3. Justificación de los umbrales del indicador experimental (`RiskThresholds`)

Los valores configurados en `mobile/lib/models/risk_assessment_model.dart` son **umbrales experimentales provisionales** pensados para el MVP del hackathon, inspirados en rangos meteorológicos de intensidad de precipitación (OMM/WMO) y escala de viento Beaufort, sujetos a calibración futura con datos históricos del **INAMHI** y mapas de amenaza de la **SNGR**:

| Nivel experimental | Variable | Umbral inicial | Justificación técnica provisional |
| --- | --- | :---: | --- |
| **Precaución (Amarillo)** | Precipitación actual | `>= 0.5 mm` | Señala inicio de lluvia perceptible que amerita seguimiento. |
| **Precaución (Amarillo)** | Acumulado 6 h / 24 h | `>= 5.0 mm` / `>= 15.0 mm` | Lluvia ligera-moderada sostenida que puede generar encharcamientos menores. |
| **Precaución (Amarillo)** | Probabilidad máx. (6 h) | `>= 60 %` | Alta probabilidad de precipitación en el corto plazo. |
| **Precaución (Amarillo)** | Viento sostenido (`10 m`) | `>= 45.0 km/h` | Viento fuerte (Beaufort 6+); tras el **PR #15** se clasifica como precaución y **no** activa Naranja por sí solo sin lluvia significativa. |
| **Atención elevada (Naranja)** | Precipitación actual / Pico horario (6 h) | `>= 7.5 mm` / `>= 10.0 mm/h` | Rango meteorológico de lluvia fuerte (`> 7.6–10 mm/h`), con potencial de escorrentía rápida en drenajes urbanos y quebradas. |
| **Atención elevada (Naranja)** | Acumulado 6 h / 24 h | `>= 20.0 mm` / `>= 45.0 mm` | Acumulación significativa en ventanas cortas/diarias capaz de saturar suelos en zonas vulnerables durante El Niño. |
| **Alerta oficial (Rojo)** | Boletín oficial vigente | Solo `OfficialAlert` | **Nunca** se dispara con Open-Meteo; exige fuente oficial vigente (INAMHI / SNGR). |
| **Sin información** | Datos nulos o incompletos | Faltan entradas clave | Evita mostrar un nivel verde falso ante fallos de red o respuestas parciales. |
