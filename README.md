# Skies

Native weather for Sailfish OS. Initial development alpha using Met Office UKMO Seamless model forecasts via Open-Meteo. Independent, not affiliated with the Met Office or BBC. Forecast coordinates are sent to Open-Meteo. No API key is required for non-commercial use.

## Build
GitHub Actions builds aarch64 RPMs with the Sailfish platform SDK. The initial location is Kildwick. The forecast is model-derived, not a live observation or the official processed Met Office forecast.

Launcher artwork: original simple sun/cloud motif, transparent canvas, two diagonally opposite rounded corners. Generated at 86, 108, 128 and 172 pixels. Run `bash scripts/render-icons.sh` before building locally (requires librsvg2-bin or equivalent rsvg-convert).
Device testing and Harbour validation pending. Forecast data attribution: Met Office via Open-Meteo, CC BY-SA 4.0. See in-app About.
