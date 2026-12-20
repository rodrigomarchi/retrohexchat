"""What the site sends to GA4, and what the report asks of it.

A parameter reaches GA reports only once the property registers it as a
custom dimension or metric; ``make analytics.setup`` registers every entry
here that the property lacks. ``test_analytics_definitions`` fails when a
``track/4`` call sends a parameter missing from this file, so nothing new is
collected without a way to read it.
"""

from __future__ import annotations

# (parameter, display name, description). Display names allow letters, digits,
# spaces and underscores only.
EVENT_DIMENSIONS: list[tuple[str, str, str]] = [
    ("channel", "Channel", "Channel the event happened in"),
    ("mode", "Join mode", "How a channel was joined"),
    ("feature", "Signup feature", "Feature that asked a visitor to register"),
    ("reason", "Signup error reason", "Why a sign-up or login attempt failed"),
    ("method", "Auth method", "Sign-up or login method"),
    ("private", "Private message", "Whether a message went to a private conversation"),
    ("command", "Command", "Slash command used, name only"),
    ("game", "Game", "Retro Games title"),
    ("role", "P2P role", "Side of a peer-to-peer session"),
    ("content_type", "Shared content", "What was shared"),
    ("space", "Space", "Space entered"),
    ("tool", "Tool", "Accessory opened"),
    ("window", "Window", "Desktop window opened"),
    ("status", "Error status", "HTTP status of an error page"),
]

USER_DIMENSIONS: list[tuple[str, str, str]] = [
    ("member", "Member", "yes for a signed-in account, no for a visitor"),
]

# (parameter, display name, description, unit)
EVENT_METRICS: list[tuple[str, str, str, str]] = [
    ("seconds", "Match seconds", "Length of a finished Retro Games match", "SECONDS"),
]

KEY_EVENTS: list[str] = ["sign_up"]

# The path from watching to talking, in order. Registering signs the visitor
# in, so ``login`` is a returning member and stays out of it.
FUNNEL: list[tuple[str, str]] = [
    ("channel_watch", "watched a channel"),
    ("signup_prompt", "was asked to register"),
    ("signup_start", "opened the sign-up form"),
    ("sign_up", "registered"),
    ("message_send", "sent a message"),
]

# Feature use: event -> the parameter that says which one, or None.
FEATURES: list[tuple[str, str | None]] = [
    ("login", "method"),
    ("channel_join", "channel"),
    ("message_send", None),
    ("pm_open", None),
    ("command_use", "command"),
    ("game_start", "game"),
    ("arcade_start", None),
    ("tool_open", "tool"),
    ("window_open", "window"),
    ("space_enter", "space"),
    ("call_join", None),
    ("p2p_start", "role"),
    ("share", "content_type"),
]

# Fingerprints of the headless browser fleets that load the site with no
# person behind them: Chrome on Windows, a couple of seconds per session,
# thousands a day. Each is a screen size, narrowed to a country when the size
# is also a common real one. Measured over 2026-11-22..12-19:
#   1280x1200          97% of the 2026-12-17..19 wave, 1.7 s a session
#   1280x1000          230 sessions, one engaged
#   1920x1080 + China  1,240 sessions, 16 engaged; the size elsewhere is people
# Visits matching one are left out of the "likely human" figures; GA itself
# keeps them.
AUTOMATED: list[dict[str, str]] = [
    {"screenResolution": "1280x1200"},
    {"screenResolution": "1280x1000"},
    {"screenResolution": "1920x1080", "country": "China"},
]

# A screen size and country with this many sessions and less engagement per
# session than this is reported as a fleet the list above does not know yet.
SUSPECT_MIN_SESSIONS = 100
SUSPECT_MAX_SECONDS_PER_SESSION = 3.0


def is_automated(item: dict) -> bool:
    return any(all(item.get(k) == v for k, v in fp.items()) for fp in AUTOMATED)


def describe_fingerprint(fp: dict[str, str]) -> str:
    return " + ".join(fp.values())


def dimension_parameters() -> set[str]:
    return {p for p, _, _ in EVENT_DIMENSIONS} | {p for p, _, _ in USER_DIMENSIONS}


def metric_parameters() -> set[str]:
    return {p for p, _, _, _ in EVENT_METRICS}
