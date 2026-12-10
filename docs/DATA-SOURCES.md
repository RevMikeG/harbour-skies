# Data sources, licensing and release review

Reviewed 10 December 2026. This is an engineering compliance review, not a legal opinion or written permission from any provider. The MIT licence covers Skies source code, not third-party data or services.

| Source | Applicable terms / attribution | Release position |
|---|---|---|
| Met Office DataHub Global Spot and NSWWS | [FAQ and attribution](https://datahub.metoffice.gov.uk/support/faqs), [terms](https://www.metoffice.gov.uk/api/assets/file/met-office-weatherdatahub-terms-and-conditionspdf?prefix=assets). Powered by Met Office data. Each eligible user uses their own subscription, no shared key. | Clarify distributed bring-your-own-key client under clauses 1.8–1.9 and 2.9.10, and any restrictions on warning display/translation. API access requires age 18+, acceptance of terms and eligible location. |
| Open-Meteo | [Terms](https://open-meteo.com/en/terms), [pricing](https://open-meteo.com/en/pricing), [UKMO model](https://open-meteo.com/en/docs/ukmo-api). General data CC BY 4.0; UK Met Office model data CC BY-SA 4.0. Free service non-commercial only. | Suitable in principle for free non-commercial use with credits and limits; reassess if monetised or volume grows. |
| GeoNames | [Licence and attribution](https://www.geonames.org/export/). Used through Open-Meteo geocoding. | Credit GeoNames; verify geocoder service terms. |
| Postcodes.io | [Licences](https://postcodes.io/docs/licences/). Includes underlying postcode datasets with their own terms, not just the MIT software licence. | Verify dataset-specific attribution and keep current. |
| BigDataCloud | [Client-side fair use](https://www.bigdatacloud.com/docs/article/fair-use-policy-for-free-client-side-reverse-geocoding-api), [privacy](https://www.bigdatacloud.com/privacy). | Opt-in, real current-device fixes only; no bulk/server/historical arbitrary lookups. |
| OpenStreetMap | [Copyright](https://www.openstreetmap.org/copyright), [tile policy](https://operations.osmfoundation.org/policies/tiles/). © OpenStreetMap contributors. | Identifying user-agent, HTTPS, caching and visible credit implemented; verify actual on-device cache headers/revisits and contactability before public release. No bulk/offline tile downloads. |
| RainViewer | [API terms](https://www.rainviewer.com/api.html), [transition FAQ](https://www.rainviewer.com/api/transition-faq.html). Weather data by RainViewer, linked credit. | Free personal/educational/small community use described. Store-distributed usage and aggregate traffic not explicitly confirmed. Retain opt-in in private development, seek written confirmation or disable for public build. |
| Qt / Sailfish platform | [Harbour approved APIs](https://docs.sailfishos.org/Develop/Apps/Harbour/Allowed_APIs/), [permissions](https://docs.sailfishos.org/Develop/Apps/Harbour/Allowed_Permissions/). System libraries, not vendored. | 0.7.0-1 passed maintainer-reported Harbour validator; rerun on each architecture. |

No provider keys are distributed. Forecast display changes units, normalises weather symbols, and calculates solar times locally where needed. Original warning text is preserved in its supplied language; Skies is not a substitute for the official warning service. Provider terms and limits can change.

## Outstanding correspondence

See [provider permission drafts](PROVIDER-CONTACT.md). No provider permission request has been sent yet. Do not make the repository public or publish a radar-enabled public build until release gates have been reviewed.
