"""Shielding the fragments a translator must not touch.

Placeholders, commands, brands and identifiers are swapped for sentinels
before translation and swapped back after. Sentinels are bare alphanumerics on
purpose: anything resembling markup (an earlier revision used `<ph0></ph0>`)
reads as a tag to an NMT model, which reorders, duplicates or slashes it until
it can no longer be matched, and the raw token ships to users.
"""

from __future__ import annotations

import re

# Brand and service names must survive byte-identical: the UI and the help
# pages refer to them literally. The product's own place names (`names.py`)
# are masked the same way, and swapped for each language's form afterwards.
BRAND_RE = re.compile(
    r"\b(Retro Hex Chat|RetroHexChat|RetroHex|ChanServ|NickServ|MemoServ|OperServ|HostServ|Construct|"
    r"End of Time|Hex Solitaire: Draw Three|Hex Solitaire|Klondike solitaire|"
    r"Hex FreeCell|FreeCell solitaire|FreeCell|"
    r"Hex Spider: Two Suits|Hex Spider: Four Suits|Hex Spider|Spider solitaire|Spider|"
    r"Hex Mines: Intermediate|Hex Mines: Expert|Hex Mines|Minesweeper|"
    r"Hex Sudoku: Medium|Hex Sudoku: Hard|Hex Sudoku|Sudoku|XY-Wing|X-Wing|Swordfish|"
    r"Hex Blocks: Sprint|Hex Blocks|"
    r"Hex Paint|ASCII Art|"
    r"mIRC|IRC|CTCP|DCC|"
    r"LibreQuake|QuakeSpasm|WebRTC|LiveView|PostgreSQL|Elixir|Phoenix|"
    # The DOS PC's classic programs and their makers: "Epic MegaGames" came
    # back as "MegaGames Épicos" in pt_BR.
    r"Epic MegaGames|Epic Games|Apogee|Infocom|Super ZZT|ZZT|Kroz|Zork|GW-BASIC|Frotz|Umoria|"
    r"Beyond the Titanic|Gamer's Edge|Liero|Sopwith|Scorched Earth|Ken's Labyrinth|Jump 'n Bump|"
    r"Traffic Department 2192|Berkeley Logo|Build engine|Duke Nukem 3D|Duke Nukem|Commander Keen|"
    r"Brainchild Design|Safari Software|BMB Compuscience|Epic Pinball|The Catacomb Abyss|Catacomb|"
    r"One Must Fall 2097|Lure of the Temptress|Revolution Software|Diversions Entertainment|"
    r"Digital Extremes|Unreal|Beneath a Steel Sky|Broken Sword|Wolfenstein 3D|Softdisk|id Software|"
    r"Diermot|Ratpouch|Commander Keen|Cosmo's Cosmic Adventure|Cosmo|Crystal Caves|Secret Agent|"
    r"Mylo Steamwitz|Billy Blaze|Vorticons|Shikadi|Gnosticus IV|Paddle War|Apogee Software|"
    r"Monster Bash|Johnny Dash|Count Chuckula|Duke Nukem II|Hocus Pocus|Hocus|Moonlite Software|"
    r"Raptor|Cygnus Studios|Major Stryker|Stryker|"
    # ReactOS and the programs it ships, named as its English desktop
    # names them.
    r"ReactOS Explorer|ReactOS|ReactX|WineMine|Wine|WordPad|Notepad|Paint|Spider Solitaire|"
    r"Solitaire|CardLib|Gregor Schneider|J Brown|OpenGL|Sun Microsystems|"
    # KolibriOS and the programs on its floppy, named as its English
    # desktop names them.
    r"KolibriOS|Kolibri|MenuetOS|Ville Turjanmaa|TinyPad|Animage|IconEdit|Palitra|Eolite|KFAR|KFM2|"
    r"CodeEdit|CEdit|MidAMP|AC97SND|Pixie|Flat Assembler|FASM|Floppy Bird|Kosilka|Xonix|"
    r"View3DS|HEED|Sound Blaster|Game Center|RUN|"
    # RISC OS and the programs RISC OS Open ships, named as its English
    # desktop names them.
    r"RISC OS Open|RISC OS Developments|Draw(?= and Maestro)|RISC OS|Risc PC|Archimedes|Acorn Computers|Acorn|RPCEmu|"
    r"HostFS|ShellCLI|Filer_Run|Filer|MineHunt|Meteors|Maestro|SciCalc|CloseUp|Neil Raine|"
    r"Paul LeBeau|Ran Mokady|Bach|SparkFS|David Pilling|UserGuide|DrawTutor|CDDL|"
    # The Atari ST and the programs on its disks, named as their authors name them.
    r"Atari ST|Atari|EmuTOS|EstyJS|TOS|GEM|Uranus Lander|Nova Defense|Frank the Frog|CORE|"
    r"Rayoïd|Ballpark|Square Off|Stepping Back|TSTD0HMG|MegaBuSTers|Chris Collins|Andrew Oakley|"
    r"Raymond Hill|Djaybee|"
    # Damn Small Linux and the programs on its CD, named as their authors name them.
    r"Damn Small Linux|DSL|Knoppix|Debian|JWM|Dillo|mtPaint|Ted|Siag|Beaver|Vim|XMMS|aTerm|"
    r"emelFM|The Ace of Penguins|DJ Delorie|Martin Thornquist|Taipei|Thornq|Canfield|Freecell|"
    r"Pegged|Mastermind|"
    # The PDP-11, its two Unix systems and the programs on their disks.
    r"PDP-11/70|PDP-11|Unix V5|2\.11BSD|BSD|Caldera|Paul Nankervis|Bell Labs|Berkeley|"
    r"Ken Thompson|Dennis Ritchie|Adventure|Zork|Dungeon|Colossal Cave|Battlestar|Robots|"
    r"Mille Bornes|Hunt the Wumpus|Fortune|Moo|Cubic|Will Crowther|Don Woods)\b"
)

# Dotted lowercase identifiers are audit-log action keys (channel.create,
# cs.drop), never prose.
DOTTED_KEY_RE = re.compile(r"\b[a-z][a-z0-9_]*\.[a-z][a-z0-9_]*\b")

# A channel or user mode as typed (+m, -v) and an alias variable ($1, $nick):
# syntax a reader copies, which a model reads as stray punctuation and drops.
MODE_RE = re.compile(r"(?<![\w+-])[+-][A-Za-z]\b")
ALIAS_VARIABLE_RE = re.compile(r"\$[A-Za-z0-9]+\b")

# The interface's own glyphs — the arrow of a menu path ("Start ▸ Navigate"),
# a status mark ("↻ Reconnecting:"). The Portuguese model reads them as noise
# and swaps them for a box ("Iniciar □ Navegar"), so they travel masked.
UI_GLYPH_RE = re.compile("[▸◂▾▴↻←→↑↓✓✕]")

# A key chord or a function key as pressed (Shift+Tab, Ctrl+Shift+F, F10): the
# reader looks for those labels on the keyboard. Unmasked, pt_BR rendered
# "Shift+Tab" as "Shift+ Aba" and the Japanese model split it apart.
KEY_CHORD_RE = re.compile(
    r"\b(?:Ctrl|Shift|Alt|Cmd|Meta)(?:\+(?:Ctrl|Shift|Alt|Cmd|Meta|F\d{1,2}|[A-Z][a-z]*|[A-Za-z0-9./\[\]]))+"
    r"|\bF(?:[1-9]|1[0-2])\b"
)

# A news feed is masked like a name and written in each language's form
# (`names.py`); a camera's or a video's feed is a picture and is left alone.
FEED_RE = re.compile(r"(?<![Cc]amera )(?<![Vv]ideo )\b[Ff]eeds?\b")

# A card's suit, and the two suits Spider deals together, are masked like names and
# written in each language's form (`names.py`): translated as words a suit was
# clothing ("fato", "traje", "Anzug"), spades a shovel ("Spaten") and hearts
# organs ("corações"). A suit of armour (Half-Life's HEV suit) is left alone,
# and a game's own mode ("Hex Spider: Two Suits") is masked whole before it.
# Hearts alone are left to the emoji they also name.
SUIT_RE = re.compile(r"(?<!HEV )\b(?:spades and hearts|suits?)\b")

# The prefix a service's reply carries ("[BotService] Feed added."): the reader
# sees which service is speaking by it. Masked whole, brackets included, or the
# engines drop it, translate it, or wrap it in markup they invent.
SERVICE_TAG_RE = re.compile(r"\[(?:BotService|ChanServ|NickServ|MemoServ|OperServ|HostServ)\]")

PROTECTED_PATTERNS = (
    SERVICE_TAG_RE,
    re.compile(r"https?://[^\s<>\"]+"),
    re.compile(r"`[^`]+`"),
    re.compile(r"</?[^>]+>"),
    BRAND_RE,
    DOTTED_KEY_RE,
    # A command or a path starts outside a word ("type /join", "/chat/help");
    # "Give/Remove" and "Up/Down" are prose, and a mask there kept the second
    # word in English. A word is a word in any script: "браузера/WebRTC" is prose.
    # A path is taken whole, so its later segments travel too.
    re.compile(r"(?<!\w)/[A-Za-z][A-Za-z0-9_-]*(?:/[A-Za-z][A-Za-z0-9_-]*)*"),
    re.compile(r"#[A-Za-z0-9_-]+"),
    re.compile(r"%\{[A-Za-z0-9_]+\}"),
    # After commands, channels and placeholders: `/feed`, `#feeds` and
    # `%{feed}` are syntax, and a mask inside a mask would not come back.
    FEED_RE,
    SUIT_RE,
    MODE_RE,
    ALIAS_VARIABLE_RE,
    UI_GLYPH_RE,
    KEY_CHORD_RE,
)

# A retro PC's own interface is in English whatever the reader's language, so
# its sheets name its menus and windows as the PC shows them: a menu path
# ("Display ▸ Screen Saver", "Start ▸ Run…") and the windows and buttons they
# send the reader to. pt_BR wrote "Exibir ▸ Científica" for the ReactOS
# calculator's View ▸ Scientific. Masked only for the PCs' own catalogues
# (`pc_ui`): the chat's menus are translated like the rest of it.
_PC_SEGMENT = r"[A-Z0-9][\w&'’.…-]*(?: (?:[A-Z0-9&][\w&'’.…-]*|of|and|to|the))*"
PC_MENU_PATH_RE = re.compile(rf"{_PC_SEGMENT}(?: ▸ {_PC_SEGMENT})+")
PC_UI_NAME_RE = re.compile(
    r"\b(?:Task Manager|Security|Character Map|On-Screen Keyboard|Command Prompt|Control Panel|"
    r"Registry Editor|Device Manager|System Configuration|My Computer|Recycle Bin|Characters to copy|"
    r"Desktop info|Disk list|Display(?= changes)|Date and Time(?= sets)|Mouse(?= sets)|Shuffle|APPLY|PrintScreen|Restart(?!\s+(?:the|a|an|it|your|this)\b))\b"
)
# A capitalised word right before "button" is the label the PC prints on it
# ("its New button", "the DRG button", "the S/M/L button"); pt_BR wrote "o
# botão Novo" for the DSL calendar's New. The determiners that may also start a
# sentence there are not labels.
PC_BUTTON_NAME_RE = re.compile(
    r"(?<![\w/+-])(?!(?:The|Its|Many|A|An|This|That|Each|Every|One)\b)[A-Z][\w/+]*(?= button\b)"
)
PC_PATTERNS = (PC_MENU_PATH_RE, PC_UI_NAME_RE, PC_BUTTON_NAME_RE)

SENTINEL_TEMPLATE = "XPH{index}X"
# Matches the current sentinel, the retired markup-shaped one, and the shapes
# models mangled the latter into (`<ph0`, `</ph2>>`, `<ph0}`). Cached values
# carrying any of them are unusable and get retranslated.
SENTINEL_RE = re.compile(r"XPH\d+X|<\s*/?\s*ph\s*\d+", re.IGNORECASE)

BATCH_SEPARATOR = "XSEGX"

# Both apostrophes: the repository writes the typographic one in prose, so an
# ASCII-only class splits "don’t" into "don" and a stray "t".
WORD_RE = re.compile(r"[A-Za-z][A-Za-z'’]+")


def protect(text: str, pc_ui: bool = False) -> tuple[str, dict[str, str]]:
    """Replace protected fragments with sentinels.

    `pc_ui` is for a retro PC's catalogue: its menu paths and window names
    travel whole, before anything inside them (a program's name) is masked.
    Returns the masked text and a sentinel -> original fragment mapping.
    """
    replacements: dict[str, str] = {}
    protected = text
    counter = 0

    for pattern in (PC_PATTERNS if pc_ui else ()) + PROTECTED_PATTERNS:
        pieces: list[str] = []
        cursor = 0
        for start, end in _spans(pattern, protected):
            if start < cursor:
                continue
            token = SENTINEL_TEMPLATE.format(index=counter)
            # A later pattern can take in an earlier one's sentinel ("/sys/XPH0X"):
            # what is kept is the original text, which the translation must carry.
            replacements[token] = restore(protected[start:end], replacements)
            counter += 1
            pieces.append(protected[cursor:start] + token)
            cursor = end
        protected = "".join(pieces) + protected[cursor:]

    return protected, replacements


_SENTINEL_TOKEN_RE = re.compile(r"XPH\d+X")


def _spans(pattern: re.Pattern[str], text: str) -> list[tuple[int, int]]:
    """Where a pattern matches, each match widened to whole sentinels.

    A match that starts or ends inside a sentinel would cut it ("Ctrl+X" out of
    "Ctrl+XPH0X"), leaving a token no translation can give back.
    """
    tokens = [(m.start(), m.end()) for m in _SENTINEL_TOKEN_RE.finditer(text)]
    spans = []
    for match in pattern.finditer(text):
        start, end = match.span()
        if start == end:
            continue
        for t_start, t_end in tokens:
            if t_start < start < t_end:
                start = t_start
            if t_start < end < t_end:
                end = t_end
        spans.append((start, end))
    return spans


def restore(text: str, replacements: dict[str, str]) -> str:
    """Put the protected fragments back.

    Matching is deliberately loose: models re-case sentinels and pad them with
    spaces, and a fragment that comes back slightly mangled is still better
    than a raw sentinel reaching the UI.
    """
    restored = text

    # Newest first: a later pattern can take in an earlier one's sentinel, and
    # that fragment must be back in the text before its inner token is.
    for token, value in reversed(replacements.items()):
        loose = re.escape(token).replace("PH", r"\s*PH\s*")
        restored = re.sub(loose, lambda _, value=value: value, restored, flags=re.IGNORECASE)

    return restored


def has_sentinel_residue(text: str) -> bool:
    return SENTINEL_RE.search(text) is not None


def should_machine_translate(text: str) -> bool:
    """Skip strings with no prose to translate.

    The check runs on the masked text: placeholder and command names are words
    too ("%{count}"), and judging the raw string sends pure-format strings to
    the model, which can only mangle them.
    """
    masked, _ = protect(text)

    if not WORD_RE.search(SENTINEL_RE.sub(" ", masked)):
        return False

    stripped = text.strip()

    # A one-line string that opens with a command is a syntax line or an
    # example ("/join #channel [key]", "/bot set GreeterBot greeting Hi."),
    # whose words are what the reader types. Prose does not open with one.
    if stripped.startswith("/") and "\n" not in stripped:
        return False

    return True
