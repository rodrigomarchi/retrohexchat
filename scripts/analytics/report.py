"""The analytics report: written as JSON and as Markdown, named by its UTC time.

The figures that matter are the "likely human" ones: visits matching the
fingerprints in ``definitions.AUTOMATED`` are counted apart, because a
crawler fleet running a real browser fires every GA event a person does, and
at its peak outnumbered the people by a hundred to one.
"""

from __future__ import annotations

import json
from pathlib import Path


def _pct(value: float | None) -> str:
    return "–" if value is None else f"{value:.0%}"


def _secs(value: float) -> str:
    value = round(value)
    return f"{value // 60}m{value % 60:02d}s" if value >= 60 else f"{value}s"


def _table(headers: list[str], body: list[list]) -> list[str]:
    lines = ["| " + " | ".join(headers) + " |", "|" + "---|" * len(headers)]
    lines += ["| " + " | ".join(str(c) for c in row) + " |" for row in body]
    return lines


def _engagement_rows(items: list[dict], key: str) -> list[list]:
    return [
        [
            item[key] or "(not set)",
            item["sessions"],
            item["activeUsers"],
            _pct(item["engagement_rate"]),
            _secs(item["seconds_per_session"]),
        ]
        for item in items
    ]


ENGAGEMENT_HEADERS = ["Sessions", "Users", "Engaged", "Time/session"]


def _section(lines: list[str], title: str, key: str, items: list[dict]) -> None:
    lines += ["", f"### {title}", ""]
    if not items:
        lines.append("_None reported._")
        return
    lines += _table([title.split(" ")[0]] + ENGAGEMENT_HEADERS, _engagement_rows(items, key))


def _funnel(steps: list[dict]) -> list[str]:
    return _table(
        ["Step", "Event", "People", "Of previous", "Of first"],
        [[s["label"], f"`{s['event']}`", s["users"], _pct(s["of_previous"]), _pct(s["of_first"])] for s in steps],
    )


def render(report: dict) -> str:
    p = report["period"]
    lines = [
        f"# Google Analytics — {p['start']} to {p['end']} ({p['days']} days)",
        "",
        f"Property {report['property']} · generated {report['generated_at']}",
        "",
        "Likely human = every visit except the automated fingerprints "
        + ", ".join(f"`{r}`" for r in report["automated"])
        + " (`AUTOMATED` in `scripts/analytics/definitions.py`). GA itself keeps them.",
        "",
        "## Visitors and engagement",
        "",
    ]
    t_all, t_human = report["totals"]["all"], report["totals"]["human"]
    lines += _table(
        ["", "Users", "New", "Sessions", "Engaged sessions", "Engaged", "Time/session", "Page views"],
        [
            [
                name,
                t["activeUsers"],
                t["newUsers"],
                t["sessions"],
                t["engagedSessions"],
                _pct(t["engagement_rate"]),
                _secs(t["seconds_per_session"]),
                t["screenPageViews"],
            ]
            for name, t in (("All", t_all), ("Likely human", t_human))
        ],
    )
    lines.append("")
    lines.append("Users are summed day by day, so a person who came back on two days counts twice.")
    lines += ["", "### By day", ""]
    lines += _table(
        ["Day", "All sessions", "Human sessions", "Human users", "Human engaged", "Human time/session"],
        [
            [
                d["date"],
                d["all"]["sessions"],
                d["human"]["sessions"],
                d["human"]["activeUsers"],
                _pct(d["human"]["engagement_rate"]),
                _secs(d["human"]["seconds_per_session"]),
            ]
            for d in report["daily"]
        ],
    )

    lines += ["", "### Screen sizes", ""]
    lines += _table(
        ["Screen", "Country", "Sessions", "Engaged", "Time/session", ""],
        [
            [
                s["screenResolution"],
                s["country"],
                s["sessions"],
                _pct(s["engagement_rate"]),
                _secs(s["seconds_per_session"]),
                "automated"
                if s["automated"]
                else ("**suspect**" if f"{s['screenResolution']} + {s['country']}" in report["suspects"] else ""),
            ]
            for s in report["screens"]
        ],
    )
    if report["suspects"]:
        lines += [
            "",
            "**New suspect fingerprints** (many sessions, almost no time): "
            + ", ".join(f"`{s}`" for s in report["suspects"])
            + ". If the other figures agree, add them to `AUTOMATED`.",
        ]

    lines += ["", "## Where they come from (likely human)"]
    _section(lines, "Channel group", "sessionDefaultChannelGroup", report["channels"])
    _section(lines, "Source", "sessionSource", report["sources"])
    _section(lines, "Country", "country", report["countries"])
    _section(lines, "Device", "deviceCategory", report["devices"])
    _section(lines, "Landing page", "landingPage", report["landing_pages"])
    lines += ["", "### Pages viewed", ""]
    lines += _table(
        ["Page", "Views", "Users", "Engagement"],
        [[r["pagePath"], r["screenPageViews"], r["activeUsers"], _secs(r["userEngagementDuration"])] for r in report["pages"]],
    )

    lines += ["", "## Sign-up funnel (likely human)", ""]
    lines.append(
        "People who fired each event in the period. GA counts each step on its own, "
        "so a step can hold people who skipped the one before it (a link straight to the form)."
    )
    lines.append("")
    lines += _funnel(report["funnel"])
    for name, steps in sorted(report["funnel_by_channel"].items(), key=lambda kv: -kv[1][0]["users"]):
        lines += ["", f"### From {name}", ""]
        lines += _funnel(steps)

    lines += ["", "## Feature use (likely human)", ""]
    lines += _table(
        ["Event", "Times", "People"],
        [[f"`{f['event']}`", f["events"], f["users"]] for f in report["features"]],
    )
    for f in report["features"]:
        if f["detail"] is None:
            continue
        lines += ["", f"### `{f['event']}` by {f['param']}", ""]
        known = [r for r in f["detail"] if r[f"customEvent:{f['param']}"] != "(not set)"]
        if not known:
            lines.append("_Nothing yet: GA fills a parameter only from the day it was registered._")
            continue
        lines += _table(
            [f["param"], "Times", "People"],
            [[r[f"customEvent:{f['param']}"], r["eventCount"], r["totalUsers"]] for r in known],
        )

    if report["notes"]:
        lines += ["", "## Notes", ""]
        lines += [f"- {n}" for n in report["notes"]]
    lines.append("")
    return "\n".join(lines)


def write(report: dict, out: Path) -> tuple[Path, Path]:
    out.mkdir(parents=True, exist_ok=True)
    stamp = report["generated_at"].replace(":", "").replace("-", "")[:15]
    json_path = out / f"{stamp}.json"
    md_path = out / f"{stamp}.md"
    json_path.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n")
    md_path.write_text(render(report))
    return json_path, md_path
