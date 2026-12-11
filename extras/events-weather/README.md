# Skies Events Integration 1.0.0

An optional, independent weather backend for the native Sailfish OS Events view and Weather app. Based on the maintainer's working device backend, adapted from Sailfish Weather. Open-Meteo automatically selects suitable models for the requested coordinates. No Met Office API key or standalone Skies RPM is needed. Provider icons use Sailfish's native Open-Meteo theme assets.

## Compatibility

Requires Sailfish Weather's dynamically discovered backend API and installed helpers BackendUtils.js, GeoNames.js and WeatherTypeDescriptions.js. The maintainer reports successful device testing of the revised automatic-model integration on the Jolla used for development (Sailfish OS 5.2.0.22). Broader OS and device compatibility is not established. Older releases may not support this API. The installer checks prerequisites, not full OS compatibility. If the stock Weather app already offers a suitable Open-Meteo provider, this add-on is optional.

This is a separate manual system add-on, not part of the Harbour-validated Skies RPM. It needs developer mode/root to install. It adds only SkiesBackend.qml to the native backend directory; it does not patch Lipstick, WeatherBanner, existing system QML, or the kernel. No background GPS checks, per-location model override, UK warnings or standalone Skies settings integration are included.

## Install

Download the separate Events integration ZIP from [GitHub Releases](https://github.com/RevMikeG/harbour-skies/releases) when available, or obtain this directory from the repository. Extract this directory (all files together) onto the Jolla, e.g. Downloads/skies-events-weather. Review the scripts before running them. In Terminal:

    cd ~/Downloads/skies-events-weather
    devel-su sh install.sh
    devel-su reboot

Open Settings → Apps → Weather and choose **Skies (Open-Meteo)**. Open the native Weather app and search for/select a saved location if needed. The Events view uses that location. Existing locations for provider ID skies_open_meteo remain compatible; locations belonging to other providers may need to be added again. No provider settings are changed by the installer itself. Refresh to retrieve new automatic-model forecasts.

## Uninstall or restore

If this was a new installation, first switch to a different working Weather provider in system settings. If upgrading an existing custom Skies backend, uninstall restores that backend and its provider ID.

    cd ~/Downloads/skies-events-weather
    devel-su sh uninstall.sh
    devel-su reboot

The installer preserves any pre-existing manually installed SkiesBackend.qml in /var/lib/skies-events-weather (root-only). Uninstall restores that file or removes the newly installed backend; it refuses to overwrite or remove a backend that changed after installation or belongs to an RPM. The original backup is retained across managed upgrades. If interrupted or files have changed, inspect the backup before doing manual recovery; do not delete it blindly. Sailfish updates may overwrite/remove custom files or change the backend API; check compatibility after upgrades. Saved weather locations are not deleted.

## Privacy, data and licences

Weather coordinates are sent to Open-Meteo; town searches use Open-Meteo geocoding/GeoNames, and native reverse searches use the system GeoNames helper. No Skies account, advertising or extra location-tracking service. Requests follow the native Weather app's scheduling. Open-Meteo's free API is subject to non-commercial use and usage limits; see https://open-meteo.com/en/terms and https://open-meteo.com/en/docs. Data via Open-Meteo (CC BY 4.0); UKMO data CC BY-SA 4.0 where included. Automatic may blend multiple sources. Native daily parsing retains the original system-backend numeric fallbacks for unavailable optional fields; use the standalone app for explicit missing-value display.

Backend: BSD-3-Clause, copyright notices and full terms in SkiesBackend.qml; original project https://github.com/sailfishos/sailfish-weather. Installer scripts: MIT (repository LICENSE). Independent project, not endorsed by Jolla or Open-Meteo.

## Recommended checks on other devices

- Install over an existing working custom backend, reboot, confirm provider/locations still present.
- Verify UK and international current/hourly/daily forecasts, search and Events view.
- Confirm no additional GPS activity and no Met Office API usage.
- Uninstall, reboot and verify the original backend was restored.
- Test installation and removal on a compatible device without the add-on if available.
