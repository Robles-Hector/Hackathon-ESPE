#!/usr/bin/env python3
"""
Script de verificación en vivo de la integración con Open-Meteo (Sprint 2 y Sprint 4).
Valida consultas reales por coordenadas en localidades ecuatorianas y verifica
la lógica de umbrales del indicador experimental de riesgo.
"""

import json
import sys
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime

LOCATIONS = [
    ("Sangolquí (ESPE)", -0.3145, -78.4426),
    ("Quito", -0.1807, -78.4678),
    ("Guayaquil", -2.1894, -79.8891),
    ("Esmeraldas", 0.9682, -79.6517),
    ("Babahoyo", -1.8022, -79.5344),
]

BASE_URL = "https://api.open-meteo.com/v1/forecast"


def fetch_open_meteo(lat: float, lon: float) -> dict:
    params = urllib.parse.urlencode(
        {
            "latitude": f"{lat:.4f}",
            "longitude": f"{lon:.4f}",
            "current": "temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m,weather_code",
            "hourly": "temperature_2m,precipitation,precipitation_probability,rain,weather_code",
            "daily": "temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,weather_code",
            "forecast_days": "3",
            "timezone": "America/Guayaquil",
        }
    )
    url = f"{BASE_URL}?{params}"
    with urllib.request.urlopen(url, timeout=12) as response:
        if response.status != 200:
            raise RuntimeError(f"HTTP {response.status}")
        return json.loads(response.read().decode("utf-8"))


def evaluate_experimental_risk(data: dict) -> str:
    current = data.get("current") or {}
    hourly = data.get("hourly") or {}
    current_precip = current.get("precipitation")
    if current_precip is None:
        current_precip = current.get("rain")

    times = hourly.get("time") or []
    precips = hourly.get("precipitation") or []
    probs = hourly.get("precipitation_probability") or []

    if current_precip is None or not times:
        return "Sin información suficiente"

    current_time_str = current.get("time", "")
    start_idx = 0
    if current_time_str:
        hour_prefix = current_time_str[:13]
        for idx, ts in enumerate(times):
            if ts[:13] >= hour_prefix:
                start_idx = idx
                break

    next_6_p = [p for p in precips[start_idx : start_idx + 6] if p is not None]
    next_24_p = [p for p in precips[start_idx : start_idx + 24] if p is not None]
    next_6_prob = [p for p in probs[start_idx : start_idx + 6] if p is not None]

    acc_6h = sum(next_6_p)
    acc_24h = sum(next_24_p)
    peak_6h = max(next_6_p) if next_6_p else 0.0
    max_prob_6h = max(next_6_prob) if next_6_prob else 0
    wind = current.get("wind_speed_10m") or 0.0

    if (
        current_precip >= 7.5
        or peak_6h >= 10.0
        or acc_6h >= 20.0
        or acc_24h >= 45.0
        or wind >= 45.0
    ):
        return "Atención elevada (Naranja - experimental)"
    if (
        current_precip >= 0.5
        or acc_6h >= 5.0
        or acc_24h >= 15.0
        or max_prob_6h >= 60
    ):
        return "Precaución (Amarillo - experimental)"
    return "Condiciones normales (Verde - experimental)"


def main() -> int:
    print(f"=== Verificación en vivo Open-Meteo ({datetime.now().isoformat(timespec='seconds')}) ===")
    failures = 0
    for name, lat, lon in LOCATIONS:
        try:
            data = fetch_open_meteo(lat, lon)
            current = data["current"]
            hourly_count = len(data["hourly"]["time"])
            daily_count = len(data["daily"]["time"])
            risk = evaluate_experimental_risk(data)
            assert hourly_count == 72, f"Se esperaban 72 horas, llegaron {hourly_count}"
            assert daily_count == 3, f"Se esperaban 3 días, llegaron {daily_count}"
            print(
                f"[OK] {name:<18} | Temp: {current['temperature_2m']:>5.1f}°C | "
                f"Hum: {current['relative_humidity_2m']:>3}% | "
                f"Lluvia: {current['precipitation']:>4.2f} mm | "
                f"Viento: {current['wind_speed_10m']:>4.1f} km/h | "
                f"Horas: {hourly_count} | Riesgo: {risk}"
            )
        except Exception as exc:
            failures += 1
            print(f"[FAIL] {name}: {exc}")

    print(f"\nResultado final: {len(LOCATIONS) - failures}/{len(LOCATIONS)} localidades validadas correctamente.")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
