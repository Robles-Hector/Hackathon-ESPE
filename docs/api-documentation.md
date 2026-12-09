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
