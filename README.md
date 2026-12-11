<h1 align="center">Skies</h1>

<p align="center"><strong>A native weather app for Sailfish OS.</strong></p>
<p align="center">Your weather, wherever life takes you.</p>

<p align="center">
  <a href="https://github.com/RevMikeG/harbour-skies/releases"><img alt="Development status: beta preparation" src="https://img.shields.io/badge/status-beta-orange"></a>
  <img alt="Platform: Sailfish OS" src="https://img.shields.io/badge/platform-Sailfish%20OS-1676a5">
  <a href="LICENSE"><img alt="MIT licence" src="https://img.shields.io/badge/licence-MIT-blue"></a>
</p>

Skies brings detailed weather forecasts, official UK severe weather warnings and interactive weather maps together in one application, designed specifically for Sailfish OS. Its native Silica interface follows your phone's ambience, with no advertising, analytics or Skies account required.

Choose official Met Office forecasts or use Open-Meteo without an API key. Keep track of the places that matter to you, see how the weather is expected to change throughout the day, and explore observed rainfall radar.

## Screenshots

<p align="center">
  <img src="docs/screenshots/forecast.png" width="245" alt="Skies forecast overview showing current conditions, hourly temperatures, precipitation probabilities and amounts, and a temperature graph.">
  <img src="docs/screenshots/daily-forecast.png" width="245" alt="Seven-day forecast with weather symbols, minimum and maximum temperatures, precipitation probabilities, and detailed weather readings.">
  <img src="docs/screenshots/weather-map.png" width="245" alt="Interactive weather map showing observed rainfall radar over Scotland and northern England, with playback controls, zoom and radar intensity legend.">
</p>

<p align="center"><em>Forecast overview · Seven-day forecast · Animated rainfall radar</em></p>

## Features

### Weather at a glance

- Current forecast conditions, feels-like temperature and up to seven days of forecasts.
- Scrollable hourly forecasts with precipitation probability and expected precipitation in millimetres.
- Temperature and precipitation graphs with labelled axes and tap-to-inspect forecast values.
- Detailed daily forecasts, wind direction, wind speed, gusts, humidity, pressure, visibility and UV index where supplied.
- Sunrise and sunset times, including locally calculated times for Met Office forecasts.
- Configurable Celsius/Fahrenheit, wind speed and distance units.
- Native Sailfish active cover with a quick refresh action, high/low temperatures and the next measurable precipitation when available.
- Distinct weather symbols, wind compass and UV indicator (when UV data is available).

### Your favourite places

- Find towns and villages by name, search UK postcodes or use your phone's location.
- Save up to 20 locations and switch between them using buttons or a swipe across the forecast heading.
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
- Overlay official UK severe weather warning boundaries.

Radar is an experimental, opt-in feature intended for personal and small-scale community testing. It shows observations, not predicted rainfall. Wider distribution permission remains under review.

## Getting started

**Skies 0.9.0 Beta 1 has passed device testing and Harbour validation on aarch64.** Beta 2 (0.9.1) addresses weather icon restoration after minimising and updates the launcher artwork; testing is pending. Submitted to Harpoon and Jolla Store; approval status not independently confirmed.

Development targets Sailfish OS 5.x. aarch64 is device-tested; armv7hl and i486 builds are planned for validation. Check [GitHub Releases](https://github.com/RevMikeG/harbour-skies/releases) for downloadable RPMs when they become available. Developers can also [build from source](docs/BUILDING.md).

Once an RPM is available, download it to your Sailfish device and open it from the file manager to install. You may need to allow installation of third-party applications in your device settings.

### Choose your weather provider

| | Open-Meteo | Met Office DataHub |
|---|---|---|
| API key | Not required for non-commercial use | Your own Global Spot key |
| Forecasts | Model-based weather forecasts | Official Met Office spot forecasts |
| Hourly and daily forecasts | Yes | Yes |
| UK weather warnings | Separate NSWWS subscription | Separate NSWWS subscription |

**Open-Meteo:** works by default without registration.

**Met Office:** create an account at [Met Office Weather DataHub](https://datahub.metoffice.gov.uk/), subscribe to the Global Spot Free Plan and obtain your API key. In Skies, open **Settings**, select **Met Office DataHub**, enter your key and save. Each refresh uses two Global Spot requests.

### Enable UK weather warnings

Subscribe separately to the [National Severe Weather Warnings Service](https://datahub.metoffice.gov.uk/pricing/warnings) free plan. In Skies, open **UK weather warnings → Warning settings**, enable warnings, enter your NSWWS API key and save. Enable notifications there if desired.

Warnings work with either forecast provider. Keep both API keys private and never include them in a bug report.

### Enable the weather map and radar

Open **Weather map** and select **Layers**. Enable rainfall radar to view recent observed precipitation, and use the timeline or **Play** to animate the available frames. The map itself works without a Met Office subscription.

## Privacy

Read the [full privacy notice](docs/PRIVACY.md) for local storage, permissions and provider requests.

Skies has no advertising or analytics and does not require a Skies account. Forecast requests go directly to the selected provider. Place searches use Open-Meteo/GeoNames or Postcodes.io; map requests use OpenStreetMap and, if enabled, RainViewer. These services receive the search terms, coordinates or map tiles necessary to fulfil requests. Warning boundaries are downloaded and matched to saved locations on your device.

Optional GPS place naming sends the current device coordinates, rounded to four decimals, directly to BigDataCloud when enabled for a GPS fix; there is no background reverse geocoding. Saved locations and cached forecasts are stored locally. Sailfish Secrets stores API credentials and supports migration from the older private local database. Older database copies or backups may contain earlier keys.

## Languages

English is the default. German localisation includes weather descriptions, settings, map controls and warning status messages. Some dynamic or provider-supplied text may remain in English. See [translation instructions](docs/TRANSLATING.md).

[Beta 2 release notes](docs/releases/0.9.1.md) · [Beta 1 release notes](docs/releases/0.9.0.md)

## Support and development

Found a bug or have a suggestion? Please [open an issue](https://github.com/RevMikeG/harbour-skies/issues) with your Sailfish OS version, device model and Skies version. Do not include API keys or personal location information in logs or screenshots.

For developers, see the [build instructions](docs/BUILDING.md), [changelog](CHANGELOG.md) and [release checklist](docs/RELEASE-CHECKLIST.md).

## Data sources and acknowledgements

See the [data source and licensing review](docs/DATA-SOURCES.md) for details and outstanding permissions. DataHub access is subject to account eligibility and subscription terms; the distributed user-key arrangement is awaiting clarification.

- **Powered by Met Office data** — [Met Office Weather DataHub](https://datahub.metoffice.gov.uk/) for official forecasts and UK severe weather warnings, subject to its subscription terms.
- [Open-Meteo](https://open-meteo.com/) — model-based forecasts and location search; data subject to applicable provider licences and [terms](https://open-meteo.com/en/terms).
- [GeoNames](https://www.geonames.org/) and [Postcodes.io](https://postcodes.io/) — location and UK postcode search.
- [BigDataCloud](https://www.bigdatacloud.com/geocoding-apis/free-reverse-geocode-to-city-api) — optional current-device locality lookup, subject to its fair use policy.
- Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
- Weather data by [RainViewer](https://www.rainviewer.com/) — optional observed radar, subject to its [API terms](https://www.rainviewer.com/api.html).

Skies is an independent application and is not affiliated with the Met Office, BBC, Jolla or the data providers. Forecasts are estimates, not guarantees of actual conditions.

## Licence

Skies is developed by **Mike Green** and distributed under the [MIT licence](LICENSE). The launcher artwork uses Jolla template geometry and is licensed under CC BY 3.0; see [icon design and credits](docs/ICON-DESIGN.md). Third-party weather and map data remain subject to their own licences and terms.

<p align="center"><strong>Made for Sailfish OS.</strong></p>
