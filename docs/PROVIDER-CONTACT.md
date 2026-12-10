# Provider correspondence drafts

These are drafts for the maintainer to send; no correspondence has been sent.

## RainViewer

Subject: Permission to use RainViewer in an open-source Sailfish OS weather app

Hello RainViewer team,

I am developing Skies, a free, open-source native weather application for Sailfish OS. I would like to distribute it through GitHub and the small Sailfish community app stores, including Jolla Harbour, OpenRepos and Harpoon.

The app optionally displays historical rainfall radar using your public Weather Maps API. It contacts your service directly from each device, identifies itself with an app-specific user-agent, caches tiles, limits requests and displays linked RainViewer attribution. Radar is opt-in, with no bulk downloads, server-side redistribution, advertising or subscription fee.

Could you confirm whether this form of public distribution is covered by your small-community usage terms? Are there any preferred aggregate or per-client request limits, caching requirements, attribution requirements or other conditions that you would like us to follow?

I am happy to adjust the implementation or disable the radar layer if necessary.

Many thanks,
Mike Green
Skies maintainer

## Met Office Weather DataHub

Subject: Clarification of user-supplied DataHub keys in an open-source weather client

Hello Weather DataHub team,

I am developing Skies, a free, open-source Sailfish OS weather application. It supports Global Spot forecasts and the National Severe Weather Warnings Service. Each eligible user registers directly with DataHub, chooses their own subscriptions and enters their own API keys on their phone. Keys are stored using Sailfish Secrets and sent directly to DataHub over HTTPS; I do not receive them, host a proxy or distribute shared credentials.

The app credits the Met Office, labels forecast estimates, offers location-specific warning display and preserves official warning text. It is independent and does not imply endorsement.

Could you confirm whether a publicly distributed client using this bring-your-own-key arrangement is permitted, in particular under clauses 1.8–1.9 and 2.9.10 of the current DataHub terms? Is any separate registration, approval, specific attribution placement or warning display requirement applicable?

Many thanks,
Mike Green
Skies maintainer
