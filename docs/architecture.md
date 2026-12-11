# Arquitectura del Sistema — Alerta Niño

## 1. Visión general

Para maximizar la entrega de un **MVP funcional en el hackathon**, **Alerta Niño** adopta una arquitectura modular orientada a cliente en **Flutter (Dart)** sin backend obligatorio en esta primera iteración. Flutter consulta directamente **Open-Meteo** mediante HTTP y separa estrictamente los datos meteorológicos, la evaluación experimental de condiciones y las referencias oficiales.

```mermaid
flowchart TD
    UI["Pantallas Flutter<br/>(HomeScreen · ForecastScreen · RiskMapScreen · AlertsScreen)"]
    Shell["MainShell (Estado e integración)"]
    LocSvc["LocationService (Geolocator GPS)<br/>+ EcuadorLocations (Selección manual)"]
    WeatherSvc["WeatherService (HTTP Open-Meteo)"]
    OfficialSvc["OfficialSourcesService<br/>(INAMHI · SNGR)"]
    RiskCalc["RiskCalculator<br/>(Indicador experimental + alertas oficiales)"]
    Prev["PreventionRecommendations<br/>(Guía Antes / Durante / Después)"]
    OpenMeteo[("API Open-Meteo<br/>/v1/forecast")]
    OSM[("OpenStreetMap<br/>flutter_map")]

    UI <--> Shell
    UI <--> OSM
    Shell --> LocSvc
    Shell --> WeatherSvc
    Shell --> OfficialSvc
    WeatherSvc <--> OpenMeteo
    Shell --> RiskCalc
    RiskCalc --> Prev
```

## 2. Flujo principal de datos

1. **Obtención de ubicación**: el usuario inicia con una localidad preconfigurada (`Sangolquí (ESPE)` por defecto) o solicita su ubicación GPS mediante `LocationService` (`geolocator`). Si el GPS falla o no hay permiso, se mantiene la selección manual sin bloquear la app.
2. **Consulta meteorológica**: `WeatherService.fetchWeather(latitude, longitude)` consulta `https://api.open-meteo.com/v1/forecast` con `timezone=America/Guayaquil` y `forecast_days=3`.
3. **Normalización de modelos**: `WeatherData.fromOpenMeteoJson()` parsea clima actual (`CurrentWeather`), 72 registros horarios (`HourlyForecast`) y 3 resúmenes diarios (`DailyForecast`).
4. **Evaluación de condiciones**: `RiskCalculator.evaluate()` combina `WeatherData` y `List<OfficialAlert>`:
   - Si existe una `OfficialAlert` vigente → `RiskLevel.officialAlert` (**Rojo**).
   - Si `weatherData` es nulo o incompleto → `RiskLevel.insufficientData` (**Sin información suficiente**).
   - Si supera umbrales experimentales de lluvia intensa o acumulada (actual, pico horario, 6 h o 24 h) → `RiskLevel.elevated` (**Naranja**).
   - Si supera umbrales de lluvia prevista, probabilidad alta o viento fuerte sostenido (`>= 45 km/h`) → `RiskLevel.caution` (**Amarillo**). *(El viento fuerte por sí solo no activa el nivel naranja de riesgo de inundación.)*
   - Caso contrario → `RiskLevel.normal` (**Verde**).
5. **Presentación y prevención**: `HomeScreen`, `ForecastScreen` y `AlertsScreen` muestran tarjetas meteorológicas, pronóstico por hora/día, indicador explicable con sus factores y recomendaciones preventivas contextuales.

## 3. Separación por capas

| Capa | Carpeta | Responsabilidad |
| --- | --- | --- |
| Modelos | `mobile/lib/models/` | Estructuras inmutables y deserialización JSON segura |
| Servicios | `mobile/lib/services/` | Consumo HTTP Open-Meteo, GPS y referencias oficiales |
| Utilidades / Dominio | `mobile/lib/utils/` | Reglas de riesgo, códigos WMO, localidades y prevención |
| Widgets | `mobile/lib/widgets/` | Componentes reutilizables de UI (`WeatherCard`, `ForecastCard`, `RiskIndicator`, selector) |
| Pantallas | `mobile/lib/screens/` | Flujos de usuario (`Inicio`, `Pronóstico`, `Alertas y Prevención`) |
| Pruebas | `mobile/test/` | Pruebas unitarias con `MockClient` y casos límite |

## 4. Evolución futura post-hackathon

Cuando el proyecto escale más allá del MVP:
- Incorporar un backend ligero (**Python/FastAPI**) para centralizar ingesta oficial (boletines INAMHI/SNGR), calibración de umbrales con históricos hidrológicos y alertas push.
- Agregar mapa interactivo (`flutter_map` / OpenStreetMap) con capas de susceptibilidad a inundaciones y reportes comunitarios (HU07, HU08, HU10).
