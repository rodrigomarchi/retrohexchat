# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Kolibrios.Content.Games do
  @moduledoc "KolibriOS's games, as the catalogue (`RetroHexChat.Kolibrios.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Kolibrios.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "flpybird",
        command: "/sys/games/flpybird",
        name: "Floppy Bird",
        tagline: dgettext("kolibrios", "Fly a bird through the gaps between the pipes"),
        about: [
          dgettext(
            "kolibrios",
            "Flap to stay up and pass between the pipes; touching one ends the flight."
          ),
          dgettext("kolibrios", "A KolibriOS version of the mobile hit, with its own drawings.")
        ],
        open: %{lines: ["Desktop ▸ FLOPPY-BIRD"], note: Shared.run_note("/sys/games/flpybird")},
        keys: [
          {"1", dgettext("kolibrios", "Start at full speed")},
          {"2", dgettext("kolibrios", "Start slowly")},
          {"Space", dgettext("kolibrios", "Flap")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Any key after a crash starts again.")],
        license: Shared.gpl()
      },
      %{
        id: "tetris",
        command: "/sys/games/tetris",
        name: "Tetris",
        tagline: dgettext("kolibrios", "The falling-blocks classic"),
        about: [
          dgettext(
            "kolibrios",
            "Turn and slide the falling pieces so they fill whole rows; a full row disappears."
          ),
          dgettext("kolibrios", "The game ends when the pile reaches the top.")
        ],
        open: %{
          lines: ["Desktop ▸ TETRIS", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/tetris")
        },
        keys: [
          {"← →", dgettext("kolibrios", "Move the piece")},
          {"↑", dgettext("kolibrios", "Turn it")},
          {"↓", dgettext("kolibrios", "Drop it faster")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "NEW GAME and PAUSE are buttons under the well.")],
        license: Shared.gpl()
      },
      %{
        id: "snake",
        command: "/sys/games/snake",
        name: "Snake",
        tagline: dgettext("kolibrios", "Steer a snake that grows with every bite"),
        about: [
          dgettext(
            "kolibrios",
            "Eat the food to grow longer; running into a wall or into yourself ends the game."
          ),
          dgettext(
            "kolibrios",
            "The menu switches between the classic game and levels, and changes the field's size."
          )
        ],
        open: %{
          lines: ["Desktop ▸ SNAKE", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/snake")
        },
        keys: [
          {"Enter", dgettext("kolibrios", "Start")},
          {"← → ↑ ↓", dgettext("kolibrios", "Steer")},
          {"Space", dgettext("kolibrios", "Pause")},
          {"Esc", dgettext("kolibrios", "Back to the menu")}
        ],
        quit: Shared.close_with_esc(),
        tips: [dgettext("kolibrios", "Press Enter, or click PLAY, to begin.")],
        license: Shared.gpl()
      },
      %{
        id: "dino",
        command: "/sys/games/dino",
        name: "Dino",
        tagline: dgettext("kolibrios", "Jump the cacti in the browser's offline dinosaur game"),
        about: [
          dgettext(
            "kolibrios",
            "The dinosaur runs on its own: jump over cacti and duck under birds, faster and faster."
          ),
          dgettext(
            "kolibrios",
            "A copy of the game a well-known browser shows when it is offline, with that game's pictures."
          )
        ],
        open: %{
          lines: ["Desktop ▸ DINO", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/dino")
        },
        keys: [
          {"Space", dgettext("kolibrios", "Jump; also starts the run")},
          {"↓", dgettext("kolibrios", "Duck")},
          {"Enter", dgettext("kolibrios", "Run again after a crash")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "The score counts how far you got.")],
        license:
          dgettext(
            "kolibrios",
            "GNU GPL version 2; its pictures are the Chromium browser's dinosaur sprites, under Chromium's BSD licence"
          )
      },
      %{
        id: "tanks",
        command: "/sys/games/tanks",
        name: "Tanks",
        tagline: dgettext("kolibrios", "Drive a tank through sixteen levels of brick mazes"),
        about: [
          dgettext(
            "kolibrios",
            "Shoot your way through the walls and the enemy tanks, as in the arcade tank games of the 1980s."
          ),
          dgettext("kolibrios", "Pick a level on the title screen, then start.")
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/tanks")},
        keys: [
          {"← → ↑ ↓", dgettext("kolibrios", "Drive")},
          {"Space", dgettext("kolibrios", "Fire; on the title, start")},
          {"Esc", dgettext("kolibrios", "Quit the game")}
        ],
        quit: Shared.close_with_esc(),
        tips: [dgettext("kolibrios", "Left and Right on the title screen choose the level.")],
        license: Shared.gpl()
      },
      %{
        id: "xonix",
        command: "/sys/games/xonix",
        name: "Xonix",
        tagline: dgettext("kolibrios", "Claim the field while dodging bouncing balls"),
        about: [
          dgettext(
            "kolibrios",
            "Cut across the field to claim it piece by piece; a ball touching your trail costs a life."
          ),
          dgettext("kolibrios", "Claim enough of the field to reach the next level.")
        ],
        open: %{
          lines: ["Desktop ▸ XONIX", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/xonix")
        },
        keys: [
          {"1", dgettext("kolibrios", "Start")},
          {"← → ↑ ↓", dgettext("kolibrios", "Move")},
          {"Space", dgettext("kolibrios", "Pause")},
          {"2", dgettext("kolibrios", "Quit, on the menu")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "It beeps through the PC speaker when you lose a life.")],
        license: Shared.gpl()
      },
      %{
        id: "pong3",
        command: "/sys/games/pong3",
        name: "Pong 3",
        tagline: dgettext("kolibrios", "Pong against the computer, seen from above"),
        about: [
          dgettext(
            "kolibrios",
            "Keep the ball in play against the computer's paddle; a missed ball is a point for the other side."
          ),
          dgettext(
            "kolibrios",
            "Your paddle moves across and along the court, and has a short shield."
          )
        ],
        open: %{
          lines: ["Desktop ▸ PONG", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/pong3")
        },
        keys: [
          {"← →", dgettext("kolibrios", "Move sideways")},
          {"↓", dgettext("kolibrios", "Move down the court")},
          {"↑", dgettext("kolibrios", "Back to the top of the court")},
          {"Space", dgettext("kolibrios", "Shield")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "The PONG icon on the desktop opens this game.")],
        license: Shared.gpl()
      },
      %{
        id: "pong",
        command: "/sys/games/pong",
        name: "Pong",
        tagline: dgettext("kolibrios", "Two-player Pong on one keyboard"),
        about: [
          dgettext(
            "kolibrios",
            "The 1972 classic for two people at the same keyboard: miss the ball and the other player scores."
          ),
          dgettext("kolibrios", "There is no computer player: find a friend.")
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/pong")},
        keys: [
          {"Q A", dgettext("kolibrios", "Player 1 up and down")},
          {"↑ ↓", dgettext("kolibrios", "Player 2 up and down")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Click NEW GAME to serve.")],
        license: Shared.gpl()
      },
      %{
        id: "rforces",
        command: "/sys/games/rforces",
        name: "Rocket Forces",
        tagline: dgettext("kolibrios", "Shoot down the rockets before they reach the city"),
        about: [
          dgettext(
            "kolibrios",
            "Rockets fall from the sky: aim with the mouse and fire to blow them up in the air, as in Missile Command."
          )
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/rforces")},
        keys: [
          {dpgettext("kolibrios", "key", "Mouse"), dgettext("kolibrios", "Aim")},
          {dpgettext("kolibrios", "key", "Click"), dgettext("kolibrios", "Fire")},
          {"F2", dgettext("kolibrios", "New game")},
          {"Esc", dgettext("kolibrios", "Quit the game")}
        ],
        quit: Shared.close_with_esc(),
        tips: [
          dgettext(
            "kolibrios",
            "Click the screen before you play: the mouse then moves inside it."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "mine",
        command: "/sys/games/mine",
        name: "Mine",
        tagline: dgettext("kolibrios", "Minesweeper: clear the field without touching a mine"),
        about: [
          dgettext(
            "kolibrios",
            "Each number says how many mines touch that square; use them to find the mines and open every other square."
          ),
          dgettext("kolibrios", "The first click is always safe.")
        ],
        open: %{
          lines: ["Desktop ▸ MINE", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/mine")
        },
        keys: [
          {dpgettext("kolibrios", "key", "Click"), dgettext("kolibrios", "Open a square")},
          {dpgettext("kolibrios", "key", "Right-click"), dgettext("kolibrios", "Mark a mine")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "kolibrios",
            "The smiley starts a new game; the 1/3 button changes the board's size."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "freecell",
        command: "/sys/games/freecell",
        name: "FreeCell",
        tagline: dgettext("kolibrios", "Patience where almost every deal can be won"),
        about: [
          dgettext(
            "kolibrios",
            "Move every card to the four home piles, ace to king by suit, using four free cells to hold cards on the way."
          ),
          dgettext("kolibrios", "Played with the mouse only.")
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/freecell")},
        keys: [
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "Pick a card, then click where it goes")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "The table stays empty until you click New game.")],
        license: Shared.gpl()
      },
      %{
        id: "lines",
        command: "/sys/games/lines",
        name: "Color Lines",
        tagline: dgettext("kolibrios", "Line up five balls of a colour to clear them"),
        about: [
          dgettext(
            "kolibrios",
            "Move one ball per turn; every move without a line brings new balls. Five or more of one colour in a row vanish."
          ),
          dgettext("kolibrios", "The game ends when the board is full.")
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/lines")},
        keys: [
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "Pick a ball, then an empty square")},
          {"F2", dgettext("kolibrios", "New game")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "A ball only moves along a free path.")],
        license: Shared.gpl()
      },
      %{
        id: "clicks",
        command: "/sys/games/clicks",
        name: "Clicks",
        tagline: dgettext("kolibrios", "Clear the board by clicking groups of one colour"),
        about: [
          dgettext(
            "kolibrios",
            "Click two or more touching blocks of the same colour to remove them; the rest fall into the gaps."
          ),
          dgettext("kolibrios", "Bigger groups score more.")
        ],
        open: %{
          lines: ["Desktop ▸ CLICKS", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/clicks")
        },
        keys: [
          {dpgettext("kolibrios", "key", "Click"), dgettext("kolibrios", "Remove a group")},
          {"F2", dgettext("kolibrios", "New game")},
          {"Esc", dgettext("kolibrios", "Quit the game")}
        ],
        quit: Shared.close_with_esc(),
        tips: [
          dgettext(
            "kolibrios",
            "The S/M/L button changes the board's size and starts a new game."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "floodit",
        command: "/sys/games/flood-it",
        name: "Flood-It",
        tagline: dgettext("kolibrios", "Flood the board with one colour from the corner"),
        about: [
          dgettext(
            "kolibrios",
            "Each colour you pick spreads from the top-left corner over the squares of that colour; fill the board within the moves allowed."
          )
        ],
        open: %{
          lines: ["Desktop ▸ FLOOD-IT", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/flood-it")
        },
        keys: [
          {"Q W E A S D", dgettext("kolibrios", "Pick a colour")},
          {"F2", dgettext("kolibrios", "New game")},
          {"F1", dgettext("kolibrios", "Help")},
          {"Esc", dgettext("kolibrios", "Quit the game")}
        ],
        quit: Shared.close_with_esc(),
        tips: [dgettext("kolibrios", "The coloured buttons do the same as the keys.")],
        license: Shared.gpl()
      },
      %{
        id: "mblocks",
        command: "/sys/games/mblocks",
        name: "Memory",
        tagline: dgettext("kolibrios", "Turn over tiles two at a time to find the pairs"),
        about: [
          dgettext(
            "kolibrios",
            "All the tiles lie face down: turn two over, and a matching pair stays open. Find every pair."
          )
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/mblocks")},
        keys: [
          {dpgettext("kolibrios", "key", "Click"), dgettext("kolibrios", "Turn a tile over")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "New game shuffles the tiles.")],
        license: Shared.gpl()
      },
      %{
        id: "15",
        command: "/sys/games/15",
        name: "15",
        tagline: dgettext("kolibrios", "The sliding fifteen puzzle"),
        about: [
          dgettext(
            "kolibrios",
            "Slide the numbered tiles into the empty space until they read 1 to 15 in order."
          ),
          dgettext("kolibrios", "It opens solved: shuffle it first.")
        ],
        open: %{
          lines: ["Desktop ▸ 15", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/15")
        },
        keys: [
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "Slide the tile you click")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "kolibrios",
            "Shuffle, at the bottom right, mixes the tiles; the > button at the bottom left picks another puzzle."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "lights",
        command: "/sys/games/lights",
        name: "Lights",
        tagline: dgettext("kolibrios", "Turn the whole board one colour"),
        about: [
          dgettext(
            "kolibrios",
            "Clicking a square flips its whole row and column; make every square the same colour."
          )
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/lights")},
        keys: [
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "Flip a row and a column")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "New game deals another board.")],
        license: Shared.gpl()
      },
      %{
        id: "pipes",
        command: "/sys/games/pipes",
        name: "Pipes",
        tagline: dgettext("kolibrios", "Turn the pipes to build a path before the water flows"),
        about: [
          dgettext(
            "kolibrios",
            "Rotate the pieces so the water finds a way from start to end before the time runs out."
          )
        ],
        open: %{
          lines: ["Desktop ▸ PIPES", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/pipes")
        },
        keys: [{dpgettext("kolibrios", "key", "Click"), dgettext("kolibrios", "Turn a pipe")}],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Pick Easy, Normal or Hard at the top to start.")],
        license: Shared.gpl()
      },
      %{
        id: "c4",
        command: "/sys/games/c4",
        name: "Connect Four",
        tagline: dgettext("kolibrios", "Drop discs to make four in a row"),
        about: [
          dgettext(
            "kolibrios",
            "Take turns dropping discs into the columns; four of yours in a row, across, down or slanting, wins."
          ),
          dgettext("kolibrios", "Each side can be a person or the computer, at eight levels.")
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/c4")},
        keys: [
          {"1–7", dgettext("kolibrios", "Drop a disc in that column")},
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "Drop a disc in a column")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "It starts as you against the computer, level 4.")],
        license: Shared.gpl()
      },
      %{
        id: "sw",
        command: "/sys/games/sw",
        name: "Sea War",
        tagline: dgettext("kolibrios", "Battleship against the computer"),
        about: [
          dgettext(
            "kolibrios",
            "Hide your ships on your grid, then fire at the computer's grid to sink its fleet before it sinks yours."
          )
        ],
        open: %{
          lines: ["Desktop ▸ SEAWAR", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/sw")
        },
        keys: [
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "Place a ship upright, or fire at the enemy grid")},
          {dpgettext("kolibrios", "key", "Right-click"),
           dgettext("kolibrios", "Place a ship lying flat")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Auto fill places all your ships at once.")],
        license: Shared.gpl()
      },
      %{
        id: "kosilka",
        command: "/sys/games/kosilka",
        name: "Kosilka",
        tagline: dgettext("kolibrios", "Mow the whole lawn without going over it twice"),
        about: [
          dgettext(
            "kolibrios",
            "Steer the lawnmower over every patch of grass, around the stones and trees; a square once mowed cannot be crossed again."
          ),
          dgettext("kolibrios", "Its name is Russian for lawnmower.")
        ],
        open: %{
          lines: ["Desktop ▸ KOSILKA", "Menu ▸ Game Center"],
          note: Shared.run_note("/sys/games/kosilka")
        },
        keys: [
          {"Enter", dgettext("kolibrios", "Start")},
          {"← → ↑ ↓", dgettext("kolibrios", "Move")},
          {"Backspace", dgettext("kolibrios", "Undo a step")},
          {"Esc", dgettext("kolibrios", "Restart the level; on the title, quit")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "H on the title screen shows the help.")],
        license: Shared.gpl()
      },
      %{
        id: "rsquare",
        command: "/sys/games/rsquare",
        name: "Red Square",
        tagline: dgettext("kolibrios", "Steer through living cells to reach the cross"),
        about: [
          dgettext(
            "kolibrios",
            "The field follows the Game of Life: every move is a generation, and the cells grow and die around you. Reach the white cross."
          )
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/rsquare")},
        keys: [
          {"← → ↑ ↓", dgettext("kolibrios", "Move one step")},
          {"Space", dgettext("kolibrios", "Wait one generation")},
          {"P", dgettext("kolibrios", "Pause")},
          {"H", dgettext("kolibrios", "Help")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Enter or Esc closes the pause and help panels.")],
        license: Shared.gpl()
      },
      %{
        id: "msquare",
        command: "/sys/games/msquare",
        name: "Magic Square",
        tagline: dgettext("kolibrios", "Fill the grid so every row and column adds up the same"),
        about: [
          dgettext(
            "kolibrios",
            "Type numbers into the grid until every row and every column has the same sum."
          )
        ],
        open: %{lines: ["Menu ▸ Game Center"], note: Shared.run_note("/sys/games/msquare")},
        keys: [
          {"← → ↑ ↓", dgettext("kolibrios", "Move")},
          {"0–9", dgettext("kolibrios", "Type a number")},
          {"+ -", dgettext("kolibrios", "Bigger or smaller grid")},
          {"X", dgettext("kolibrios", "Clear the grid")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "The sums show beside the grid as you type.")],
        license: Shared.gpl()
      }
    ]
  end
end
