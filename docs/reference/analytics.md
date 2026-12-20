# Google Analytics

The site reports to GA4 when `GA_MEASUREMENT_ID` is set in the server's
environment (off when empty, and always off on localhost). The id reaches the browser
through `Layouts.analytics_meta/1` in the `desktop`, `surface` and `showcase`
layouts. Error pages (404, 410, 500) load none of the bundles, so `ErrorHTML`
writes the tag into each one and reports `page_error` with its `status`.

- **Page views:** GA4's enhanced measurement, "page changes based on browser
  history events". LiveView navigates with `pushState`, so there is no code for
  it here. That setting must stay on.
- **Everything else:** `RetroHexChatWeb.Analytics.track/4` from the server,
  received by `assets/js/lib/analytics/google_analytics.js`.

To report something new, add its name to `@events` and call `track/4` where the
fact happens. A parameter only appears in GA reports once it is registered as a
custom dimension in the property. Use `across_navigation: true` when the browser
is about to leave the page, as a form POST or a redirect would drop the hit.

A command is reported by name alone: its arguments can hold a password.

| Stage | Events | Parameters |
|---|---|---|
| Visitor | `channel_watch`, `signup_prompt` | `channel`; `feature` |
| Sign-up | `signup_start`, `signup_error`, `sign_up` | `reason`; `method` |
| Login | `login_start`, `login`, `logout` | `method` |
| Chat | `channel_view`, `channel_join`, `pm_open`, `message_send`, `command_use` | `channel`, `mode`, `private`, `command` |
| Play | `game_start`, `game_end`, `arcade_start` | `game`, `seconds` |
| Together | `call_join`, `space_enter`, `p2p_start`, `share` | `channel`, `space`, `role`, `content_type` |
| Desktop | `window_open`, `tool_open` | `window`, `tool` |

Who is visiting travels as the `user_id` (the account id) and the `member` user
property, set by `Analytics.identify/2`.

## Reading it back

`make analytics.report` writes `reports/analytics/<UTC stamp>.{md,json}`:
visitors and engagement by day, screen sizes, channels, sources, countries,
devices, landing pages and pages, the sign-up funnel (in all and by channel)
and feature use, with the breakdown by each event's parameter. It reads with
the Search Console's service account (`GOOGLE_SERVICE_ACCOUNT_FILE`), an Editor
of the property named by `GA_PROPERTY_ID`, both in `.env`.

Crawler fleets that run a real browser fire every event a person does, so the
report counts them apart: the fingerprints (screen size, and country where the
size is also a common real one) are `AUTOMATED` in
`scripts/analytics/definitions.py`, and a screen size and country with many
sessions and almost no time is listed as a suspect to add there. GA itself
stays unfiltered.

A new parameter in a `track/4` call is registered with `make analytics.setup
APPLY=1`; `scripts/tests/test_analytics.py` fails until
`scripts/analytics/definitions.py` lists it. GA fills a parameter only from
the day it is registered.
