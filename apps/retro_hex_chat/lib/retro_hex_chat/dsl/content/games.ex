# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dsl.Content.Games do
  @moduledoc "DSL's games, as the catalogue (`RetroHexChat.Dsl.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Dsl.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "solitaire",
        command: "ace_solitaire",
        name: "Solitaire",
        tagline: dgettext("dsl", "The classic card game: sort the whole deck, from ace to king"),
        about: [
          dgettext(
            "dsl",
            "Turn the deck one card at a time and build columns down in alternating colours, then move every card to the four stacks at the top right, ace to king."
          ),
          dgettext(
            "dsl",
            "From The Ace of Penguins, DJ Delorie's collection of card and puzzle games for Linux."
          )
        ],
        open: %{lines: ["Menu ▸ Games ▸ Solitaire"], note: Shared.menu_note()},
        keys: [
          {"Drag", dgettext("dsl", "Move a card or a run of cards")},
          {"Backspace", dgettext("dsl", "Undo a move")},
          {"F2", dgettext("dsl", "Deal a new game")},
          {"F1", dgettext("dsl", "The game's own help")}
        ],
        quit: Shared.quit_ace(),
        tips: [dgettext("dsl", "A double click sends a card where it can go.")],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by DJ Delorie)")
      },
      %{
        id: "freecell",
        command: "ace_freecell",
        name: "Freecell",
        tagline: dgettext("dsl", "Patience with four free cells to park cards in"),
        about: [
          dgettext(
            "dsl",
            "Move every card to the four stacks at the top right, using the four free cells at the top left to hold one card each while you dig."
          ),
          dgettext("dsl", "Almost every deal can be won, with enough thought.")
        ],
        open: %{lines: ["Menu ▸ Games ▸ Freecell"], note: Shared.menu_note()},
        keys: [
          {"Drag", dgettext("dsl", "Move a card or a run of cards")},
          {"Backspace", dgettext("dsl", "Undo a move")},
          {"F2", dgettext("dsl", "Deal a new game")},
          {"F1", dgettext("dsl", "The game's own help")}
        ],
        quit: Shared.quit_ace(),
        tips: [
          dgettext("dsl", "How many cards move at once depends on how many cells are empty.")
        ],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by DJ Delorie)")
      },
      %{
        id: "golf",
        command: "ace_golf",
        name: "Golf",
        tagline: dgettext("dsl", "Clear the stacks one card higher or lower"),
        about: [
          dgettext(
            "dsl",
            "Take the top card of a stack when it is one higher or lower than the card on the discard row; when you are stuck, turn a card from the deck."
          ),
          dgettext("dsl", "No card may go on a king.")
        ],
        open: %{lines: ["Menu ▸ Games ▸ Golf"], note: Shared.menu_note()},
        keys: [
          {"Click", dgettext("dsl", "Take a card from a stack or the deck")},
          {"Backspace", dgettext("dsl", "Undo a move")},
          {"F2", dgettext("dsl", "Deal a new game")},
          {"F1", dgettext("dsl", "The game's own help")}
        ],
        quit: Shared.quit_ace(),
        tips: [dgettext("dsl", "The right button always turns a card from the deck.")],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by DJ Delorie)")
      },
      %{
        id: "canfield",
        command: "ace_canfield",
        name: "Canfield",
        tagline: dgettext("dsl", "A patience from the casinos of the 1890s"),
        about: [
          dgettext(
            "dsl",
            "Build four piles up from the starting card, hearts on hearts and spades on spades, using the reserve pile and the deck; the columns build down in alternating colours."
          ),
          dgettext("dsl", "Written for The Ace of Penguins by Martin Thornquist.")
        ],
        open: %{lines: ["Menu ▸ Games ▸ Canfield"], note: Shared.menu_note()},
        keys: [
          {"Drag", dgettext("dsl", "Move a card")},
          {"F2", dgettext("dsl", "Deal a new game")},
          {"F1", dgettext("dsl", "The game's own help")}
        ],
        quit: Shared.quit_ace(),
        tips: [dgettext("dsl", "Empty columns are refilled from the reserve.")],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by Martin Thornquist)")
      },
      %{
        id: "thornq",
        command: "ace_thornq",
        name: "Thornq",
        tagline: dgettext("dsl", "A patience where whole piles move together"),
        about: [
          dgettext(
            "dsl",
            "Move any face-up card onto the next higher card of its kind (a 6 of hearts onto the 7 of hearts), taking every card above it along, and build the four stacks at the top right."
          ),
          dgettext("dsl", "The cards that move along do not have to be in order.")
        ],
        open: %{lines: ["Menu ▸ Games ▸ Thornq"], note: Shared.menu_note()},
        keys: [
          {"Drag", dgettext("dsl", "Move a card and the cards on it")},
          {"Right button", dgettext("dsl", "Peek at a hidden card")},
          {"F2", dgettext("dsl", "Deal a new game")},
          {"F1", dgettext("dsl", "The game's own help")}
        ],
        quit: Shared.quit_ace(),
        tips: [dgettext("dsl", "The game moves cards to the stacks by itself when it can.")],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by Martin Thornquist)")
      },
      %{
        id: "taipei",
        command: "ace_taipei",
        name: "Taipei",
        tagline: dgettext("dsl", "Match free tiles in pairs until the pile is gone"),
        about: [
          dgettext(
            "dsl",
            "Click two free tiles with the same picture to remove them; a tile is free when nothing lies on it and one side is open."
          ),
          dgettext(
            "dsl",
            "Every game can be won: the numbers at the bottom left count the tiles left and the pairs you can take."
          )
        ],
        open: %{lines: ["Menu ▸ Games ▸ Taipei"], note: Shared.menu_note()},
        keys: [
          {"Click", dgettext("dsl", "Pick a tile; click again to drop it")},
          {"Backspace", dgettext("dsl", "Undo a move")},
          {"F2", dgettext("dsl", "Start again")},
          {"F1", dgettext("dsl", "The game's own help")}
        ],
        quit: Shared.quit_ace(),
        tips: [dgettext("dsl", "Any two colours, or any two directions, make a pair.")],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by DJ Delorie)")
      },
      %{
        id: "minesweeper",
        command: "ace_minesweeper",
        name: "Minesweeper",
        tagline: dgettext("dsl", "Uncover the field without stepping on a mine"),
        about: [
          dgettext(
            "dsl",
            "Each number tells how many of the square's neighbours hide a mine; uncover the safe squares and flag the mines."
          ),
          dgettext(
            "dsl",
            "The penguin at the top looks scared while you click, sad when you lose and cool when you win."
          )
        ],
        open: %{lines: ["Menu ▸ Games ▸ Minesweeper"], note: Shared.menu_note()},
        keys: [
          {"Left button", dgettext("dsl", "Uncover a square")},
          {"Right button", dgettext("dsl", "Flag a square, then a question mark")},
          {"1 – 4", dgettext("dsl", "Pick the skill level")},
          {"F2", dgettext("dsl", "Start again")}
        ],
        quit: Shared.quit_ace(),
        tips: [
          dgettext("dsl", "A right click on a number uncovers its neighbours when it is safe.")
        ],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by DJ Delorie)")
      },
      %{
        id: "mastermind",
        command: "ace_mastermind",
        name: "Mastermind",
        tagline: dgettext("dsl", "Guess the hidden row of four colours"),
        about: [
          dgettext(
            "dsl",
            "Drag colours into the top row and ask for its score: a black peg is a right colour in the right place, a white one a right colour in the wrong place."
          ),
          dgettext("dsl", "Work the hidden row out before you run out of rows.")
        ],
        open: %{lines: ["Menu ▸ Games ▸ Mastermind"], note: Shared.menu_note()},
        keys: [
          {"R O Y G B V", dgettext("dsl", "Fill the next cell with that colour")},
          {"Enter", dgettext("dsl", "Score the guess")},
          {"F2", dgettext("dsl", "Start again")},
          {"F1", dgettext("dsl", "The game's own help")}
        ],
        quit: Shared.quit_ace(),
        tips: [dgettext("dsl", "A colour dragged onto a full cell replaces it.")],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by DJ Delorie)")
      },
      %{
        id: "pegged",
        command: "ace_pegged",
        name: "Pegged",
        tagline: dgettext("dsl", "Jump pegs until only one is left"),
        about: [
          dgettext(
            "dsl",
            "Drag a peg over its neighbour into an empty hole to take the neighbour away; you win when a single peg remains."
          ),
          dgettext("dsl", "Nine boards: square ones from easy to hard, and two triangles.")
        ],
        open: %{lines: ["Menu ▸ Games ▸ Pegged"], note: Shared.menu_note()},
        keys: [
          {"Drag", dgettext("dsl", "Jump a peg")},
          {"1 – 9", dgettext("dsl", "Pick a board")},
          {"Backspace", dgettext("dsl", "Undo a jump")},
          {"F2", dgettext("dsl", "Start again")}
        ],
        quit: Shared.quit_ace(),
        tips: [
          dgettext(
            "dsl",
            "The best finish leaves the last peg in the hole that was empty at the start."
          )
        ],
        license: dgettext("dsl", "GNU GPL (The Ace of Penguins, by DJ Delorie)")
      }
    ]
  end
end
