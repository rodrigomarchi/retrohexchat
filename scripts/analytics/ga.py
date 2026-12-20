"""GA4 through its Admin and Data APIs, with the Search Console's service account.

    GET/POST analyticsadmin v1beta properties/<id>/customDimensions
    GET/POST analyticsadmin v1beta properties/<id>/customMetrics
    GET/POST analyticsadmin v1beta properties/<id>/keyEvents
    POST     analyticsdata  v1beta properties/<id>:runReport

The account is added to the property as an Editor, which ``setup`` needs to
register dimensions; the report only reads. The client is ``seo.google.Client``
(token, retries); every function here takes it as an argument, so the tests
hand in a fake and the API is never called.
"""

from __future__ import annotations

from datetime import date, datetime, timedelta
from typing import Callable, Protocol

from analytics import definitions as defs

READ_SCOPE = "https://www.googleapis.com/auth/analytics.readonly"
EDIT_SCOPE = "https://www.googleapis.com/auth/analytics.edit"
ADMIN = "https://analyticsadmin.googleapis.com/v1beta"
DATA = "https://analyticsdata.googleapis.com/v1beta"
DEFAULT_DAYS = 28
TOP_ROWS = 25


class Client(Protocol):
    def get(self, url: str) -> dict: ...

    def post(self, url: str, payload: dict) -> dict: ...


# --- Setup --------------------------------------------------------------------


def _list(client: Client, url: str, key: str) -> list[dict]:
    items: list[dict] = []
    token = None
    while True:
        page = client.get(f"{url}?pageSize=200" + (f"&pageToken={token}" if token else ""))
        items += page.get(key, [])
        token = page.get("nextPageToken")
        if not token:
            return items


def read_setup(client: Client, prop: str) -> dict:
    base = f"{ADMIN}/properties/{prop}"
    return {
        "dimensions": _list(client, f"{base}/customDimensions", "customDimensions"),
        "metrics": _list(client, f"{base}/customMetrics", "customMetrics"),
        "key_events": _list(client, f"{base}/keyEvents", "keyEvents"),
    }


def plan_setup(current: dict) -> list[tuple[str, dict]]:
    """``(collection, body)`` for every definition the property lacks.

    A parameter already registered is left alone, whatever its display name:
    GA4 refuses to change a dimension's parameter or scope, and renaming one
    the owner chose is not this script's call.
    """
    dims = {(d["parameterName"], d.get("scope", "EVENT")) for d in current["dimensions"]}
    metrics = {m["parameterName"] for m in current["metrics"]}
    events = {k["eventName"] for k in current["key_events"]}
    plan: list[tuple[str, dict]] = []
    for scope, entries in (("EVENT", defs.EVENT_DIMENSIONS), ("USER", defs.USER_DIMENSIONS)):
        for param, name, description in entries:
            if (param, scope) not in dims:
                plan.append(
                    (
                        "customDimensions",
                        {"parameterName": param, "displayName": name, "description": description, "scope": scope},
                    )
                )
    for param, name, description, unit in defs.EVENT_METRICS:
        if param not in metrics:
            plan.append(
                (
                    "customMetrics",
                    {
                        "parameterName": param,
                        "displayName": name,
                        "description": description,
                        "measurementUnit": unit,
                        "scope": "EVENT",
                    },
                )
            )
    for event in defs.KEY_EVENTS:
        if event not in events:
            plan.append(("keyEvents", {"eventName": event, "countingMethod": "ONCE_PER_EVENT"}))
    return plan


def apply_setup(client: Client, prop: str, plan: list[tuple[str, dict]]) -> None:
    for collection, body in plan:
        client.post(f"{ADMIN}/properties/{prop}/{collection}", body)


def describe(collection: str, body: dict) -> str:
    if collection == "keyEvents":
        return f"key event {body['eventName']}"
    kind = "metric" if collection == "customMetrics" else f"{body['scope'].lower()} dimension"
    return f"{kind} {body['parameterName']} ({body['displayName']})"


# --- Data API -----------------------------------------------------------------


def period(today: date, days: int) -> tuple[date, date]:
    """``days`` whole days ending yesterday: today's numbers are still arriving."""
    end = today - timedelta(days=1)
    return end - timedelta(days=days - 1), end


def _match(field: str, value: str) -> dict:
    return {"filter": {"fieldName": field, "stringFilter": {"matchType": "EXACT", "value": value}}}


def human_filter() -> dict:
    """Every visit that matches none of the automated fingerprints."""
    fingerprints = [_and(*(_match(k, v) for k, v in fp.items())) for fp in defs.AUTOMATED]
    return {"notExpression": {"orGroup": {"expressions": fingerprints}}}


def _and(*filters: dict | None) -> dict | None:
    present = [f for f in filters if f]
    if not present:
        return None
    return present[0] if len(present) == 1 else {"andGroup": {"expressions": present}}


def event_filter(names: list[str]) -> dict:
    return {"filter": {"fieldName": "eventName", "inListFilter": {"values": names}}}


def query(
    dimensions: list[str],
    metrics: list[str],
    start: date,
    end: date,
    *,
    where: dict | None = None,
    order: str | None = None,
    limit: int = TOP_ROWS,
) -> dict:
    body: dict = {
        "dateRanges": [{"startDate": start.isoformat(), "endDate": end.isoformat()}],
        "dimensions": [{"name": d} for d in dimensions],
        "metrics": [{"name": m} for m in metrics],
        "limit": limit,
    }
    if where:
        body["dimensionFilter"] = where
    if order == "dimension":
        body["orderBys"] = [{"dimension": {"dimensionName": dimensions[0]}}]
    elif order:
        body["orderBys"] = [{"metric": {"metricName": order}, "desc": True}]
    return body


def _number(value: str) -> int | float:
    number = float(value)
    return int(number) if number.is_integer() else number


def rows(payload: dict) -> list[dict]:
    """Rows as ``{dimension or metric name: value}``; metrics become numbers."""
    dims = [h["name"] for h in payload.get("dimensionHeaders", [])]
    mets = [h["name"] for h in payload.get("metricHeaders", [])]
    out = []
    for row in payload.get("rows", []):
        item = {name: cell["value"] for name, cell in zip(dims, row.get("dimensionValues", []))}
        item.update({name: _number(cell["value"]) for name, cell in zip(mets, row.get("metricValues", []))})
        out.append(item)
    return out


ENGAGEMENT = ["activeUsers", "newUsers", "sessions", "engagedSessions", "userEngagementDuration", "screenPageViews"]


def _totals(items: list[dict], keys: list[str]) -> dict:
    return {k: sum(i.get(k, 0) for i in items) for k in keys}


def _per_session(item: dict) -> dict:
    sessions = item.get("sessions", 0)
    return {
        **item,
        "engagement_rate": (item.get("engagedSessions", 0) / sessions) if sessions else 0.0,
        "seconds_per_session": (item.get("userEngagementDuration", 0) / sessions) if sessions else 0.0,
    }


def suspects(items: list[dict]) -> list[dict]:
    """Screen size and country pairs that look like a fleet the automated list does not name yet."""
    found = []
    for item in items:
        item = _per_session(item)
        if defs.is_automated(item):
            continue
        if (
            item["sessions"] >= defs.SUSPECT_MIN_SESSIONS
            and item["seconds_per_session"] < defs.SUSPECT_MAX_SECONDS_PER_SESSION
        ):
            found.append(item)
    return found


def _screen_key(item: dict) -> str:
    return f"{item['screenResolution']} + {item['country']}"


def funnel(users_by_event: dict[str, int]) -> list[dict]:
    steps = []
    previous = None
    first = None
    for event, label in defs.FUNNEL:
        users = users_by_event.get(event, 0)
        first = users if first is None else first
        steps.append(
            {
                "event": event,
                "label": label,
                "users": users,
                "of_previous": (users / previous) if previous else None,
                "of_first": (users / first) if first else None,
            }
        )
        previous = users
    return steps


def build_report(
    client: Client,
    prop: str,
    now: datetime,
    days: int = DEFAULT_DAYS,
    progress: Callable[[str], None] = lambda _m: None,
) -> dict:
    start, end = period(now.date(), days)
    url = f"{DATA}/properties/{prop}:runReport"
    human = human_filter()

    def run(*args, **kwargs) -> list[dict]:
        return rows(client.post(url, query(*args, start=start, end=end, **kwargs)))

    progress("visitors by day")
    daily_all = run(["date"], ENGAGEMENT, order="dimension", limit=days)
    daily_human = {r["date"]: r for r in run(["date"], ENGAGEMENT, where=human, order="dimension", limit=days)}
    daily = []
    for item in daily_all:
        h = daily_human.get(item["date"], {})
        daily.append(
            {
                "date": f"{item['date'][:4]}-{item['date'][4:6]}-{item['date'][6:]}",
                "all": _per_session(item),
                "human": _per_session({k: h.get(k, 0) for k in ENGAGEMENT}),
            }
        )

    progress("screen sizes")
    screens = [
        {**_per_session(r), "automated": defs.is_automated(r)}
        for r in run(
            ["screenResolution", "country"],
            ["sessions", "engagedSessions", "userEngagementDuration"],
            order="sessions",
            limit=40,
        )
    ]

    progress("sources and pages")
    channels = [_per_session(r) for r in run(["sessionDefaultChannelGroup"], ENGAGEMENT, where=human, order="sessions")]
    sources = [_per_session(r) for r in run(["sessionSource"], ENGAGEMENT, where=human, order="sessions")]
    countries = [_per_session(r) for r in run(["country"], ENGAGEMENT, where=human, order="sessions")]
    devices = [_per_session(r) for r in run(["deviceCategory"], ENGAGEMENT, where=human, order="sessions")]
    landing = [_per_session(r) for r in run(["landingPage"], ENGAGEMENT, where=human, order="sessions")]
    pages = [
        r
        for r in run(
            ["pagePath"], ["screenPageViews", "activeUsers", "userEngagementDuration"], where=human, order="screenPageViews"
        )
    ]

    progress("sign-up funnel")
    funnel_events = [e for e, _ in defs.FUNNEL]
    by_event = {
        r["eventName"]: r["totalUsers"]
        for r in run(["eventName"], ["totalUsers"], where=_and(human, event_filter(funnel_events)), order="totalUsers")
    }
    by_channel: dict[str, dict[str, int]] = {}
    for r in run(
        ["sessionDefaultChannelGroup", "eventName"],
        ["totalUsers"],
        where=_and(human, event_filter(funnel_events)),
        order="totalUsers",
        limit=200,
    ):
        by_channel.setdefault(r["sessionDefaultChannelGroup"], {})[r["eventName"]] = r["totalUsers"]

    progress("feature use")
    registered = {d["parameterName"] for d in read_setup(client, prop)["dimensions"]}
    notes: list[str] = []
    feature_events = [e for e, _ in defs.FEATURES]
    usage = {
        r["eventName"]: r
        for r in run(["eventName"], ["eventCount", "totalUsers"], where=_and(human, event_filter(feature_events)))
    }
    features = []
    for event, param in defs.FEATURES:
        detail = None
        if param and usage.get(event) and param not in registered:
            notes.append(f"{event} by {param}: the parameter is not a custom dimension yet (make analytics.setup).")
        elif param and usage.get(event):
            detail = run(
                [f"customEvent:{param}"],
                ["eventCount", "totalUsers"],
                where=_and(human, event_filter([event])),
                order="eventCount",
                limit=10,
            )
        found = usage.get(event, {})
        features.append(
            {
                "event": event,
                "param": param,
                "events": found.get("eventCount", 0),
                "users": found.get("totalUsers", 0),
                "detail": detail,
            }
        )

    all_totals = _per_session(_totals([d["all"] for d in daily], ENGAGEMENT))
    human_totals = _per_session(_totals([d["human"] for d in daily], ENGAGEMENT))
    return {
        "schema": 1,
        "property": prop,
        "generated_at": now.isoformat(timespec="seconds"),
        "period": {"start": start.isoformat(), "end": end.isoformat(), "days": days},
        "automated": [defs.describe_fingerprint(fp) for fp in defs.AUTOMATED],
        "totals": {"all": all_totals, "human": human_totals},
        "daily": daily,
        "screens": screens,
        "suspects": [_screen_key(s) for s in suspects(screens)],
        "channels": channels,
        "sources": sources,
        "countries": countries,
        "devices": devices,
        "landing_pages": landing,
        "pages": pages,
        "funnel": funnel(by_event),
        "funnel_by_channel": {name: funnel(counts) for name, counts in by_channel.items()},
        "features": features,
        "notes": notes,
    }
