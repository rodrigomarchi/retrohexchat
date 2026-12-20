"""GA4 read-back: setup plan, queries, normalisers, the whole report and its Markdown.

The payloads follow the Admin and Data API references; the API is never called.
"""

from __future__ import annotations

import re
import unittest
from datetime import date, datetime, timezone
from pathlib import Path

from analytics import definitions as defs
from analytics import ga
from analytics import report as rpt

ROOT = Path(__file__).resolve().parents[2]
NOW = datetime(2026, 12, 20, 15, 0, 0, tzinfo=timezone.utc)


def _payload(dims: list[str], mets: list[str], data: list[tuple[list[str], list[float]]]) -> dict:
    return {
        "dimensionHeaders": [{"name": d} for d in dims],
        "metricHeaders": [{"name": m} for m in mets],
        "rows": [
            {
                "dimensionValues": [{"value": v} for v in dv],
                "metricValues": [{"value": str(v)} for v in mv],
            }
            for dv, mv in data
        ],
    }


class FakeClient:
    """Answers each runReport by its first dimension; records every call."""

    def __init__(self, answers: dict[str, dict], setup: dict | None = None):
        self.answers = answers
        self.setup = setup or {"customDimensions": [], "customMetrics": [], "keyEvents": []}
        self.gets: list[str] = []
        self.posts: list[tuple[str, dict]] = []

    def get(self, url: str) -> dict:
        self.gets.append(url)
        key = url.split("?")[0].rsplit("/", 1)[-1]
        return {key: self.setup[key]}

    def post(self, url: str, payload: dict) -> dict:
        self.posts.append((url, payload))
        dims = [d["name"] for d in payload.get("dimensions", [])]
        mets = [m["name"] for m in payload.get("metrics", [])]
        answer = self.answers.get(",".join(dims))
        if answer is None:
            return _payload(dims, mets, [])
        human = "dimensionFilter" in payload and "notExpression" in str(payload["dimensionFilter"])
        data = answer.get("human" if human else "all", answer.get("all", []))
        return _payload(dims, mets, data)


class Definitions(unittest.TestCase):
    def test_every_tracked_parameter_has_a_dimension_or_metric(self):
        lib = ROOT / "apps" / "retro_hex_chat_web" / "lib"
        sent: set[str] = set()
        for path in lib.rglob("*.ex"):
            text = path.read_text()
            for match in re.finditer(r"Analytics\.track\(", text):
                window = text[match.end() : match.end() + 400]
                brace = window.find("%{")
                close = window.find(")")
                if brace == -1 or (close != -1 and close < brace):
                    continue
                body = window[brace + 2 : window.find("}", brace)]
                sent |= set(re.findall(r"(\w+):", body))
        self.assertTrue(sent, "no track/4 parameters found: the parser no longer matches the code")
        sent.add("status")  # page_error, written by ErrorHTML into the page itself
        sent.add("member")  # the user property set by Analytics.identify/2
        missing = sent - defs.dimension_parameters() - defs.metric_parameters()
        self.assertEqual(missing, set(), "register these in scripts/analytics/definitions.py")

    def test_display_names_follow_ga_rules(self):
        names = [n for _, n, _ in defs.EVENT_DIMENSIONS + defs.USER_DIMENSIONS] + [n for _, n, _, _ in defs.EVENT_METRICS]
        for name in names:
            self.assertRegex(name, r"^[A-Za-z][A-Za-z0-9_ ]{0,81}$")

    def test_fingerprints(self):
        self.assertTrue(defs.is_automated({"screenResolution": "1280x1200", "country": "Brazil"}))
        self.assertTrue(defs.is_automated({"screenResolution": "1920x1080", "country": "China"}))
        self.assertFalse(defs.is_automated({"screenResolution": "1920x1080", "country": "Brazil"}))


class Setup(unittest.TestCase):
    def test_an_empty_property_gets_everything(self):
        plan = ga.plan_setup({"dimensions": [], "metrics": [], "key_events": []})
        wanted = len(defs.EVENT_DIMENSIONS) + len(defs.USER_DIMENSIONS) + len(defs.EVENT_METRICS) + len(defs.KEY_EVENTS)
        self.assertEqual(len(plan), wanted)
        self.assertIn(("keyEvents", {"eventName": "sign_up", "countingMethod": "ONCE_PER_EVENT"}), plan)
        member = [b for c, b in plan if c == "customDimensions" and b["parameterName"] == "member"]
        self.assertEqual(member[0]["scope"], "USER")

    def test_registered_entries_are_left_alone(self):
        current = {
            "dimensions": [{"parameterName": "channel", "displayName": "Owner's name", "scope": "EVENT"}],
            "metrics": [{"parameterName": "seconds"}],
            "key_events": [{"eventName": "sign_up"}, {"eventName": "purchase"}],
        }
        plan = ga.plan_setup(current)
        params = {b.get("parameterName") for _, b in plan}
        self.assertNotIn("channel", params)
        self.assertNotIn("seconds", params)
        self.assertFalse([b for c, b in plan if c == "keyEvents"])

    def test_a_user_parameter_registered_as_event_is_still_missing(self):
        plan = ga.plan_setup(
            {"dimensions": [{"parameterName": "member", "scope": "EVENT"}], "metrics": [], "key_events": []}
        )
        self.assertIn("member", [b["parameterName"] for c, b in plan if c == "customDimensions" and b["scope"] == "USER"])

    def test_apply_posts_each_entry_to_its_collection(self):
        client = FakeClient({})
        ga.apply_setup(client, "123", [("keyEvents", {"eventName": "sign_up"})])
        self.assertEqual(client.posts, [(f"{ga.ADMIN}/properties/123/keyEvents", {"eventName": "sign_up"})])

    def test_read_setup_follows_pages(self):
        pages = iter([{"customDimensions": [{"parameterName": "a"}], "nextPageToken": "t"}, {"customDimensions": [{"parameterName": "b"}]}])

        class Paged(FakeClient):
            def get(self, url):
                self.gets.append(url)
                return next(pages) if "customDimensions" in url else {}

        client = Paged({})
        setup = ga.read_setup(client, "123")
        self.assertEqual([d["parameterName"] for d in setup["dimensions"]], ["a", "b"])
        self.assertIn("pageToken=t", client.gets[1])


class Queries(unittest.TestCase):
    def test_period_ends_yesterday(self):
        self.assertEqual(ga.period(date(2026, 12, 20), 28), (date(2026, 11, 22), date(2026, 12, 19)))

    def test_human_filter_excludes_each_fingerprint(self):
        f = ga.human_filter()
        group = f["notExpression"]["orGroup"]["expressions"]
        self.assertEqual(len(group), len(defs.AUTOMATED))
        china = group[[i for i, fp in enumerate(defs.AUTOMATED) if "country" in fp][0]]
        self.assertEqual(len(china["andGroup"]["expressions"]), 2)

    def test_rows_turn_metrics_into_numbers(self):
        payload = _payload(["date"], ["sessions", "bounceRate"], [(["20261219"], [12, 0.5])])
        self.assertEqual(ga.rows(payload), [{"date": "20261219", "sessions": 12, "bounceRate": 0.5}])
        self.assertEqual(ga.rows({}), [])

    def test_funnel_ratios(self):
        steps = ga.funnel({"channel_watch": 100, "signup_prompt": 20, "signup_start": 10, "sign_up": 5})
        self.assertEqual(steps[0]["of_previous"], None)
        self.assertEqual(steps[1]["of_previous"], 0.2)
        self.assertEqual(steps[3]["of_first"], 0.05)
        self.assertEqual(steps[-1]["users"], 0)

    def test_funnel_with_no_first_step(self):
        steps = ga.funnel({"sign_up": 2})
        self.assertIsNone(steps[0]["of_first"])
        self.assertIsNone(steps[3]["of_first"])

    def test_suspects_skip_known_fleets_and_people(self):
        items = [
            {"screenResolution": "1280x1200", "country": "Singapore", "sessions": 5000, "engagedSessions": 0, "userEngagementDuration": 10},
            {"screenResolution": "1920x1080", "country": "Vietnam", "sessions": 300, "engagedSessions": 1, "userEngagementDuration": 30},
            {"screenResolution": "1512x982", "country": "Brazil", "sessions": 300, "engagedSessions": 200, "userEngagementDuration": 9000},
            {"screenResolution": "800x600", "country": "Peru", "sessions": 5, "engagedSessions": 0, "userEngagementDuration": 0},
        ]
        self.assertEqual([s["country"] for s in ga.suspects(items)], ["Vietnam"])


ENG = ga.ENGAGEMENT


def _eng(users, sessions, engaged, seconds, views):
    return [users, users, sessions, engaged, seconds, views]


ANSWERS = {
    "date": {
        "all": [(["20261218"], _eng(1000, 1000, 10, 1000, 1000)), (["20261219"], _eng(50, 60, 30, 600, 90))],
        "human": [(["20261218"], _eng(10, 10, 5, 300, 12)), (["20261219"], _eng(40, 50, 30, 600, 80))],
    },
    "screenResolution,country": {
        "all": [
            (["1280x1200", "Singapore"], [900, 5, 900]),
            (["1920x1080", "Vietnam"], [150, 1, 100]),
            (["1512x982", "Brazil"], [50, 30, 3000]),
        ]
    },
    "sessionDefaultChannelGroup": {"all": [(["Organic Search"], _eng(5, 6, 4, 300, 8))]},
    "landingPage": {"all": [(["/"], _eng(30, 40, 20, 800, 50))]},
    "pagePath": {"all": [(["/c/lobby"], [70, 20, 4000])]},
    "eventName": {
        "all": [
            (["channel_watch"], [100]),
            (["signup_prompt"], [20]),
            (["sign_up"], [5]),
        ]
    },
    "sessionDefaultChannelGroup,eventName": {
        "all": [(["Organic Search", "channel_watch"], [6]), (["Organic Search", "sign_up"], [2])]
    },
    "customEvent:game": {"all": [(["hex-pong"], [4, 3]), (["(not set)"], [9, 6])]},
}


class Report(unittest.TestCase):
    def setUp(self):
        self.client = FakeClient(
            ANSWERS,
            setup={"customDimensions": [{"parameterName": "game", "scope": "EVENT"}], "customMetrics": [], "keyEvents": []},
        )
        self.report = ga.build_report(self.client, "123", NOW, days=2)

    def test_totals_split_all_and_human(self):
        self.assertEqual(self.report["totals"]["all"]["sessions"], 1060)
        self.assertEqual(self.report["totals"]["human"]["sessions"], 60)
        self.assertEqual(self.report["period"], {"start": "2026-12-18", "end": "2026-12-19", "days": 2})
        self.assertEqual(self.report["daily"][0]["date"], "2026-12-18")

    def test_every_human_figure_is_filtered(self):
        for url, body in self.client.posts:
            if body["dimensions"][0]["name"] in ("screenResolution",) or (
                body["dimensions"][0]["name"] == "date" and "dimensionFilter" not in body
            ):
                continue
            self.assertIn("notExpression", str(body.get("dimensionFilter")), body["dimensions"])

    def test_screens_flag_automated_and_suspect(self):
        self.assertTrue(self.report["screens"][0]["automated"])
        self.assertEqual(self.report["suspects"], ["1920x1080 + Vietnam"])

    def test_funnel_and_channels(self):
        self.assertEqual(self.report["funnel"][0]["users"], 100)
        self.assertEqual(self.report["funnel_by_channel"]["Organic Search"][3]["users"], 2)

    def test_breakdown_only_for_registered_parameters(self):
        breakdowns = {f["event"]: f for f in self.report["features"]}
        # The fake answers every eventName query with the funnel rows, so only
        # events present there could have detail; none is a feature with a param
        # except through the answers below.
        self.assertIsNone(breakdowns["window_open"]["detail"])

    def test_unregistered_parameter_leaves_a_note(self):
        answers = dict(ANSWERS, eventName={"all": [(["window_open"], [7, 3])]})
        report = ga.build_report(FakeClient(answers), "123", NOW, days=2)
        self.assertTrue(any("window_open by window" in n for n in report["notes"]))

    def test_registered_parameter_gets_its_breakdown(self):
        answers = dict(ANSWERS, eventName={"all": [(["game_start"], [13, 9])]})
        client = FakeClient(
            answers,
            setup={"customDimensions": [{"parameterName": "game", "scope": "EVENT"}], "customMetrics": [], "keyEvents": []},
        )
        report = ga.build_report(client, "123", NOW, days=2)
        game = {f["event"]: f for f in report["features"]}["game_start"]
        self.assertEqual(game["events"], 13)
        self.assertEqual(len(game["detail"]), 2)
        md = rpt.render(report)
        self.assertIn("| hex-pong | 4 | 3 |", md)
        self.assertNotIn("(not set) | 9", md)

    def test_markdown(self):
        md = rpt.render(self.report)
        self.assertIn("# Google Analytics — 2026-12-18 to 2026-12-19 (2 days)", md)
        self.assertIn("`1920x1080 + China`", md)
        self.assertIn("**New suspect fingerprints**", md)
        self.assertIn("| 1280x1200 | Singapore | 900 |", md)
        self.assertIn("| Organic Search | 6 | 5 | 67% | 50s |", md)

    def test_write_names_files_by_time(self):
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            json_path, md_path = rpt.write(self.report, Path(tmp))
            self.assertEqual(json_path.name, "20261220T150000.json")
            self.assertTrue(md_path.read_text().startswith("# Google Analytics"))


if __name__ == "__main__":
    unittest.main()
