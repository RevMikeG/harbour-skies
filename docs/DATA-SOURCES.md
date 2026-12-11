# Data sources, licensing and release review

Reviewed 10 December 2026. This is an engineering compliance review, not a legal opinion or written permission from any provider. The MIT licence covers Skies source code, not third-party data or services.

| Source | Applicable terms / attribution | Release position |
|---|---|---|
| Met Office DataHub Global Spot and NSWWS | [FAQ and attribution](https://datahub.metoffice.gov.uk/support/faqs), [terms](https://www.metoffice.gov.uk/api/assets/file/met-office-weatherdatahub-terms-and-conditionspdf?prefix=assets). Powered by Met Office data. Each eligible user uses their own subscription, no shared key. | Public distribution permission confirmed by the maintainer on 11 December 2026. API access requires age 18+, acceptance of terms and eligible location. |
| Open-Meteo | [Terms](https://open-meteo.com/en/terms), [pricing](https://open-meteo.com/en/pricing), [UKMO model](https://open-meteo.com/en/docs/ukmo-api). General data CC BY 4.0; UK Met Office model data CC BY-SA 4.0. Automatic best_match can blend multiple sources; manual model selection identifies the requested model family, not necessarily each contributing dataset. See [Open-Meteo model credits and coverage](https://open-meteo.com/en/docs). Free service non-commercial only. | Suitable in principle for free non-commercial use with credits and limits; reassess if monetised or volume grows. |
| GeoNames | [Licence and attribution](https://www.geonames.org/export/). Used through Open-Meteo geocoding. | Credit GeoNames; verify geocoder service terms. |
| Postcodes.io | [Licences](https://postcodes.io/docs/licences/). Includes underlying postcode datasets with their own terms, not just the MIT software licence. | Verify dataset-specific attribution and keep current. |
| BigDataCloud | [Client-side fair use](https://www.bigdatacloud.com/docs/article/fair-use-policy-for-free-client-side-reverse-geocoding-api), [privacy](https://www.bigdatacloud.com/privacy). | Opt-in, real current-device fixes only; no bulk/server/historical arbitrary lookups. |
| OpenStreetMap | [Copyright](https://www.openstreetmap.org/copyright), [tile policy](https://operations.osmfoundation.org/policies/tiles/). © OpenStreetMap contributors. | Identifying user-agent, HTTPS, caching and visible credit implemented; verify actual on-device cache headers/revisits and contactability before public release. No bulk/offline tile downloads. |
| RainViewer | [API terms](https://www.rainviewer.com/api.html), [transition FAQ](https://www.rainviewer.com/api/transition-faq.html). Weather data by RainViewer, linked credit. | Public distribution permission confirmed by the maintainer on 11 December 2026. Radar remains optional and rate limited. |
| DWD ICON-EU WMS | [DWD GeoServer](https://maps.dwd.de/geoserver/web/) and [DWD website](https://www.dwd.de/). Credit Deutscher Wetterdienst (DWD) / ICON-EU; identify recolouring by Skies. | Experimental, separately opt-in; direct hosted WMS, no key or proxy. Confirm current reuse terms, projection and cache behaviour before release. |
| Qt / Sailfish platform | [Harbour approved APIs](https://docs.sailfishos.org/Develop/Apps/Harbour/Allowed_APIs/), [permissions](https://docs.sailfishos.org/Develop/Apps/Harbour/Allowed_Permissions/). System libraries, not vendored. | 0.7.0-1 passed maintainer-reported Harbour validator; rerun on each architecture. |

No provider keys are distributed. Forecast display changes units, normalises weather symbols, and calculates solar times locally where needed. Original warning text is preserved in its supplied language; Skies is not a substitute for the official warning service. Provider terms and limits can change.

## Outstanding correspondence

See [provider permission drafts](PROVIDER-CONTACT.md). The maintainer confirmed provider permissions for public distribution on 11 December 2026. Provider terms and usage limits continue to apply.
