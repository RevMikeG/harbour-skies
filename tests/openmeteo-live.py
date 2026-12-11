#!/usr/bin/env python3
"""Optional live Open-Meteo smoke test; no keys or personal coordinates needed."""
import json
import urllib.parse
import urllib.request
cases = [
    ("Kildwick automatic", 53.91, -1.99, "best_match"),
    ("Kildwick UKMO", 53.91, -1.99, "ukmo_seamless"),
    ("Hamburg automatic", 53.55, 10.0, "best_match"),
    ("Hamburg ICON", 53.55, 10.0, "icon_seamless"),
    ("New York GFS", 40.71, -74.0, "gfs_seamless"),
    ("Toronto GEM", 43.65, -79.38, "gem_seamless"),
    ("Paris Météo-France", 48.86, 2.35, "meteofrance_seamless"),
    ("Tokyo JMA", 35.68, 139.69, "jma_seamless"),
    ("Sydney automatic", -33.87, 151.21, "best_match"),
    ("Sydney ECMWF", -33.87, 151.21, "ecmwf_ifs"),
]
failed = []
for name, lat, lon, model in cases:
    params = dict(latitude=lat, longitude=lon, models=model, timezone="auto", wind_speed_unit="mph", forecast_days=7,
        current="temperature_2m,apparent_temperature,relative_humidity_2m,is_day,weather_code,pressure_msl,wind_speed_10m,wind_direction_10m,wind_gusts_10m",
        hourly="temperature_2m,apparent_temperature,weather_code,precipitation_probability,precipitation,visibility,wind_speed_10m,wind_direction_10m,wind_gusts_10m,is_day",
        daily="weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,precipitation_probability_max,precipitation_sum,wind_speed_10m_max,wind_direction_10m_dominant,wind_gusts_10m_max")
    try:
        url = "https://api.open-meteo.com/v1/forecast?" + urllib.parse.urlencode(params)
        with urllib.request.urlopen(url, timeout=25) as response:
            data = json.load(response)
        assert not data.get("error"), data
        assert data["current"]["temperature_2m"] is not None, "no current temperature"
        assert any(v is not None for v in data["hourly"]["temperature_2m"]), "no hourly temperature"
        assert any(v is not None for v in data["daily"]["temperature_2m_max"]), "no daily temperature"
        missing = [key for key, vals in data["hourly"].items() if key != "time" and not any(v is not None for v in vals)]
        print(f"PASS {name}: {data['timezone']}; {len(data['daily']['time'])} days; unavailable hourly fields: {missing}", flush=True)
    except Exception as exc:
        failed.append(name)
        print(f"FAIL {name}: {exc}", flush=True)
if failed:
    raise SystemExit("Failed: " + ", ".join(failed))
