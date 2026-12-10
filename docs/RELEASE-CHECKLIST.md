# Skies release gates

- [ ] Build and device-test 0.6.0 on Sailfish OS 5.1+; confirm Secrets permission and successful migration of both keys, including restart and device lock.
- [ ] Run `sfdk check -s harbour RPMS/harbour-skies-0.6.0-1.aarch64.rpm` (adjust path if needed). Check other architectures before release.
- [ ] Verify required permissions Internet, Location, Secrets; no daemon or wake locks.
- [ ] Verify Met Office local hourly/solar display across DST, UTC daily periods, unknown locations and manual timezone entry.
- [ ] Verify cached forecasts, notifications, radar, and existing settings.
- [ ] Confirm RainViewer permission for public app distribution; current opt-in is for personal/small community testing. Do not enable public radar distribution without resolving this.
- [ ] Review Met Office subscription terms and attribution (“Powered by Met Office data”), Open-Meteo CC BY 4.0 / model-specific terms, GeoNames, Postcodes.io and OSM tile policy. App MIT license does not license third-party data.
- [ ] Verify launcher artwork using Harbour validator, app screenshots and packaging.
- [ ] Rotate migrated API keys if concerned about historical SQLite traces/backups. New keys must never be committed or logged.

References: https://docs.sailfishos.org/Develop/Apps/Harbour/Allowed_APIs/ ; https://docs.sailfishos.org/Develop/Apps/Harbour/Allowed_Permissions/ ; https://datahub.metoffice.gov.uk/support/faqs ; https://www.rainviewer.com/api.html ; https://operations.osmfoundation.org/policies/tiles/ .
