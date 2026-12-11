# Skies privacy notice

Last updated: 11 December 2026 · Version 1.2.0 (development)

Skies is an independent Sailfish OS weather application maintained by Mike Green. It has no Skies account, advertising, analytics SDK or developer-operated weather proxy. It communicates directly with the services needed for the features you choose.

## Information used on your device

Saved place names and coordinates, your chosen units and timezones, forecast cache, map tile cache, alert history and notification preferences are retained in application storage. Forecast cache entries may remain in storage after their 24-hour display window. Weather keys are held in system-managed Sailfish Secrets; older versions stored keys in the private application database. Migration clears the stored legacy value after successful secure storage, but old backups or storage remnants may still contain it. Rotate keys through DataHub if necessary.

Location permission enables an explicitly requested GPS fix. Skies does not continuously track GPS in the background. Saved points are used to check warning boundaries locally. Native notifications may display place names and warning information on the lock screen depending on operating-system settings.

## Direct network requests

| Service | Information transmitted | Purpose |
|---|---|---|
| Open-Meteo | Forecast coordinates; town search text | Forecast and geocoding |
| Met Office DataHub | Your own API key and forecast coordinates for Global Spot; separate warning key for NSWWS | Forecasts and UK warnings |
| Postcodes.io | UK postcode | Location lookup |
| BigDataCloud | Current GPS coordinates rounded to four decimal places, only when optional place naming is enabled for a fix | Nearby locality name |
| OpenStreetMap tile service | Map tile coordinates | Base map |
| Met Office Map Images (optional) | Map Images API key, order and forecast file identifiers | Regional forecast images |
| RainViewer (optional) | Radar frame and tile coordinates | Observed radar |

All these services may also receive your IP address and ordinary network metadata. Their own privacy policies, retention and terms apply. Skies does not control their logging. Links to provider information are in [Data sources](DATA-SOURCES.md). Opening external links invokes the browser; GitHub handles issues and downloads independently of Skies.

## Your choices

Disable optional warnings, notifications and radar in the app; decline location permission or use manual search. Remove unwanted saved locations from Locations. Change or revoke API keys in DataHub. Application data and the Sailfish Secrets entries have separate lifecycles: use device storage controls and revoke credentials at the provider if you are retiring the app. Uninstallation alone is not a verified secure-erasure procedure.

Do not include API keys, precise coordinates, home locations or unredacted logs in public issue reports. For privacy questions, contact the maintainer via [GitHub](https://github.com/RevMikeG). Please do not post sensitive information in an issue.

Skies is not an emergency warning system. Notifications are best effort while running; there is no closed-app delivery guarantee.

The separate Map Images credential is stored using Sailfish Secrets. The app retrieves only subscribed orders and selected images over HTTPS. Redirected image requests never carry the API key. PNG files are kept in a bounded temporary session cache; the local request counter and a non-secret key reference may persist. Signed download URLs and authenticated response metadata are not persisted.
