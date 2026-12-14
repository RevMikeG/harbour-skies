<h1 align="center">Skies</h1>

<p align="center"><strong>A native weather app for Sailfish OS.</strong></p>
<p align="center">Your weather, wherever life takes you.</p>

<p align="center">
  <a href="https://github.com/RevMikeG/harbour-skies/releases"><img alt="Latest GitHub release" src="https://img.shields.io/github/v/release/RevMikeG/harbour-skies?filter=v*"></a>
  <img alt="Platform: Sailfish OS" src="https://img.shields.io/badge/platform-Sailfish%20OS-1676a5">
  <a href="LICENSE"><img alt="MIT licence" src="https://img.shields.io/badge/licence-MIT-blue"></a>
</p>

Skies brings detailed weather forecasts, official UK severe weather warnings and interactive weather maps together in one application, designed specifically for Sailfish OS. Its native Silica interface follows your phone's ambience, with no advertising, analytics or Skies account required.

Choose official Met Office forecasts or use Open-Meteo without an API key. Keep track of the places that matter to you, see how the weather is expected to change throughout the day, and explore observed rainfall radar.

> **Skies 1.4.1** brings predicted precipitation maps from DWD, improved location navigation, a refreshed forecast layout and native interface refinements, and more reliable access to saved credentials. See [GitHub releases](https://github.com/RevMikeG/harbour-skies/releases) for available downloads and [release notes](docs/releases/1.4.1.md) for details.

## Screenshots

<p align="center">
  <img src="https://github.com/RevMikeG/harbour-skies/blob/main/docs/screenshots/forecast%20(2).png" width="245" alt="Skies forecast overview showing current conditions, hourly temperatures, precipitation probabilities and amounts, and a temperature graph.">
  <img src="https://github.com/RevMikeG/harbour-skies/blob/main/docs/screenshots/daily-forcast%20(3).png" width="245" alt="Seven-day forecast with weather symbols, minimum and maximum temperatures, precipitation probabilities, and detailed weather readings.">
  <img src="https://github.com/RevMikeG/harbour-skies/blob/main/docs/screenshots/weather-map%20(2).png" width="245" alt="Interactive weather map showing observed rainfall radar over Scotland and northern England, with playback controls, zoom and radar intensity legend.">
</p>

<p align="center"><em>Forecast overview · Seven-day forecast · Animated rainfall radar</em></p>

## Features

### Weather at a glance

- Current forecast conditions, feels-like temperature and up to seven days of forecasts.
- Scrollable hourly forecasts with precipitation probability, expected precipitation in millimetres, wind speed and compass direction.
- Temperature and precipitation graphs with labelled axes and tap-to-inspect forecast values.
- Seven-day wind summaries: Met Office midday wind, or Open-Meteo maximum wind and dominant direction. Daily detail includes wind gusts and individual hourly wind readings.
- Sunrise and sunset times, including locally calculated times for Met Office forecasts.
- Configurable Celsius/Fahrenheit, wind speed and distance units.
- Native Sailfish active cover with a quick refresh action, high/low temperatures and the next measurable precipitation when available.
- Distinct weather symbols, wind compass and UV indicator (when UV data is available).

### Your favourite places

- Find towns and villages by name, search UK postcodes or use your phone's location.
- Save up to 20 locations and swipe between them across the forecast heading, indicators or current conditions. Tap the location heading to manage saved places.
- Optional GPS locality naming, with explicit consent before contacting BigDataCloud.
- Automatically refresh forecasts and retain the last retrieved forecast for offline viewing, for up to 24 hours.
- Forecast times follow the provider's time convention. Configurable local timezones for Met Office hourly and solar times, including daylight saving; daily Met Office periods remain in UTC.

### Official UK weather warnings

- Official yellow, amber and red warnings from the Met Office National Severe Weather Warnings Service.
- Location-specific alerts based on the official geographical warning boundaries.
- Warning details, validity periods, expected impacts and official advice.
- Optional native notifications for the selected location or all saved places, with configurable severity and duplicate suppression.

Notifications require Skies to remain running. Checks continue on a best-effort basis while the app is minimised, but delivery while suspended or closed is not guaranteed. Always consult [official Met Office warnings](https://weather.metoffice.gov.uk/warnings-and-advice/uk-warnings) for safety-critical decisions.

### Explore the weather

- Interactive OpenStreetMap weather map with panning, zooming and saved location markers.
- Optional historical rainfall radar from RainViewer, with a timeline, playback and coverage mask.
- Up to two hours of observed radar history, subject to service availability.
- From 1.3.1: optional hourly predicted precipitation maps from DWD ICON-EU, up to 24 hours ahead within European model coverage, subject to availability.
- From 1.3.1: smooth forecast transitions retain the previous loaded image at the same map extent until the next is ready, with the actual displayed forecast time shown.
- Overlay official UK severe weather warning boundaries.

Historical radar shows observed precipitation; DWD maps show predicted hourly precipitation accumulation, not live radar. Both layers are optional.

## Getting started

**Skies 1.2.0** introduced automatic international weather model selection, optional per-location model overrides, a configurable UK warnings banner and a shorter main pulley menu.

Skies targets Sailfish OS 5.x. Packages target aarch64, armv7hl and i486. Physical device testing has focused on aarch64. Check [GitHub Releases](https://github.com/RevMikeG/harbour-skies/releases) for downloadable RPMs when they become available. Developers can also [build from source](docs/BUILDING.md).

Once an RPM is available, download it to your Sailfish device and open it from the file manager to install. You may need to allow installation of third-party applications in your device settings.

### Choose your weather provider

| | Open-Meteo | Met Office DataHub |
|---|---|---|
| API key | Not required for non-commercial use | Your own Global Spot key |
| Forecasts | Model-based weather forecasts | Official Met Office spot forecasts |
| Hourly and daily forecasts | Yes | Yes |
| UK weather warnings | Separate NSWWS subscription | Separate NSWWS subscription |

**Open-Meteo:** works by default without registration. Automatic (recommended) selects suitable models for the selected coordinates; choose an individual model in Settings for each saved location. Individual models can have limited coverage or missing variables. Model choices are stored separately for each place, and cached forecasts are isolated by model. Existing locations migrate to Automatic.

**Met Office:** create an account at [Met Office Weather DataHub](https://datahub.metoffice.gov.uk/), subscribe to the Global Spot Free Plan and obtain your API key. In Skies, open **Settings**, select **Met Office DataHub**, enter your key and save. Each refresh uses two Global Spot requests.

### Enable UK weather warnings

Subscribe separately to the [National Severe Weather Warnings Service](https://datahub.metoffice.gov.uk/pricing/warnings) free plan. In Skies, open **UK weather warnings → Warning settings**, enable warnings, enter your NSWWS API key and save. Enable notifications there if desired. The Show warnings banner switch is independent of notifications and warning polling; the warnings page remains accessible from the forecast pulley. For new users the banner is initially hidden until warnings are enabled.

Warnings work with either forecast provider. Keep both API keys private and never include them in a bug report.

### Enable the weather map and radar

Open **Weather map** and select **Layers**. Enable rainfall radar to view recent observed precipitation. From 1.3.1, enable predicted precipitation separately to explore DWD forecasts. Use the timeline or **Play** to animate the available frames. The map itself works without a Met Office subscription.

## Optional native Events weather integration

[Skies Events Integration 1.0.0](https://github.com/RevMikeG/harbour-skies/releases/tag/events-v1.0.0) — available now — adds Skies (Open-Meteo) as a provider for the native Sailfish Weather app and Events view, on compatible Sailfish versions. It uses automatic international model selection and requires no Met Office API key or standalone Skies installation.

This is a separate manual system add-on requiring developer mode, not part of the Harbour-validated RPM. It leaves Lipstick and existing system QML untouched, includes backup and uninstall scripts, and uses the native Weather app's selected location. Automatic GPS tracking is not included. Tested on Sailfish OS 5.2.0.22; compatibility with other versions is not established. Download the separate `skies-events-weather-1.0.0.zip` from the [Events Integration release](https://github.com/RevMikeG/harbour-skies/releases/tag/events-v1.0.0), extract it, and follow the [installation and compatibility guide](extras/events-weather/README.md). After installation and reboot, select **Skies (Open-Meteo)** under **Settings → Apps → Weather**. The add-on can be used independently of the main Skies app.

## Privacy

Read the [full privacy notice](docs/PRIVACY.md) for local storage, permissions and provider requests.

Skies has no advertising or analytics and does not require a Skies account. Forecast requests go directly to the selected provider. Place searches use Open-Meteo/GeoNames or Postcodes.io; map requests use OpenStreetMap and, if enabled, RainViewer or (from 1.3.1) DWD ICON-EU. These services receive the search terms, coordinates or map tiles necessary to fulfil requests. Warning boundaries are downloaded and matched to saved locations on your device.

Optional GPS place naming sends the current device coordinates, rounded to four decimals, directly to BigDataCloud when enabled for a GPS fix; there is no background reverse geocoding. Saved locations and cached forecasts are stored locally. Sailfish Secrets stores API credentials and supports migration from the older private local database. Older database copies or backups may contain earlier keys.

## Languages

English is the default. German localisation includes weather descriptions, settings, map controls and warning status messages. Some dynamic or provider-supplied text may remain in English. See [translation instructions](docs/TRANSLATING.md).

[1.3.0 precipitation feature notes (included in 1.3.1)](docs/releases/1.3.0.md) · [1.2.0 release notes](docs/releases/1.2.0.md) · [1.1.0 release notes](docs/releases/1.1.0.md) · [1.0.0 release notes](docs/releases/1.0.0.md) · [0.9.1 release notes](docs/releases/0.9.1.md) · [0.9.0 release notes](docs/releases/0.9.0.md)

## Support and development

Found a bug or have a suggestion? Please [open an issue](https://github.com/RevMikeG/harbour-skies/issues) with your Sailfish OS version, device model and Skies version. Do not include API keys or personal location information in logs or screenshots.

For developers, see the [build instructions](docs/BUILDING.md), [development conventions](AGENTS.md), [architecture and reviewer guide](docs/review-and-architecture-hints.md), [changelog](CHANGELOG.md) and [release checklist](docs/RELEASE-CHECKLIST.md).

### Verification of the 1.4.1 development series

The maintainer reports successful native interface testing, 13/13 normal-operation credential regression checks and 16/16 technical-quality device checks on aarch64. The maintainer reports successful final 1.4.1-4 builds and validation for all three architectures and operation on his Jolla. Actual failed-authentication recovery, clean-device dependency checks and independent code review remain unverified. See [development state](docs/STATE.md) and [technical audit](docs/TECHNICAL-AUDIT.md). The public release assets and version-specific validation records remain separate.

## Data sources and acknowledgements

See the [data source and licensing review](docs/DATA-SOURCES.md) for details and provider terms. DataHub access is subject to account eligibility and subscription terms; users must supply their own eligible DataHub subscriptions and API keys.

- **Powered by Met Office data** — [Met Office Weather DataHub](https://datahub.metoffice.gov.uk/) for official forecasts and UK severe weather warnings, subject to its subscription terms.
- [Open-Meteo](https://open-meteo.com/) — model-based forecasts and location search; data subject to applicable provider licences and [terms](https://open-meteo.com/en/terms).
- [GeoNames](https://www.geonames.org/) and [Postcodes.io](https://postcodes.io/) — location and UK postcode search.
- [BigDataCloud](https://www.bigdatacloud.com/geocoding-apis/free-reverse-geocode-to-city-api) — optional current-device locality lookup, subject to its fair use policy.
- Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
- Weather data by [RainViewer](https://www.rainviewer.com/) — optional observed radar, subject to its [API terms](https://www.rainviewer.com/api.html).
- [Deutscher Wetterdienst (DWD)](https://www.dwd.de/) — optional ICON-EU predicted precipitation maps from 1.3.1, recoloured by Skies.

Skies is an independent application and is not affiliated with the Met Office, BBC, Jolla or the data providers. Forecasts are estimates, not guarantees of actual conditions.

## Licence

Skies is developed by **Mike Green** and distributed under the [MIT licence](LICENSE). The launcher artwork uses Jolla template geometry and is licensed under CC BY 3.0; see [icon design and credits](docs/ICON-DESIGN.md). The optional Events backend is BSD-3-Clause, with its own retained copyright notices. Third-party weather and map data remain subject to their own licences and terms.

<p align="center"><strong>Made for Sailfish OS.</strong></p>
