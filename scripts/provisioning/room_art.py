"""Every provisioned room's pictures, drawn here and written into the scripts.

A room's picture is the text art its greeter draws above the welcome
(`/bot art`, see docs/provisioning/README.md). In the script it is one line per
row of mIRC colour codes, which nobody can read or edit by hand, so the
drawings live here instead, as rows of letters, and this writes the lines:

    python3 scripts/provisioning/room_art.py --write   # rewrite every script's section
    python3 scripts/provisioning/room_art.py --check   # fail if a script is stale
    python3 scripts/provisioning/room_art.py --show '#hex-pong'  # one room's lines

A picture is a black panel WIDTH columns wide, which a phone shows whole. Its
rows are of three kinds:

- `pixels(rows)` — a drawing, one letter per cell, each letter a colour from
  PALETTE. A row 18 letters wide or less is doubled across, so a cell is two
  columns and reads as a square; a wider row is taken one column per letter.
- `logo(words, colours)` — words in a 3x5 pixel font, two columns a pixel, a
  row of colours top to bottom.
- `text(colour, words)` — a line of words, centred.

Painted cells are spaces whose background is the colour (`\\c08,08`), so the
picture has no gaps between its rows and no glyph a font could draw badly.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

WIDTH = 36

# mIRC's sixteen colours, by the letter a drawing uses for each.
PALETTE = {
    ".": "01",  # black, the panel
    "W": "00",  # white
    "B": "02",  # navy
    "G": "03",  # green
    "R": "04",  # red
    "M": "05",  # maroon / brown
    "P": "06",  # purple
    "O": "07",  # orange
    "Y": "08",  # yellow
    "L": "09",  # lime
    "T": "10",  # teal
    "C": "11",  # cyan
    "b": "12",  # blue
    "K": "13",  # pink
    "D": "14",  # grey
    "S": "15",  # silver
}

# The DOOM pilot's letters: five rows, vertical strokes two columns wide, one
# column a pixel, so the words read at a glance in a 36-column panel.
FONT = {
    "A": [".####.", "##..##", "######", "##..##", "##..##"],
    "B": ["#####.", "##..##", "#####.", "##..##", "#####."],
    "C": [".#####", "##....", "##....", "##....", ".#####"],
    "D": ["#####.", "##..##", "##..##", "##..##", "#####."],
    "E": ["######", "##....", "####..", "##....", "######"],
    "F": ["######", "##....", "####..", "##....", "##...."],
    "H": ["##..##", "##..##", "######", "##..##", "##..##"],
    "I": ["######", "..##..", "..##..", "..##..", "######"],
    "K": ["##..##", "##.##.", "####..", "##.##.", "##..##"],
    "L": ["##....", "##....", "##....", "##....", "######"],
    "M": ["##...##", "###.###", "##.#.##", "##...##", "##...##"],
    "O": [".####.", "##..##", "##..##", "##..##", ".####."],
    "Q": [".####.", "##..##", "##..##", "##.##.", ".##.##"],
    "R": ["#####.", "##..##", "#####.", "##.##.", "##..##"],
    "S": [".#####", "##....", ".####.", "....##", "#####."],
    "U": ["##..##", "##..##", "##..##", "##..##", ".####."],
    "W": ["##...##", "##...##", "##.#.##", "###.###", "##...##"],
    "X": ["##..##", ".####.", "..##..", ".####.", "##..##"],
    "3": ["#####.", "....##", "..###.", "....##", "#####."],
    # The roman numeral two, as QUAKE II writes it.
    "Ⅱ": ["##..##", "##..##", "##..##", "##..##", "##..##"],
}

BLANK = "."


def _paint(row: str) -> str:
    """One row of cells, WIDTH wide, as colour runs."""
    if len(row) <= WIDTH // 2:
        row = row.center(WIDTH // 2, BLANK)
        row = "".join(cell * 2 for cell in row)
    else:
        row = row.center(WIDTH, BLANK)
    if len(row) != WIDTH:
        raise ValueError(f"a row is {len(row)} cells wide, more than {WIDTH}: {row!r}")
    out, i = [], 0
    while i < WIDTH:
        j = i
        while j < WIDTH and row[j] == row[i]:
            j += 1
        colour = PALETTE[row[i]]
        out.append(f"\\c{colour},{colour}" + " " * (j - i))
        i = j
    return "".join(out) + "\\o"


def pixels(rows: list[str]) -> list[str]:
    return [_paint(row) for row in rows]


def blank() -> str:
    return _paint("")


def text(colour: str, words: str) -> str:
    if len(words) > WIDTH:
        raise ValueError(f"{words!r} is {len(words)} columns, more than {WIDTH}")
    return f"\\c{PALETTE[colour]},01{words.center(WIDTH)}\\o"


def logo(words: str, colours: str) -> list[str]:
    """Words in FONT, a column between letters, a row of colours top to bottom."""
    rows = []
    for k in range(5):
        cells = BLANK.join(FONT[ch][k] if ch != " " else BLANK * 3 for ch in words)
        rows.append(cells.replace("#", colours[k]))
    return [_paint(row) for row in rows]


def picture(*parts) -> list[str]:
    """A panel: a black row above and below, the parts in between."""
    rows = [blank()]
    for part in parts:
        rows.extend(part if isinstance(part, list) else [part])
    rows.append(blank())
    return rows


def sudoku_grid() -> list[str]:
    """Nine by nine cells in three-by-three boxes ruled in grey, some filled."""
    filled = {(0, 1), (0, 5), (1, 3), (1, 7), (2, 0), (2, 6), (3, 4), (4, 2), (4, 8),
              (5, 5), (6, 1), (6, 7), (7, 3), (8, 0), (8, 6)}
    rule = "D" * 13
    rows = [rule]
    for r in range(9):
        row = "D"
        for c in range(9):
            row += "b" if (r, c) in filled else "W"
            if c % 3 == 2:
                row += "D"
        rows.append(row)
        if r % 3 == 2:
            rows.append(rule)
    return pixels(rows)


# ── The drawings ────────────────────────────────────────────────────────────
# Each room: the bot that greets in it, and its picture.

def doom() -> list[str]:
    # The DOOM pilot, as it was approved: its letters one column a cell, with a
    # gap between them, in a fire gradient, and flames under them.
    d = ["######.", "##...##", "##...##", "##...##", "######."]
    o = [".#####.", "##...##", "##...##", "##...##", ".#####."]
    m = ["##.....##", "###...###", "##.#.#.##", "##..#..##", "##.....##"]
    rows = []
    for k, colour in enumerate("YYORM"):
        rows.append(".".join(g[k] for g in (d, o, o, m)).replace("#", colour))
    return [
        blank(),
        *[_paint(r) for r in rows],
        _paint("..R...O..R....R..O...R..O....R..O.."),
        _paint(".RMR.ROR.RMR.RORMR.RMRORMR.RMR.RORM"),
        blank(),
        text("S", "KNEE-DEEP IN THE DEAD"),
        text("D", "nine levels · 1993 · id Software"),
        blank(),
    ]


ROOMS: dict[str, tuple[str, list[str]]] = {
    # ── The server's own rooms ──
    "#lobby": ("Patches", picture(
        pixels([
            "....MMMMMMMMMM....",
            "....MOOOOOOOOM....",
            "....MOOOOOOOOM....",
            "..MMMOOOOOOOOMMM..",
            "..MOOMMMMMMMMOOM..",
            "..MOOOOOOOOOOOOM..",
            "..MMMMMMMMMMMMMM..",
            "...MM........MM...",
        ]),
        blank(),
        text("Y", "THE LOBBY"),
        text("D", "pull up a chair, the pixels are warm"),
    )),
    "#trivia": ("Wanda", picture(
        pixels([
            ".....YYYYYYY......",
            "....YY.....YY.....",
            "...........YY.....",
            "..........YY......",
            "........YYY.......",
            "........YY........",
            "..................",
            "........YY........",
        ]),
        blank(),
        text("Y", "TRIVIA"),
        text("D", "six categories · !Wanda trivia start"),
    )),
    "#arcade": ("Pixel", picture(
        pixels([
            "....PPPPPPPPPP....",
            "....PKKKKKKKKP....",
            "....PPPPPPPPPP....",
            "....PBBBBBBBBP....",
            "....PBBL..LBBP....",
            "....PBLLLLLLBP....",
            "....PBL.LL.LBP....",
            "....PBBBBBBBBP....",
            "...PPPPPPPPPPPP...",
            "...PPPRPPPPYPYPP..",
            "...PPPPPPPPPPPP...",
            "....PPPPPPPPPP....",
        ]),
        blank(),
        text("K", "THE ARCADE"),
        text("D", "18 classics in your browser"),
    )),
    "#retro": ("Pixel", picture(
        pixels([
            "...BBBBBBBBBBBBB..",
            "...BB.SSSSSS..BB..",
            "...BB.SS.DSS..BB..",
            "...BB.SSSSSS..BB..",
            "...BBBBBBBBBBBBB..",
            "...BBWWWWWWWWWBB..",
            "...BBWDDDDDDDWBB..",
            "...BBWWWWWWWWWBB..",
            "...BBBBBBBBBBBBB..",
        ]),
        blank(),
        text("C", "RETRO COMPUTING"),
        text("D", "if it booted from a floppy"),
    )),
    # The DOS Prompt: a beige PC at its prompt, under the banner's blue bar,
    # the case below with its floppy drive and lights.
    "#dos": ("Pixel", picture(
        pixels([
            "..SSSSSSSSSSSSSS..",
            "..S............S..",
            "..S.bbbbbbbbbb.S..",
            "..S............S..",
            "..S.W..........S..",
            "..S..W.........S..",
            "..S.W..LL......S..",
            "..S............S..",
            "..SSSSSSSSSSSSSS..",
            "......DDDDDD......",
            ".SSSSSSSSSSSSSSSS.",
            ".SS......SDSDLSYS.",
            ".SSSSSSSSSSSSSSSS.",
        ]),
        blank(),
        logo("DOS", "bbCCW"),
        blank(),
        text("S", "FREEDOS IN YOUR BROWSER"),
        text("D", "/dos · games, GEM, Pascal, C"),
    )),
    # ReactOS: a dark monitor on its desktop of a blue planet among stars,
    # the green Start button and the taskbar along the bottom.
    "#reactos": ("Pixel", picture(
        pixels([
            "..DDDDDDDDDDDDDD..",
            "..D.W....bbb..WD..",
            "..D.....bbbbb..D..",
            "..D....bbGGbbb.D..",
            "..D.W..bbbbGGb.D..",
            "..D.....bbbbb..D..",
            "..D..........W.D..",
            "..DLLDDDDDDDDDSD..",
            "..DDDDDDDDDDDDDD..",
            "......DDDDDD......",
            "....DDDDDDDDDD....",
        ]),
        blank(),
        text("C", "REACTOS IN YOUR BROWSER"),
        text("S", "a free system for Windows programs"),
        text("D", "/reactos · Solitaire, Paint, WordPad"),
    )),
    # KolibriOS: a navy floppy, its silver shutter at the top and on its
    # label a hummingbird (a kolibri) with a red beak.
    "#kolibrios": ("Pixel", picture(
        pixels([
            "..BBBBBBBBBBBBBB..",
            "..BBSSSSSSDSSSBB..",
            "..BBSSSSSSDSSSBB..",
            "..BBBBBBBBBBBBBB..",
            "..BBWWWWWWWWWWBB..",
            "..BBWCCWWWWLLWBB..",
            "..BBWWCCGGLLRWBB..",
            "..BBWWWGGGWWWWBB..",
            "..BBWWGWWWWWWWBB..",
            "..BBWWWWWWWWWWBB..",
            "..BBBBBBBBBBBBBB..",
        ]),
        blank(),
        text("C", "KOLIBRIOS IN YOUR BROWSER"),
        text("S", "a whole system on one floppy"),
        text("D", "/kolibrios · Tetris, demos, Animage"),
    )),
    # RISC OS: its grey desktop on a monitor, a window with the cream title
    # bar, and the icon bar along the bottom with its coloured icons.
    "#riscos": ("Pixel", picture(
        pixels([
            "..SSSSSSSSSSSSSS..",
            "..SDDDDDDDDDDDDS..",
            "..SDYYYYYYYYDDDS..",
            "..SDWWWWWWWWDDDS..",
            "..SDWBBWBBWWDDDS..",
            "..SDWWWWWWWWDDDS..",
            "..SDDDDDDDDDDDDS..",
            "..SWWWWWWWWWWWWS..",
            "..SWBWWWWWRYLBWS..",
            "..SSSSSSSSSSSSSS..",
        ]),
        blank(),
        text("C", "RISC OS IN YOUR BROWSER"),
        text("S", "the Acorn desktop of the 1990s"),
        text("D", "/riscos · Draw, Paint, Meteors"),
    )),
    # The Atari ST: its green GEM desktop, the white menu bar along the top,
    # two floppy-disk icons and the trash.
    "#atarist": ("Pixel", picture(
        pixels([
            "..DDDDDDDDDDDDDD..",
            "..DWWWWWWWWWWWWD..",
            "..DGGGGGGGGGGGGD..",
            "..DGWWGGGWWGGGGD..",
            "..DGWDGGGWDGGGGD..",
            "..DGWWGGGWWGGGGD..",
            "..DGGGGGGGGGGGGD..",
            "..DGWGGGGGGGGWWD..",
            "..DGGGGGGGGGGGGD..",
            "..DDDDDDDDDDDDDD..",
        ]),
        blank(),
        text("C", "ATARI ST IN YOUR BROWSER"),
        text("S", "free games and demos, on EmuTOS"),
        text("D", "/atarist · Uranus Lander, Nova"),
    )),
    # Damn Small Linux: its CD, the penguin standing in front of it.
    "#dsl": ("Pixel", picture(
        pixels([
            "......DDDDDD......",
            "....DDSSSSSSDD....",
            "...DSSCCSSSSSSD...",
            "..DSSKKSSSS.....D.",
            "..DSSSS..SS.WW..D.",
            "..DSSSS..SS.YY..D.",
            "..DSSSSSSSS.WW..D.",
            "...DSSSSSSS.WW.D..",
            "....DDSSSSSYYYY...",
            "......DDDDDD......",
        ]),
        blank(),
        text("C", "DAMN SMALL LINUX"),
        text("S", "a whole Linux desktop in 50 MB"),
        text("D", "/dsl · Solitaire, mtPaint, Ted"),
    )),
    # The PDP-11/70: its front panel, the rows of lights over the red and
    # purple switches.
    "#pdp11": ("Pixel", picture(
        pixels([
            "..SSSSSSSSSSSSSS..",
            "..SDDDDDDDDDDDDS..",
            "..SDPPPPPPPPPPDS..",
            "..SDRDRDDRRDRDDS..",
            "..SDDRDRDDDRDRDS..",
            "..SDRRPPRRPPRRDS..",
            "..SDDDDDDDDDDDDS..",
            "..SSSSSSSSSSSSSS..",
            "..SDDDDDDDDDDDDS..",
            "..SSSSSSSSSSSSSS..",
        ]),
        blank(),
        text("C", "PDP-11 IN YOUR BROWSER"),
        text("S", "Unix V5 (1974) and 2.11BSD"),
        text("D", "/pdp11 · Adventure, Zork, cc"),
    )),
    "#tech": ("Murphy", picture(
        pixels([
            ".....R...O..R.....",
            "....ROR.ROR.ROR...",
            "....RYOROYORYOR...",
            "...DDDDDDDDDDDD...",
            "...D.LL.....R.D...",
            "...DDDDDDDDDDDD...",
            "...D.LL.....L.D...",
            "...DDDDDDDDDDDD...",
            "...D.LL.....L.D...",
            "...DDDDDDDDDDDD...",
        ]),
        blank(),
        text("O", "TECH TALK"),
        text("D", "hardware, self-hosting, war stories"),
    )),
    "#news": ("Gazeta", picture(
        pixels([
            "..WWWWWWWWWWWWWW..",
            "..WDDDDDDDDDDDDW..",
            "..WWWWWWWWWWWWWW..",
            "..WbbbbbWDDDDDDW..",
            "..WbbbbbWWWWWWWW..",
            "..WbbbbbWDDDDDDW..",
            "..WWWWWWWWWWWWWW..",
            "..WDDDDDDWDDDDDW..",
            "..WWWWWWWWWWWWWW..",
            "..WDDDDDDWDDDDDW..",
            "..WWWWWWWWWWWWWW..",
        ]),
        blank(),
        text("W", "NEWS"),
        text("D", "headlines, pulled from the feeds"),
    )),
    "#help": ("Harold", picture(
        pixels([
            "......RRRRRR......",
            "....RRRRRRRRRR....",
            "...WWRR....RRWW...",
            "...WW........WW...",
            "...WW........WW...",
            "...WW........WW...",
            "...WWRR....RRWW...",
            "....RRRRRRRRRR....",
            "......RRRRRR......",
        ]),
        blank(),
        text("R", "HELP"),
        text("D", "lost? ask here, or type /help"),
    )),
    "#foss": ("Freeman", picture(
        pixels([
            "......DDDDDD......",
            ".....DDDDDDDD.....",
            ".....DWWDDWWD.....",
            ".....DW.DD.WD.....",
            ".....DDYYYYDD.....",
            "....DDWWYYWWDD....",
            "....DWWWWWWWWD....",
            "...DDWWWWWWWWDD...",
            "....DWWWWWWWWD....",
            "....YYYDDDDYYY....",
        ]),
        blank(),
        text("L", "FREE SOFTWARE"),
        text("D", "releases, kernels, distros"),
    )),
    "#security": ("Cassandra", picture(
        pixels([
            "......SSSSSS......",
            ".....SS....SS.....",
            ".....SS....SS.....",
            ".....SS....SS.....",
            "....YYYYYYYYYY....",
            "....YYYYYYYYYY....",
            "....YYYY..YYYY....",
            "....YYYY..YYYY....",
            "....YYYYYYYYYY....",
            "....YYYYYYYYYY....",
        ]),
        blank(),
        text("Y", "SECURITY"),
        text("D", "read the advisory before you patch"),
    )),
    "#ai": ("Ada", picture(
        pixels([
            "........RR........",
            "........DD........",
            "....SSSSSSSSSS....",
            "....S.CC..CC.S....",
            "....S.CC..CC.S....",
            "....S........S....",
            "....S.LLLLLL.S....",
            "....SSSSSSSSSS....",
            "......SSSSSS......",
        ]),
        blank(),
        text("C", "MACHINE LEARNING"),
        text("D", "arXiv preprints and model releases"),
    )),
    "#science": ("Curie", picture(
        pixels([
            "..W...........W...",
            ".......OOOO.......",
            ".....OOOOOOOO.....",
            "..SS.OOOOOOOO.SS..",
            "....SSSSSSSSSS....",
            ".....OOOOOOOO.....",
            ".......OOOO.......",
            "W..............W..",
        ]),
        blank(),
        text("O", "SCIENCE"),
        text("D", "astrophysics, NASA and discoveries"),
    )),
    "#anime": ("Yuki", picture(
        pixels([
            "........KK........",
            ".......KKKK.......",
            "..KKK..KKKK..KKK..",
            "..KKKK..KK..KKKK..",
            "...KKKK.YY.KKKK...",
            ".......YYYY.......",
            "....KKK.YY.KKK....",
            "...KKKK....KKKK...",
            "...KKK......KKK...",
        ]),
        blank(),
        text("K", "ANIME"),
        text("D", "news and episodes as they land"),
    )),
    # ── The Retro Games rooms ──
    "#hex-pong": ("Scoreboard", picture(
        pixels([
            "..................",
            ".CC......D........",
            ".CC...............",
            ".CC......D...W....",
            ".CC...............",
            ".........D......KK",
            "................KK",
            ".........D......KK",
            "................KK",
        ]),
        blank(),
        text("C", "HEX PONG"),
        text("D", "first to 11 · win by 2"),
    )),
    "#light-trails": ("Scoreboard", picture(
        pixels([
            "..................",
            ".CCCCCCCCCC.......",
            "..........C.......",
            "..........C..OOOO.",
            "..........CW.O....",
            ".............O....",
            ".OOOOOOOOOOOOO....",
            "..................",
        ]),
        blank(),
        text("C", "LIGHT TRAILS"),
        text("D", "trap your rival, never hit a trail"),
    )),
    "#pixel-tanks": ("Scoreboard", picture(
        pixels([
            "DDDDDDDDDDDDDDDDDD",
            "D................D",
            "D..GGGGGGG.......D",
            "D..LGGGGGL.......D",
            "D..LGGLLGGGGGGG..D",
            "D..LGGGGGL.......D",
            "D..GGGGGGG...W...D",
            "D................D",
            "DDDDDDDDDDDDDDDDDD",
        ]),
        blank(),
        text("L", "PIXEL TANKS"),
        text("D", "shots bounce off the first wall"),
    )),
    "#star-duel": ("Scoreboard", picture(
        pixels([
            "..W..........W....",
            "..................",
            ".CC............KK.",
            ".CCCC...Y....KKKK.",
            ".CC............KK.",
            "........W.........",
            "W.............W...",
        ]),
        blank(),
        text("C", "STAR DUEL"),
        text("D", "thrust, rotate, fire · first to 7"),
    )),
    "#gravity-well": ("Scoreboard", picture(
        pixels([
            ".....D.D.D.D......",
            "...D..........D...",
            "..D.....YY.....D..",
            "..D...YYYYYY...D..",
            "..D...YYYYYY...C..",
            "..D.....YY.....D..",
            "...D..........D...",
            ".....D.D.D.D......",
        ]),
        blank(),
        text("Y", "GRAVITY WELL"),
        text("D", "slingshot round the star, not in"),
    )),
    "#debris-field": ("Scoreboard", picture(
        pixels([
            "..MM.........DD...",
            ".MMMM.......DDDD..",
            "..MM...C.....DD...",
            ".......CCC........",
            "..DDD..C.....MMM..",
            ".DDDDD......MMMMM.",
            "..DDD........MMM..",
        ]),
        blank(),
        text("S", "DEBRIS FIELD"),
        text("D", "use the rocks for cover"),
    )),
    "#block-breakers": ("Scoreboard", picture(
        pixels([
            "....CCCCCCCCCC....",
            "..................",
            "RR.OO.YY.LL.bb.KK.",
            ".KK.RR.OO.YY.LL.bb",
            "..................",
            ".........W........",
            "..................",
            "....CCCCCCCCCC....",
        ]),
        blank(),
        text("O", "BLOCK BREAKERS"),
        text("D", "two paddles, one wall of bricks"),
    )),
    "#hex-warlords": ("Scoreboard", picture(
        pixels([
            "R.R.R........b.b.b",
            "RRRRR........bbbbb",
            "RYYRR....O...bbYYb",
            "RRRRR...OYO..bbbbb",
            "RRRRR....O...bbbbb",
        ]),
        blank(),
        text("O", "HEX WARLORDS"),
        text("D", "last king standing wins"),
    )),
    "#hex-raid": ("Scoreboard", picture(
        pixels([
            "DDDDDLLLLLLLLDDDDD",
            "DDDDLLLLLLLLLLDDDD",
            "DDDDLLLLWLLLLLDDDD",
            "DDDLLLLWWWLLLLLDDD",
            "DDDLLLLLWLLLLLLDDD",
            "DDDDLLLLLLRRLLDDDD",
            "DDDDDLLLLLLLLDDDDD",
        ]),
        blank(),
        text("L", "HEX RAID"),
        text("D", "race the canal, steal the fuel"),
    )),
    "#hex-boxing": ("Scoreboard", picture(
        pixels([
            "..................",
            "..RRRR......bbbb..",
            ".RRRRRR....bbbbbb.",
            ".RRRRRR....bbbbbb.",
            ".RRRRR......bbbbb.",
            "..WWW........WWW..",
        ]),
        blank(),
        text("R", "HEX BOXING"),
        text("D", "best of 3 rounds · KO or points"),
    )),
    "#hex-outlaw": ("Scoreboard", picture(
        pixels([
            "..............YY..",
            "........GG...YYYY.",
            "...GG...GG....YY..",
            "...GG...GG...GG...",
            "...GGGGGGG...GG...",
            "........GGGGGGG...",
            "........GG........",
            "OOOOOOOOOOOOOOOOOO",
        ]),
        blank(),
        text("O", "HEX OUTLAW"),
        text("D", "two gunslingers, one cactus"),
    )),
    "#hex-invaders": ("Scoreboard", picture(
        pixels([
            "....L........L....",
            ".....L......L.....",
            "....LLLLLLLLLL....",
            "...LL.LLLLLL.LL...",
            "..LLLLLLLLLLLLLL..",
            "..L.LLLLLLLLLL.L..",
            "..L.L........L.L..",
            ".....LL....LL.....",
        ]),
        blank(),
        text("L", "HEX INVADERS"),
        text("D", "your kills land on your rival"),
    )),
    "#hex-enduro": ("Scoreboard", picture(
        pixels([
            "CCCCCCCCCCCCCCCCCC",
            "CCCCCCCCCCCCCCCCCC",
            "GGGGGGGG..GGGGGGGG",
            "GGGGGGG....GGGGGGG",
            "GGGGGG...W..GGGGGG",
            "GGGGG........GGGGG",
            "GGGG..RRRR....GGGG",
            "GGG...R..R.....GGG",
        ]),
        blank(),
        text("R", "HEX ENDURO"),
        text("D", "day, snow, fog and night"),
    )),
    "#hex-tennis": ("Scoreboard", picture(
        pixels([
            "WWWWWWWWWWWWWWWWWW",
            "WGGGGGGGGSGGGGGGGW",
            "WGGRGGGGGSGGGGGGGW",
            "WGGRGGGGGSGGGGYGGW",
            "WWWWWWWWWSWWWWWWWW",
            "WGGGGGGGGSGGGbGGGW",
            "WGGGGGGGGSGGGbGGGW",
            "WWWWWWWWWWWWWWWWWW",
        ]),
        blank(),
        text("L", "HEX TENNIS"),
        text("D", "a full set, tiebreak at 6-6"),
    )),
    "#hex-skiing": ("Scoreboard", picture(
        pixels([
            "WWWWWWWWWWWWWWWWWW",
            "WRWWWWWWWWWWWWWbWW",
            "WRWWWWWWOWWWWWWbWW",
            "WWWWWWWKKKWWWWWWWW",
            "WWWWWWWWKWWWWWWWWW",
            "WWWWWWDDWDDWWWWWWW",
            "WWWWWWWWWWWWWLWWWW",
            "WWWWWWWWWWWWLLLWWW",
            "WWWWWWWWWWWWWMWWWW",
        ]),
        blank(),
        text("C", "HEX SKIING"),
        text("D", "slalom gates, outrun the avalanche"),
    )),
    "#hex-frost": ("Scoreboard", picture(
        pixels([
            "..................",
            "......WWWWWW......",
            "....WWSWWSWWWW....",
            "...WWWWWSWWWWWW...",
            "...WSWW....WWSW...",
            "...WWWW....WWWW...",
            "bbbbbbbbbbbbbbbbbb",
            "bbCCCbbbbCCCbbbCCC",
            "bbbbbbbbbbbbbbbbbb",
        ]),
        blank(),
        text("C", "HEX FROST"),
        text("D", "build your igloo, steal the ice"),
    )),
    "#hex-hockey": ("Scoreboard", picture(
        pixels([
            "WWWWbWWWWRWWWWbWWW",
            "WWWWbWWWWRWWWWbWRR",
            "WWWWbWWMWRWWWWbWRW",
            "WWWWbWWWMRWWW.bWRW",
            "WWWWbWWWMMMWWWbWRW",
            "WWWWbWWWWRWWWWbWRR",
            "WWWWbWWWWRWWWWbWWW",
        ]),
        blank(),
        text("C", "HEX HOCKEY"),
        text("D", "3 periods, your goalie at your back"),
    )),
    "#hex-jungle": ("Scoreboard", picture(
        pixels([
            "GGGLGGGGGGGGGLGGGG",
            "GLGGGGLGGGGLGGGGLG",
            "..MM...G....MM....",
            "..MM...G....MM....",
            "..MM...G.O..MM.YY.",
            "..MM.....OOOMM.YY.",
            "..MM....O...MM....",
            "OOOOOObbbbbbOOOOOO",
            "OOOOOObGGGGbOOOOOO",
        ]),
        blank(),
        text("L", "HEX JUNGLE"),
        text("D", "32 treasures in twenty minutes"),
    )),
    "#hex-solitaire": ("Scoreboard", picture(
        pixels([
            "..WWWWWWW.WWWWWWW.",
            "..WWWWWWW.WWWWWWW.",
            "..WRRWRRW.WWW.WWW.",
            "..WRRRRRW.WW...WW.",
            "..WWRRRWW.W.....W.",
            "..WWWRWWW.WWW.WWW.",
            "..WWWWWWW.WWWWWWW.",
            "..WWWWWWW.WWWWWWW.",
        ]),
        blank(),
        text("L", "HEX SOLITAIRE"),
        text("D", "Klondike, from the ace to the king"),
    )),
    "#hex-freecell": ("Scoreboard", picture(
        pixels([
            ".DDD.DDD.DDD.DDD..",
            ".D.D.D.D.D.D.D.D..",
            ".DDD.DDD.DDD.DDD..",
            "..................",
            ".WWW.WWW.WWW.WWW..",
            ".WRW.W.W.WRW.W.W..",
            ".WWW.WWW.WWW.WWW..",
            ".WWW.WWW.WWW.WWW..",
        ]),
        blank(),
        text("L", "HEX FREECELL"),
        text("D", "every card face up from the start"),
    )),
    "#hex-spider": ("Scoreboard", picture(
        pixels([
            "........S.........",
            "........S.........",
            "...S...DDD...S....",
            "....S.DDDDD.S.....",
            "..SSSSDRRRDSSSS...",
            "....S.DDDDD.S.....",
            "...S...DDD...S....",
        ]),
        blank(),
        text("S", "HEX SPIDER"),
        text("D", "king down to ace, eight suits away"),
    )),
    "#hex-mines": ("Scoreboard", picture(
        pixels([
            "SSSSSSSSSSSSSSSSSS",
            "SSSSSSS.SSSSSSRSSS",
            "SSSS.S...S.SSSRRSS",
            "SSSSS.....SSSSRRRS",
            "SSS...W.....SSDSSS",
            "SSSSS.......SSDSSS",
            "SSSS.S...S.SSDDDSS",
            "SSSSSSS.SSSSSSSSSS",
        ]),
        blank(),
        text("S", "HEX MINES"),
        text("D", "a 9x9 field with 10 mines hiding"),
    )),
    "#hex-sudoku": ("Scoreboard", picture(
        sudoku_grid(),
        blank(),
        text("C", "HEX SUDOKU"),
        text("D", "1 to 9, once in every row"),
    )),
    "#hex-blocks": ("Scoreboard", picture(
        pixels([
            "......YY..........",
            "....YYYYYY........",
            "..................",
            "..............bb..",
            "bb..KK......bbbb..",
            "bbKKKKLL..CCbbOO..",
            "bbbbLLLLCCCCOOOOKK",
        ]),
        blank(),
        text("Y", "HEX BLOCKS"),
        text("D", "the Marathon and the 40-row Sprint"),
    )),
    "#retro-games": ("Scoreboard", picture(
        pixels([
            "....YYYYYYYYYY....",
            "..YYYYYYYYYYYYYY..",
            "..Y.YYYYYYYYYY.Y..",
            "...YYYYYYYYYYYY...",
            ".....YYYYYYYY.....",
            ".......YYYY.......",
            "........YY........",
            "......OOOOOO......",
            ".....OOOOOOOO.....",
        ]),
        blank(),
        text("Y", "RETRO GAMES"),
        text("D", "every match as it finishes"),
    )),
    # ── The arcade rooms ──
    "#doom-shareware": ("Pixel", doom()),
    "#freedoom1": ("Pixel", picture(
        logo("FREE", "CCbbB"),
        blank(),
        logo("DOOM", "CCbbB"),
        blank(),
        text("C", "PHASE 1"),
        text("D", "made by the Freedoom project"),
    )),
    "#freedoom2": ("Pixel", picture(
        logo("FREE", "LLGGG"),
        blank(),
        logo("DOOM", "LLGGG"),
        blank(),
        text("L", "PHASE 2"),
        text("D", "made by the Freedoom project"),
    )),
    "#freedm": ("Pixel", picture(
        logo("FREE", "KKPPP"),
        blank(),
        logo("DM", "KKPPP"),
        blank(),
        text("K", "DEATHMATCH"),
        text("D", "arenas from the Freedoom project"),
    )),
    "#chex-quest": ("Pixel", picture(
        pixels([
            "....OO..OO..OO....",
            "...OOOOOOOOOOOO...",
            "....OO..OO..OO....",
            "...OOOOOOOOOOOO...",
            "....OO..OO..OO....",
            "...OOOOOOOOOOOO...",
            "....OO..OO..OO....",
        ]),
        blank(),
        text("O", "CHEX QUEST"),
        text("D", "the cereal-box shooter · 1996"),
    )),
    "#hacx": ("Pixel", picture(
        logo("HACX", "CCTKK"),
        blank(),
        text("K", "TWITCH 'N KILL"),
        text("D", "a cyberpunk shooter, free"),
    )),
    "#rekkr": ("Pixel", picture(
        pixels([
            "S................S",
            "SS..............SS",
            ".SS...SSSSSS...SS.",
            "..SSSSSSSSSSSSSS..",
            "....SSSSSSSSSS....",
            "....SS..SS..SS....",
            "....SS..SS..SS....",
            "....SSSSSSSSSS....",
        ]),
        blank(),
        logo("REKKR", "YYOOM"),
        blank(),
        text("D", "a Viking's DOOM · Cacoward 2018"),
    )),
    "#quake-shareware": ("Pixel", picture(
        logo("QUAKE", "OOMMM"),
        blank(),
        text("O", "DIMENSION OF THE DOOMED"),
        text("D", "id Software · 1996"),
    )),
    "#librequake": ("Pixel", picture(
        logo("LIBRE", "LLTTT"),
        blank(),
        logo("QUAKE", "LLTTT"),
        blank(),
        text("D", "free levels, art and sounds"),
    )),
    "#quake2-shareware": ("Pixel", picture(
        logo("QUAKE", "YYOOM"),
        blank(),
        logo("Ⅱ", "YYOOM"),
        blank(),
        text("O", "THE DEMO"),
        text("D", "id Software · 1997"),
    )),
    "#wolfenstein-3d": ("Pixel", picture(
        logo("WOLF", "SSDDD"),
        blank(),
        logo("3D", "RRRMM"),
        blank(),
        text("S", "ESCAPE FROM CASTLE WOLFENSTEIN"),
        text("D", "id Software · 1992"),
    )),
    "#halflife-uplink": ("Pixel", picture(
        pixels([
            ".....OOO..........",
            ".......OO.........",
            "........OO........",
            ".......OOOO.......",
            "......OO..OO......",
            ".....OO....OO.....",
            "....OO......OOOO..",
        ]),
        blank(),
        text("O", "HALF-LIFE: UPLINK"),
        text("D", "Valve's free demo · 1999"),
    )),
    "#scummvm-bass": ("Pixel", picture(
        pixels([
            "BBBBBBBBBBBBBBBBBB",
            "BBBDDBBBBBBBBDDBBB",
            "BBBDYBBDDDBBBDYBBB",
            "BDDDDBBDYDBBDDDDBB",
            "BDYDDDBDDDDBDYDDDB",
            "BDDDYDDDDYDDDDDYDB",
            "DDYDDDDYDDDDYDDDDD",
            "DDDDDDDDDDDDDDDDDD",
        ]),
        blank(),
        text("S", "BENEATH A STEEL SKY"),
        text("D", "Revolution Software · 1994"),
    )),
    "#scummvm-drascula": ("Pixel", picture(
        pixels([
            "............YYYY..",
            "...........YYYYYY.",
            "...........YYYYYY.",
            "PP....P..P..YYYY..",
            "PPPP..PPPP....PPPP",
            ".PPPPPPPPPPPPPPPP.",
            "...PPPP....PPPP...",
            "....P........P....",
        ]),
        blank(),
        text("K", "DRASCULA"),
        text("D", "The Vampire Strikes Back · 1996"),
    )),
    "#scummvm-dreamweb": ("Pixel", picture(
        pixels([
            ".D....D.....D...D.",
            "...DDDDDDDD...D...",
            ".D.DRRRRRRD.D...D.",
            "...DDDDDDDD.....DD",
            "...DYD.DYDD.DDDDDD",
            "...DDD.DDDD.DYDDYD",
            "...DYD.DDYD.DDDDDD",
            "DDDDDDDDDDDDDDDDDD",
        ]),
        blank(),
        text("R", "DREAMWEB"),
        text("D", "Creative Reality · 1994"),
    )),
    "#scummvm-fotaq": ("Pixel", picture(
        pixels([
            "CCCCCCCCCCCCCCCCCC",
            "CCCCCCWCCCCCCCCCCC",
            "CCWWWWWWWWWWCCCCCC",
            "CCCCCWWWCCCCCCCCCC",
            "CCCCCCCCCCCCCCCCCC",
            "GGGGGGGGGGGGGGGGGG",
            "GGGLGGGbbbbGGGLGGG",
            "GGGGGbbbbbbbbGGGGG",
        ]),
        blank(),
        text("C", "FLIGHT OF THE AMAZON QUEEN"),
        text("D", "a comic jungle adventure · 1995"),
    )),
    "#scummvm-lure": ("Pixel", picture(
        pixels([
            ".........R........",
            ".........RR.......",
            ".........D........",
            "......D.DDD.D.....",
            "......DDDDDDD.....",
            "......DDDYDDD.....",
            "......DDDDDDD.....",
            "......DDD.DDD.....",
            "GGGGGGDDD.DDDGGGGG",
        ]),
        blank(),
        text("Y", "LURE OF THE TEMPTRESS"),
        text("D", "Revolution Software · 1992"),
    )),
    "#scummvm-soltys": ("Pixel", picture(
        pixels([
            "........YY........",
            "......YYYYYY......",
            "....YYYYYYYYYY....",
            "..YYYYYYYYYYYYYY..",
            "...WWWWWWWWWWWW...",
            "...WWbbWWWWRRWW...",
            "...WWbbWWWWRRWW...",
            "...WWWWWWWWRRWW...",
            "GGGGGGGGGGGGGGGGGG",
        ]),
        blank(),
        text("Y", "SOŁTYS"),
        text("D", "a Polish village comedy · 1995"),
    )),
}

# ── The language scripts ────────────────────────────────────────────────────
# A language script's rooms are drawn from what the script already says about
# them: each gets two pictures, what the room is about (from its /cs category,
# or a closer drawing for a room whose subject a category is too broad for)
# under its own name, then the flag the chat draws beside the language. No
# words beyond the room's name, so nothing in a Polish room reads as English.


def framed(rows: list[str]) -> list[str]:
    """A flag inside a one-cell grey frame, so a black stripe still shows."""
    width = len(rows[0])
    for row in rows:
        if len(row) != width:
            raise ValueError(f"a flag's rows differ in width: {rows!r}")
    edge = "D" * (width + 2)
    return pixels([edge, *("D" + row + "D" for row in rows), edge])


def stripes(*bands: tuple[str, int], across: bool = True) -> list[str]:
    """A flag of stripes, 16 cells wide and 10 tall: (colour, size) bands,
    top to bottom when `across`, left to right otherwise."""
    if across:
        return [colour * 16 for colour, size in bands for _ in range(size)]
    row = "".join(colour * size for colour, size in bands)
    return [row] * 10


FLAGS = {
    "pt_BR": [
        "GGGGGGGYYGGGGGGG",
        "GGGGGYYYYYYGGGGG",
        "GGGYYYYbbYYYYGGG",
        "GYYYYYbbbbYYYYYG",
        "YYYYYbWWWbbYYYYY",
        "YYYYYbbbWWbYYYYY",
        "GYYYYYbbbbYYYYYG",
        "GGGYYYYbbYYYYGGG",
        "GGGGGYYYYYYGGGGG",
        "GGGGGGGYYGGGGGGG",
    ],
    "pt_PT": [
        "GGGGGGRRRRRRRRRR",
        "GGGGGGRRRRRRRRRR",
        "GGGGGGRRRRRRRRRR",
        "GGGGYYYYRRRRRRRR",
        "GGGYYRWYYRRRRRRR",
        "GGGYYWRYYRRRRRRR",
        "GGGGYYYYRRRRRRRR",
        "GGGGGGRRRRRRRRRR",
        "GGGGGGRRRRRRRRRR",
        "GGGGGGRRRRRRRRRR",
    ],
    "es": [
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "YYYYYYYYYYYYYYYY",
        "YYYMRYYYYYYYYYYY",
        "YYYRMYYYYYYYYYYY",
        "YYYYYYYYYYYYYYYY",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
    ],
    "fr": stripes(("b", 5), ("W", 6), ("R", 5), across=False),
    "de": stripes((".", 3), ("R", 4), ("Y", 3)),
    "it": stripes(("G", 5), ("W", 6), ("R", 5), across=False),
    "nl": stripes(("R", 3), ("W", 4), ("b", 3)),
    "pl": stripes(("W", 5), ("R", 5)),
    "ru": stripes(("W", 3), ("b", 4), ("R", 3)),
    "id": stripes(("R", 5), ("W", 5)),
    "ja": [
        "WWWWWWWWWWWWWWWW",
        "WWWWWWWWWWWWWWWW",
        "WWWWWWRRRRWWWWWW",
        "WWWWWRRRRRRWWWWW",
        "WWWWRRRRRRRRWWWW",
        "WWWWRRRRRRRRWWWW",
        "WWWWWRRRRRRWWWWW",
        "WWWWWWRRRRWWWWWW",
        "WWWWWWWWWWWWWWWW",
        "WWWWWWWWWWWWWWWW",
    ],
    "zh_hans": [
        "RRRRRRRRRRRRRRRR",
        "RRRYRRRRYRRRRRRR",
        "RYYYYYRRRRYRRRRR",
        "RRYYYRRRRRRRRRRR",
        "RRYRYRRRRRYRRRRR",
        "RRRRRRRRYRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
    ],
    "zh_hant": [
        "bbbbbbbbRRRRRRRR",
        "bbbWWbbbRRRRRRRR",
        "bbWWWWbbRRRRRRRR",
        "bbbWWbbbRRRRRRRR",
        "bbbbbbbbRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
    ],
}

# What a room is about, by its /cs category: a drawing and the colour of the
# room's name under it.
SUBJECTS = {
    "social": ("W", [
        ".WWWWWWWWWWW......",
        ".WWWWWWWWWWW......",
        ".WW.WW.WW.WW......",
        ".WWWWWWWWWWW......",
        "...WW...KKKKKKKKK.",
        "...W....K.KK.KK.K.",
        "........KKKKKKKKK.",
        "..............KK..",
        "...............K..",
    ]),
    "news": ("W", [
        "..WWWWWWWWWWWWWW..",
        "..WDDDDDDDDDDDDW..",
        "..WWWWWWWWWWWWWW..",
        "..WbbbbbWDDDDDDW..",
        "..WbbbbbWWWWWWWW..",
        "..WbbbbbWDDDDDDW..",
        "..WWWWWWWWWWWWWW..",
        "..WDDDDDDWDDDDDW..",
        "..WWWWWWWWWWWWWW..",
    ]),
    "tech": ("C", [
        "....S.S.S.S.S.....",
        "...DDDDDDDDDDD....",
        "..SDDDDDDDDDDDS...",
        "...DDDCCCCCDDD....",
        "..SDDDCCCCCDDDS...",
        "...DDDCCCCCDDD....",
        "..SDDDDDDDDDDDS...",
        "...DDDDDDDDDDD....",
        "....S.S.S.S.S.....",
    ]),
    "dev": ("L", [
        "SSSSSSSSSSSSSSSS",
        "SRSYSLSSSSSSSSSS",
        "S..............S",
        "S.L............S",
        "S..L...........S",
        "S.L..LLLL......S",
        "S..............S",
        "SSSSSSSSSSSSSSSS",
    ]),
    "money": ("Y", [
        "..YYYY........LL..",
        ".YYOOYY.......LL..",
        "..YYYY....LL..LL..",
        "..........LL..LL..",
        "......LL..LL..LL..",
        "..LL..LL..LL..LL..",
        "DDDDDDDDDDDDDDDDDD",
    ]),
    "science": ("O", [
        "..W...........W...",
        ".......OOOO.......",
        ".....OOOOOOOO.....",
        "..SS.OOOOOOOO.SS..",
        "....SSSSSSSSSS....",
        ".....OOOOOOOO.....",
        ".......OOOO.......",
        "W..............W..",
    ]),
    "sports": ("W", [
        "......WWWWWW......",
        "....WWWWDDWWWW....",
        "...WWWWDDDDWWWW...",
        "..WDDWWWDDWWWDDW..",
        "..WDWWWWWWWWWWDW..",
        "..WWWWDWWWWDWWWW..",
        "...WWDDDWWDDDWW...",
        "....WWWWWWWWWW....",
        "......WWWWWW......",
    ]),
    "culture": ("K", [
        "..YYYYYY..bbbbbb..",
        "..Y.YY.Y..b.bb.b..",
        "..YYYYYY..bbbbbb..",
        "..YY..YY..bbbbbb..",
        "...YYYY...bb..bb..",
        "....YY.....bbbb...",
    ]),
    "life": ("O", [
        ".....S..S..S......",
        "....S..S..S.......",
        "...WWWWWWWWW......",
        "...WMMMMMMMWWW....",
        "...WMMMMMMMW.W....",
        "...WWWWWWWWWWW....",
        "....WWWWWWW.......",
        "..SSSSSSSSSSS.....",
    ]),
    "security": ("Y", [
        "......SSSSSS......",
        ".....SS....SS.....",
        ".....SS....SS.....",
        "....YYYYYYYYYY....",
        "....YYYYYYYYYY....",
        "....YYYY..YYYY....",
        "....YYYY..YYYY....",
        "....YYYYYYYYYY....",
    ]),
    "ai": ("C", [
        "........RR........",
        "........DD........",
        "....SSSSSSSSSS....",
        "....S.CC..CC.S....",
        "....S........S....",
        "....S.LLLLLL.S....",
        "....SSSSSSSSSS....",
    ]),
}

# Rooms whose subject is narrower than their category says.
GAMEPAD = ("K", [
    "..PPPP......PPPP..",
    ".PPPPPPPPPPPPPPPP.",
    ".PPWPPPPPPPPPRPPP.",
    ".PWWWPPPPPPPYPRPP.",
    ".PPWPPPPPPPPPYPPP.",
    ".PPPPPP....PPPPPP.",
    "..PPPP......PPPP..",
])
CAR = ("R", [
    ".....RRRRRR.......",
    "....RCCRRCCR......",
    "..RRRRRRRRRRRRR...",
    ".RRRRRRRRRRRRRRY..",
    "..DD.......DD.....",
    "..DD.......DD.....",
])
CLAPPER = ("S", [
    "..DWDWDWDWDWDW....",
    "..WDWDWDWDWDWD....",
    "..................",
    "..SSSSSSSSSSSSSS..",
    "..SSSSSSSSSSSSSS..",
    "..SSSSSSSSSSSSSS..",
    "..SSSSSSSSSSSSSS..",
])
SUBJECT_OF_ROOM = {
    **{room: GAMEPAD for room in (
        "#spiele", "#videojuegos", "#jeuxvideo", "#gim", "#videogiochi", "#jp-games",
        "#gry", "#jogos", "#igry", "#cn-games", "#tw-games")},
    "#motor": CAR,
    "#auto": CAR,
    "#cine": CLAPPER,
    "#film": CLAPPER,
    "#musica": ("Y", [
        ".......YYYYYYYYY..",
        ".......Y.......Y..",
        ".......Y.......Y..",
        ".......Y.......Y..",
        "....YYYY....YYYY..",
        "...YYYYY...YYYYY..",
        "....YYY.....YYY...",
    ]),
    "#jp-yakyu": ("W", [
        ".....WWWWWW.......",
        "....WRWWWWRW......",
        "...WRWWWWWWRW.....",
        "...WRWWWWWWRW.....",
        "...WRWWWWWWRW.....",
        "....WRWWWWRW......",
        ".....WWWWWW.......",
    ]),
    "#natureza": ("L", [
        ".......GGGG.......",
        ".....GGGLGGGG.....",
        "....GGLGGGGLGG....",
        ".....GGGGGGGG.....",
        "........MM........",
        "........MM........",
        "....LLLLLLLLLL....",
    ]),
}


def language_rooms(script: str) -> dict[str, tuple[str, list[list[str]]]]:
    """Each room of a language script: its greeter, and its two pictures."""
    lines = [l.strip() for l in script.split("\n") if l.strip().startswith("/")]
    locale = next(l.split()[2] for l in lines if l.startswith("/cs language "))
    greeters = {
        l.split()[2] for l in lines
        if re.match(r"/bot set \S+ greeting (?!none$)", l)
    }
    rooms: dict[str, tuple[str, list[list[str]]]] = {}
    room = None
    category = {}
    joined: dict[str, list[str]] = {}
    for l in lines:
        if m := re.match(r"/join (#\S+)$", l):
            room = m[1]
        elif m := re.match(r"/cs category (\S+)", l):
            category[room] = m[1]
        elif m := re.match(r"/bot join (\S+) (#\S+)", l):
            joined.setdefault(m[2], []).append(m[1])
    for room, cat in category.items():
        greeter = [b for b in joined.get(room, []) if b in greeters]
        if len(greeter) != 1:
            raise ValueError(f"{room} has {len(greeter)} greeters: {greeter}")
        colour, drawing = SUBJECT_OF_ROOM.get(room) or SUBJECTS[cat]
        subject = picture(pixels(drawing), blank(), text(colour, room))
        flag = picture(framed(FLAGS[locale]))
        rooms[room] = (greeter[0], [subject, flag])
    return rooms


# ── The sections of the scripts ─────────────────────────────────────────────

SCRIPTS = ROOT / "docs" / "provisioning"

BEGIN = "#  5. Room pictures"
END = "# ── end of the room pictures ──"

HEADER = """# ══════════════════════════════════════════════════════════
#  5. Room pictures
# ══════════════════════════════════════════════════════════
# Each room's pictures, drawn by its greeter above the welcome, privately, for
# whoever arrives: a visitor every time, a member with the private welcome.
# One numbered line per command — 5 is line 5 of the first picture, 2.5 of the
# second; everything after the | is the line as drawn, its colours as escapes.
# Written by scripts/provisioning/room_art.py, where the drawings are kept as
# rows of letters: change a picture there and run it with --write, never here.
"""


def scripts() -> list[Path]:
    return sorted(p for p in SCRIPTS.glob("*.md") if p.name != "README.md")


def rooms_of(path: Path, script: str) -> dict[str, tuple[str, list[list[str]]]]:
    if path.name == "en.md":
        return {room: (bot, [rows]) for room, (bot, rows) in ROOMS.items()}
    return language_rooms(script)


def room_lines(room: str, bot: str, pictures: list[list[str]]) -> list[str]:
    lines = []
    for p, rows in enumerate(pictures, 1):
        if len(rows) > 30:
            raise ValueError(f"{room}'s picture {p} has {len(rows)} rows, more than 30")
        for n, row in enumerate(rows, 1):
            number = str(n) if p == 1 else f"{p}.{n}"
            lines.append(f"/bot art {bot} {room} {number} |{row}")
    return lines


def section(rooms: dict[str, tuple[str, list[list[str]]]]) -> str:
    body = [HEADER.rstrip("\n")]
    for room, (bot, pictures) in rooms.items():
        body.append("")
        body.extend(room_lines(room, bot, pictures))
    body.append(END)
    return "\n".join(body) + "\n"


def rewritten(path: Path, script: str) -> str:
    """The script with its pictures section replaced, or added at the end of
    its provisioning block when it has none."""
    wanted = section(rooms_of(path, script))
    pattern = re.compile(
        r"# ═+\n" + re.escape(BEGIN) + r"\n.*?" + re.escape(END) + r"\n", re.S
    )
    if pattern.search(script):
        return pattern.sub(lambda _m: wanted, script, count=1)
    opening = script.index("```\n")
    close = script.index("\n```", opening + 4)
    return script[: close + 1] + "\n" + wanted + script[close + 1 :]


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true", help="rewrite every script's pictures")
    mode.add_argument("--check", action="store_true", help="fail if a script's pictures are stale")
    mode.add_argument("--show", metavar="ROOM", help="print one room's lines")
    args = parser.parse_args(argv)

    stale = []
    for path in scripts():
        current = path.read_text(encoding="utf-8")
        rooms = rooms_of(path, current)
        if args.show:
            if args.show in rooms:
                bot, pictures = rooms[args.show]
                print("\n".join(room_lines(args.show, bot, pictures)))
            continue
        wanted = rewritten(path, current)
        if wanted == current:
            continue
        if args.check:
            stale.append(path.name)
        else:
            path.write_text(wanted, encoding="utf-8")
    if stale:
        print(f"stale: {', '.join(stale)} — run {Path(__file__).name} --write")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
