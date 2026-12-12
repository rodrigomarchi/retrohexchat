# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Reactos.Content.Games do
  @moduledoc "The ReactOS PC's card games and Minesweeper, as the catalogue (`RetroHexChat.Reactos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Reactos.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "solitaire",
        command: "sol",
        name: "Solitaire",
        tagline: dgettext("reactos", "Klondike solitaire, the classic, played with the mouse"),
        about: [
          dgettext(
            "reactos",
            "Klondike: build the four piles up from the ace, one symbol per pile, and move cards between the seven columns in alternating colours, from the king down."
          ),
          dgettext(
            "reactos",
            "ReactOS's Solitaire was written by J Brown with his CardLib card library, and given to the ReactOS project in the public domain."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Games ▸ Solitaire"],
          note: Shared.run_note("sol")
        },
        keys: [
          {dpgettext("reactos", "key", "Drag"),
           dgettext("reactos", "Move a card or a run of cards")},
          {dpgettext("reactos", "key", "Double-click"),
           dgettext("reactos", "Send a card to its pile")},
          {"F2", dgettext("reactos", "Deal a new game")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext("reactos", "Click the deck at the top left to turn over new cards."),
          dgettext(
            "reactos",
            "Game ▸ Options draws one card or three at a time and sets the scoring; Game ▸ Deck changes the cards' back."
          )
        ],
        license: dgettext("reactos", "Public domain (J Brown's CardLib example)")
      },
      %{
        id: "spider",
        command: "spider",
        name: "Spider Solitaire",
        tagline: dgettext("reactos", "Patience with two decks of cards, cleared in long runs"),
        about: [
          dgettext(
            "reactos",
            "Build runs from king down to ace, every card of the same symbol; a complete run leaves the table. Clear all ten columns to win."
          ),
          dgettext(
            "reactos",
            "Gregor Schneider wrote it for ReactOS, on the same card library as its Solitaire."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Games ▸ Spider Solitaire"],
          note: Shared.run_note("spider")
        },
        keys: [
          {dpgettext("reactos", "key", "Drag"),
           dgettext("reactos", "Move a card or a run of cards")},
          {dpgettext("reactos", "key", "Click the deck"),
           dgettext("reactos", "Deal one more card on every column")},
          {"F2", dgettext("reactos", "Start a new game")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "reactos",
            "A new game asks how hard: start with Easy, one colour."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "winmine",
        command: "winmine",
        name: "WineMine",
        tagline: dgettext("reactos", "Minesweeper: clear the field without stepping on a mine"),
        about: [
          dgettext(
            "reactos",
            "Every square you open tells how many mines touch it. Use the numbers to find the mines, flag them and open everything else."
          ),
          dgettext(
            "reactos",
            "WineMine comes from Wine, the free project that runs Windows programs on other systems; ReactOS shares much of its code."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Games ▸ WineMine"],
          note: Shared.run_note("winmine")
        },
        keys: [
          {dpgettext("reactos", "key", "Click"), dgettext("reactos", "Open a square")},
          {dpgettext("reactos", "key", "Right-click"), dgettext("reactos", "Flag a mine")},
          {"F2", dgettext("reactos", "Start a new game")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "reactos",
            "The Options menu has the Beginner, Advanced and Expert fields."
          )
        ],
        license: "GNU Lesser General Public License, Version 2.1 or later (Wine)"
      }
    ]
  end
end
