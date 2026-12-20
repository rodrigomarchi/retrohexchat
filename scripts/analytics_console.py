#!/usr/bin/env python3
"""Read Google Analytics back: register what the site sends, then report the visits.

    make analytics.setup                 # list what the property lacks
    make analytics.setup APPLY=1         # register it
    make analytics.report                # reports/analytics/<UTC stamp>.{json,md}
    make analytics.report DAYS=7

Credentials come from the environment or the repository's ``.env``:
    GOOGLE_SERVICE_ACCOUNT_FILE   the Search Console's service account key, kept
                                  outside the repository; the account is an
                                  Editor of the GA4 property
    GA_PROPERTY_ID                the property's number (Admin ▸ Property details)

Stdlib only, like every gate.
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

from analytics import ga
from analytics import report as rpt
from seo import google
from seo.transport import env_value, request

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUT = ROOT / "reports" / "analytics"


def parse_args(argv: list[str]) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    setup = sub.add_parser("setup", help="custom dimensions, metrics and key events")
    setup.add_argument("--apply", action="store_true", help="register what is missing")
    report = sub.add_parser("report", help="visitors, sources, funnel and feature use")
    report.add_argument("--days", type=int, default=ga.DEFAULT_DAYS)
    report.add_argument("--out", type=Path, default=DEFAULT_OUT)
    for p in (setup, report):
        p.add_argument("--env-file", type=Path, default=ROOT / ".env")
    return parser.parse_args(argv)


def _client(args: argparse.Namespace, scope: str) -> tuple[google.Client, str]:
    path = env_value("GOOGLE_SERVICE_ACCOUNT_FILE", args.env_file)
    prop = env_value("GA_PROPERTY_ID", args.env_file)
    if not path or not prop:
        raise SystemExit(f"GOOGLE_SERVICE_ACCOUNT_FILE and GA_PROPERTY_ID must be set (environment or {args.env_file}).")
    account_file = Path(path).expanduser()
    if account_file.resolve().is_relative_to(ROOT):
        raise SystemExit(f"{account_file} is inside the repository; keep the service account key outside it.")
    account = json.loads(account_file.read_text())
    return google.Client(google.ServiceAccountToken(account, request, scope=scope), request), prop


def run_setup(args: argparse.Namespace) -> int:
    client, prop = _client(args, ga.EDIT_SCOPE if args.apply else ga.READ_SCOPE)
    plan = ga.plan_setup(ga.read_setup(client, prop))
    if not plan:
        print("The property already has every dimension, metric and key event.")
        return 0
    for collection, body in plan:
        print(f"{'registering' if args.apply else 'missing'}  {ga.describe(collection, body)}")
    if args.apply:
        ga.apply_setup(client, prop, plan)
        print(f"Registered {len(plan)}. They collect from now on; earlier events stay without them.")
    else:
        print("Run with APPLY=1 to register them.")
    return 0


def run_report(args: argparse.Namespace) -> int:
    client, prop = _client(args, ga.READ_SCOPE)
    report = ga.build_report(client, prop, datetime.now(timezone.utc), args.days, progress=_progress)
    json_path, md_path = rpt.write(report, args.out)
    h = report["totals"]["human"]
    print(
        f"Likely human: {h['activeUsers']} users, {h['sessions']} sessions, "
        f"{h['engagement_rate']:.0%} engaged ({report['totals']['all']['sessions']} sessions in all)."
    )
    for s in report["suspects"]:
        print(f"suspect fingerprint {s}: many sessions, almost no time (see the report's Screen sizes)")
    for note in report["notes"]:
        print(f"note: {note}")
    print(f"\n{md_path.relative_to(ROOT) if md_path.is_relative_to(ROOT) else md_path}")
    print(f"{json_path.relative_to(ROOT) if json_path.is_relative_to(ROOT) else json_path}")
    return 0


def _progress(message: str) -> None:
    print(f"  {message}", file=sys.stderr)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(sys.argv[1:] if argv is None else argv)
    try:
        return run_setup(args) if args.command == "setup" else run_report(args)
    except google.GoogleError as error:
        print(f"analytics: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
