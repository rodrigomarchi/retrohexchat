"""Names the product gives its own places, and how each language says them.

A name is not translated by the engine: it is masked like a brand, so the
sentence around it is translated whole and the name comes back untouched, and
only then is it swapped for the form this language uses. Translated as a word,
the Construct became the act of building ("Construção", "Construcción") or a
drawing ("Teken"); masked and swapped, it stays the room it is, in a sentence
the engine built around a noun.

A locale with no form of its own keeps the English name.
"""

from __future__ import annotations

import re

# English name -> its form per locale. `pt` covers both Portuguese locales.
NAMES: dict[str, dict[str, str]] = {
    # A game's title, kept as it is on the box: Portuguese made it "Selva Hex"
    # and Japanese "六角ジャングル" (a hexagon's jungle). Japanese writes the
    # titles of the other games in katakana.
    "Hex Jungle": {
        "ja": "ヘックスジャングル",
    },
    # The longer title first, so its mode is never read as a sentence: the
    # engine made "Draw Three" into "Draw Tres".
    # The name of the game of patience, as each language calls it — what a
    # search for it uses. Translated as words it came back as "Solitário de
    # Klondike", which nobody in Brazil looks for.
    "Klondike solitaire": {
        "pt": "Paciência",
        "es": "Solitario",
        "fr": "Solitaire",
        "de": "Solitär",
        "it": "Solitario",
        "nl": "Patience",
        "pl": "Pasjans",
        "ru": "Пасьянс «Косынка»",
        "ja": "ソリティア",
        "zh_hans": "纸牌接龙",
        "zh_hant": "紙牌接龍",
    },
    "Hex Solitaire: Draw Three": {
        "ja": "ヘックスソリティア：3枚めくり",
    },
    "Hex Solitaire": {
        "ja": "ヘックスソリティア",
    },
    # FreeCell keeps its name where players search for it by that name; the
    # longer forms first, so the bare name never splits them.
    "Hex FreeCell": {
        "ja": "ヘックスフリーセル",
    },
    "FreeCell solitaire": {
        "es": "Carta Blanca",
        "ja": "フリーセル",
        "zh_hans": "空当接龙",
        "zh_hant": "空當接龍",
    },
    # Spider's modes before its name, its name before the bare word.
    "Hex Spider: Two Suits": {
        "ja": "ヘックススパイダー：2スート",
    },
    "Hex Spider: Four Suits": {
        "ja": "ヘックススパイダー：4スート",
    },
    "Hex Spider": {
        "ja": "ヘックススパイダー",
    },
    # The game of patience as each language searches for it.
    "Spider solitaire": {
        "pt": "Paciência Spider",
        "es": "Solitario Spider",
        "fr": "Spider Solitaire",
        "de": "Spider Solitär",
        "it": "Solitario Spider",
        "nl": "Spider Patience",
        "pl": "Pasjans Pająk",
        "ru": "Пасьянс «Паук»",
        "ja": "スパイダーソリティア",
        "zh_hans": "蜘蛛纸牌",
        "zh_hant": "蜘蛛紙牌",
    },
    # The bare name only where its game's title has a form of its own: a
    # language that keeps "Hex Spider" in English would get "Hex 蜘蛛纸牌".
    "Spider": {
        "ja": "スパイダー",
    },
    # A card's suit (`protection.SUIT_RE`), where the language's word takes
    # the same articles as the one the engine would have chosen. Elsewhere
    # the word stays English, the vocabulary check refuses the sentence, and
    # it keeps the English source.
    "suit": {
        "nl": "kleur",
        "pt": "naipe",
        "es": "palo",
        "it": "seme",
        "ja": "スート",
        "zh_hans": "花色",
        "zh_hant": "花色",
    },
    "suits": {
        "nl": "kleuren",
        "pt": "naipes",
        "es": "palos",
        "it": "semi",
        "ja": "スート",
        "zh_hans": "花色",
        "zh_hant": "花色",
    },
    "spades and hearts": {
        "pt": "espadas e copas",
        "es": "picas y corazones",
        "fr": "piques et cœurs",
        "de": "Pik und Herz",
        "it": "picche e cuori",
        "ja": "スペードとハート",
        "zh_hans": "黑桃和红心",
        "zh_hant": "黑桃和紅心",
    },
    # Hex Mines' levels before its name; the puzzle as each language calls it.
    "Hex Mines: Intermediate": {
        "ja": "ヘックスマインズ：中級",
    },
    "Hex Mines: Expert": {
        "ja": "ヘックスマインズ：上級",
    },
    "Hex Mines": {
        "ja": "ヘックスマインズ",
    },
    "Minesweeper": {
        "pt": "Campo Minado",
        "es": "Buscaminas",
        "fr": "Démineur",
        "it": "Campo minato",
        "nl": "Mijnenveger",
        "pl": "Saper",
        "ru": "Сапёр",
        "ja": "マインスイーパ",
        "zh_hans": "扫雷",
        "zh_hant": "踩地雷",
    },
    "FreeCell": {
        "ja": "フリーセル",
    },
    # Hex Sudoku's levels before its name; the puzzle in the languages that write it otherwise.
    "Hex Sudoku: Medium": {
        "ja": "ヘックス数独：中級",
    },
    "Hex Sudoku: Hard": {
        "ja": "ヘックス数独：上級",
    },
    "Hex Sudoku": {
        "ja": "ヘックス数独",
    },
    # The text art program, by the name each language gives ASCII art — the
    # same as its label in the glossary. Translated inside a sentence it came
    # back half done, "ASCII Arte".
    "ASCII Art": {
        "pt": "Arte ASCII",
        "es": "Arte ASCII",
        "fr": "Art ASCII",
        "de": "ASCII-Art",
        "it": "Arte ASCII",
        "nl": "ASCII-art",
        "ru": "ASCII-арт",
        "id": "Seni ASCII",
        "ja": "アスキーアート",
        "zh_hans": "ASCII 艺术",
        "zh_hant": "ASCII 藝術",
    },
    # The drawing program's name, kept as it is: translated as words it came
    # back as a painting ("Pintura Hex"), and the sentence around it was
    # rejected, leaving it in English.
    "Hex Paint": {
        "ja": "ヘックスペイント",
    },
    "Sudoku": {
        "ja": "数独",
        "zh_hans": "数独",
        "zh_hant": "數獨",
    },
    "Construct": {
        "pt": "Constructo",
        "es": "Constructo",
        "de": "Konstrukt",
        "it": "Costrutto",
        "pl": "Konstrukt",
        "ru": "Конструкт",
        "id": "Konstruk",
        "ja": "コンストラクト",
        "zh_hans": "构造空间",
        "zh_hant": "構造空間",
    },
    # A news feed, never fodder: translated as a word it came back as
    # "Alimentação", "Futtermittel", "pasza", "кормить" and "种子" (a seed).
    # Masked and swapped, every sentence keeps the news source it means.
    "feed": {
        "pt": "feed",
        "es": "feed",
        "fr": "flux",
        "de": "Feed",
        "it": "feed",
        "nl": "feed",
        "pl": "feed",
        "ru": "фид",
        "id": "feed",
        "ja": "フィード",
        "zh_hans": "订阅源",
        "zh_hant": "訂閱源",
    },
    "feeds": {
        "pt": "feeds",
        "es": "feeds",
        "fr": "flux",
        "de": "Feeds",
        "it": "feed",
        "nl": "feeds",
        "pl": "feedy",
        "ru": "фиды",
        "id": "feed",
        "ja": "フィード",
        "zh_hans": "订阅源",
        "zh_hant": "訂閱源",
    },
    "Feed": {
        "pt": "Feed",
        "es": "Feed",
        "fr": "Flux",
        "de": "Feed",
        "it": "Feed",
        "nl": "Feed",
        "pl": "Feed",
        "ru": "Фид",
        "id": "Feed",
        "ja": "フィード",
        "zh_hans": "订阅源",
        "zh_hant": "訂閱源",
    },
    "Feeds": {
        "pt": "Feeds",
        "es": "Feeds",
        "fr": "Flux",
        "de": "Feeds",
        "it": "Feed",
        "nl": "Feeds",
        "pl": "Feedy",
        "ru": "Фиды",
        "id": "Feed",
        "ja": "フィード",
        "zh_hans": "订阅源",
        "zh_hant": "訂閱源",
    },
}

# Bounded by Latin letters, digits and "_" only: Japanese and Chinese write a
# name with no space around it ("feedは"), and to `\b` a kana is a word
# character like any other.
_NAME_RE = {
    name: re.compile(rf"(?<![A-Za-z0-9_]){re.escape(name)}(?![A-Za-z0-9_])") for name in NAMES
}


def form(name: str, locale_code: str) -> str:
    """The way a locale writes one of the product's names."""
    forms = NAMES[name]
    return forms.get(locale_code) or forms.get(locale_code.split("_")[0]) or name


def localize(text: str, locale_code: str | None) -> str:
    """Every product name in an already translated text, in the locale's form.

    Only prose is touched: a URL (`/feed.xml`), a placeholder (`%{feed}`), a
    command or a channel keeps its spelling, so the text is masked first and
    only the names are let back in to be swapped.
    """
    if not locale_code or locale_code == "en":
        return text

    from .protection import protect, restore

    masked, replacements = protect(text)
    names = {token: value for token, value in replacements.items() if value in NAMES}
    syntax = {token: value for token, value in replacements.items() if value not in NAMES}
    prose = restore(masked, names)

    for name, pattern in _NAME_RE.items():
        prose = pattern.sub(form(name, locale_code), prose)

    return restore(prose, syntax)
