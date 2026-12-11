# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dos.Content.Puzzles do
  @moduledoc "The DOS PC's puzzle and board games, as the catalogue (`RetroHexChat.Dos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "blkdrop",
        command: "BLKDROP",
        name: "BlockDrop",
        tagline: dgettext("dos", "A falling block puzzle you play with the mouse"),
        about: [
          dgettext(
            "dos",
            "Colored blocks fall straight down into a stack, and you cannot steer them. You click on groups of three or more blocks of the same color to remove them and keep the stack low. Bigger groups give more points, and special blocks act like bombs."
          ),
          dgettext(
            "dos",
            "Jerome Shidel wrote BlockDrop in Pascal. Its first alpha version came out in 2022. He describes it as a falling block game that is nothing like Tetris."
          )
        ],
        open: %{
          lines: ["BLKDROP"],
          note: dgettext("dos", "You need the mouse to play.")
        },
        keys: [
          {dpgettext("dos", "key", "Click"),
           dgettext("dos", "Start the level, or remove a group of three or more blocks")},
          {"Space", dgettext("dos", "Pause or resume the game")},
          {"+", dgettext("dos", "Make the game faster")},
          {"-", dgettext("dos", "Make the game slower")},
          {"Tab", dgettext("dos", "Skip the level, at the start of a level")},
          {"Esc", dgettext("dos", "Quit the game")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext(
            "dos",
            "Hard blocks look like a red X. Only a bomb next to them removes them."
          ),
          dgettext("dos", "A color bomb removes every block of its color from the stack."),
          dgettext(
            "dos",
            "Never click the skull and crossbones block. It ends your game at once."
          ),
          dgettext(
            "dos",
            "Watch the feed preview at the lower right. It shows the next rows of blocks."
          ),
          dgettext(
            "dos",
            "If the stack gets too high, you lose a life and start the level again."
          )
        ],
        license: "BSD 3-Clause License"
      },
      %{
        id: "fmines",
        command: "FMINES",
        name: "FancyMines",
        tagline: dgettext("dos", "Minesweeper with photo themes"),
        about: [
          dgettext(
            "dos",
            "FancyMines is a Minesweeper game. You open squares on a field and use the numbers to find where the mines are hidden, without opening a mine. When you win, the whole background photo is shown."
          ),
          dgettext(
            "dos",
            "Mateusz Viste wrote it in FreeBASIC, with versions for DOS, Windows and Linux. It comes with two photo themes, animals and insects, made from public domain photos."
          )
        ],
        open: %{
          lines: ["FMINES"],
          note:
            dgettext(
              "dos",
              "It takes a while to load the first time. Then use the mouse, or Esc to leave."
            )
        },
        keys: [
          {dpgettext("dos", "key", "Left click"),
           dgettext("dos", "Open a square, or choose a menu button")},
          {dpgettext("dos", "key", "Right click"),
           dgettext("dos", "Put a flag; again for a question mark; again to clear")},
          {"P", dgettext("dos", "Pause the game; any key resumes")},
          {"Esc", dgettext("dos", "Quit the game")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext("dos", "Choose a level in the menu. Easy is 8 by 8 squares with 10 mines."),
          dgettext(
            "dos",
            "Normal is 16 by 16 with 40 mines, and Hard is 32 by 32 with 200 mines."
          ),
          dgettext("dos", "A number tells how many mines touch that square."),
          dgettext(
            "dos",
            "Click the button at the lower right of the menu to change the photo theme."
          )
        ],
        license: "GNU General Public License, Version 3"
      },
      %{
        id: "gnuchess",
        command: "GNUCHESS",
        name: "GNU Chess",
        tagline: dgettext("dos", "Play chess against the computer by typing moves"),
        about: [
          dgettext(
            "dos",
            "GNU Chess plays chess against you. The board is drawn with text characters. You type your move, for example e2e4, and the computer answers with its own move. You can also ask it for a hint or take back moves."
          ),
          dgettext(
            "dos",
            "GNU Chess is a free chess program from the GNU Project, first written by Stuart Cracraft in 1987. This is version 4.0 patch level 60, ported to DOS by Chua Kong Sian and built with Microsoft C 7.0."
          )
        ],
        open: %{
          lines: ["GNUCHESS"],
          note:
            dgettext(
              "dos",
              "It first asks for a level. Type a number from 1 to 10 and press Enter."
            )
        },
        keys: [
          {"1-10 ⏎", dgettext("dos", "Choose the time level at the start")},
          {"e2e4 ⏎", dgettext("dos", "Move from e2 to e4")},
          {"o-o ⏎", dgettext("dos", "Castle on the king side (o-o-o for the queen side)")},
          {"hint ⏎", dgettext("dos", "Show the move the computer expects")},
          {"undo ⏎", dgettext("dos", "Take back the last move")},
          {"remove ⏎", dgettext("dos", "Take back one move for each side")},
          {"switch ⏎", dgettext("dos", "Swap sides with the computer")},
          {"new ⏎", dgettext("dos", "Start a new game")},
          {"help ⏎", dgettext("dos", "List all commands")},
          {"quit ⏎", dgettext("dos", "Leave GNU Chess")}
        ],
        quit: %{
          key: "quit",
          action: dgettext("dos", "Type quit and press Enter to return to the prompt")
        },
        tips: [
          dgettext(
            "dos",
            "A move is the start square and the end square, such as g1f3. You can also type a piece letter and square, such as nf3."
          ),
          dgettext("dos", "To promote a pawn, add the new piece letter, such as e7e8q."),
          dgettext(
            "dos",
            "Level 1 gives the computer 60 moves in 5 minutes, so it answers fast."
          ),
          dgettext("dos", "Type 'list' to write the game to the file CHESS.LST."),
          dgettext("dos", "Type 'reverse' to turn the board around.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "hangman",
        command: "HANGMAN",
        name: "Hangman",
        tagline: dgettext("dos", "Guess the hidden word one letter at a time"),
        about: [
          dgettext(
            "dos",
            "Hangman is the classic word game. The computer picks a secret word and you guess it by typing letters. Each wrong letter adds a part to the drawing, and after seven wrong letters you lose."
          ),
          dgettext(
            "dos",
            "Mateusz Viste wrote Hangman between 2005 and 2007. It has word lists in English, Polish, French, German, Dutch and Hungarian, with themes such as animals, colors, countries and Norse mythology. Other people contributed the German, Dutch and Hungarian parts."
          )
        ],
        open: %{
          lines: ["HANGMAN"],
          note: nil
        },
        keys: [
          {"↑/↓", dgettext("dos", "Move in the menus")},
          {"Tab", dgettext("dos", "Move down in the main menu")},
          {"Enter", dgettext("dos", "Choose the menu item")},
          {"A-Z", dgettext("dos", "Guess a letter")},
          {"Esc", dgettext("dos", "Leave the round, or quit from the main menu")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "In the main menu, quit to the prompt")
        },
        tips: [
          dgettext("dos", "Choose Play, then pick a word list with the arrow keys and Enter."),
          dgettext("dos", "Use Language in the main menu to switch the menu language."),
          dgettext("dos", "Sound On in the main menu turns the sound on or off."),
          dgettext("dos", "Letters you already tried are marked under the drawing.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "qtetris",
        command: "QTETRIS",
        name: "TETRIS Queen",
        tagline: dgettext("dos", "Falling blocks game made as a tribute to the band Queen"),
        about: [
          dgettext(
            "dos",
            "Blocks fall into a well. You move and turn them so they fill complete lines, which then disappear. Besides the classic mode there is a Destroyer mode, where some blocks carry bombs that blow away nearby blocks. Two people can also play side by side on one keyboard."
          ),
          dgettext(
            "dos",
            "David A. Capello wrote it between 1999 and 2002 with the Allegro game library. It follows the idea of Tetris by Alexey Pajitnov. The name comes from the British band Queen, as the whole game is a tribute to them."
          )
        ],
        open: %{
          lines: ["QTETRIS"],
          note: dgettext("dos", "An intro plays first, then the main menu appears.")
        },
        keys: [
          {"↑/↓", dgettext("dos", "Choose in the menus")},
          {"Enter", dgettext("dos", "Confirm a menu choice")},
          {"←/→", dgettext("dos", "Move the block")},
          {"↓", dgettext("dos", "Drop the block faster")},
          {"Delete", dgettext("dos", "Rotate the block left")},
          {"End", dgettext("dos", "Rotate the block right")},
          {"F11", dgettext("dos", "Pause")},
          {"F5/F6", dgettext("dos", "Previous or next song")},
          {"Esc", dgettext("dos", "Open the game menu, or go back")},
          {"Ctrl+Q", dgettext("dos", "Leave the game at once")}
        ],
        quit: %{
          key: "Esc",
          action:
            dgettext(
              "dos",
              "Press Esc in the main menu to leave the game. Ctrl+Q leaves at once."
            )
        },
        tips: [
          dgettext(
            "dos",
            "Clearing several lines at once gives many more points than one line at a time."
          ),
          dgettext("dos", "In Destroyer mode a bad line arrives every 10 seconds, so play fast."),
          dgettext("dos", "Player 2 uses A and D to move, S to drop, and 1 and 2 to rotate."),
          dgettext("dos", "You can change the keys in OPTIONS, then CONTROLS."),
          dgettext(
            "dos",
            "For a new record, move left and right to pick a letter, rotate to change it, and press down to accept."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "row4",
        command: "ROW4",
        name: "Four in a Row",
        tagline: dgettext("dos", "Drop chips into columns and line up four"),
        about: [
          dgettext(
            "dos",
            "Four in a Row is a board game played on an upright grid. Players take turns dropping chips into one of the columns. The first to get four chips in a line wins, across, up or on a diagonal. You can play against a friend or against the computer."
          ),
          dgettext(
            "dos",
            "Andreas K. Foerster wrote it between 2016 and 2023. The same program also runs on GNU/Linux, Windows and the web. This DOS version draws the board with text characters."
          )
        ],
        open: %{
          lines: ["ROW4"],
          note: dgettext("dos", "Choose 1 to play the computer or 2 to play a friend.")
        },
        keys: [
          {"1", dgettext("dos", "At the start: one player against the computer")},
          {"2", dgettext("dos", "At the start: two players")},
          {"1-7", dgettext("dos", "Drop a chip into that column")},
          {"N", dgettext("dos", "Start a new game")},
          {"L", dgettext("dos", "Show the license")},
          {"Q", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Q",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext("dos", "Columns are numbered 1 to 7 above and below the board."),
          dgettext("dos", "Four in a line counts across, up or on a diagonal."),
          dgettext("dos", "Block the other player when they have three in a line."),
          dgettext("dos", "The game ends in a draw when every column is full.")
        ],
        license: "GNU Affero General Public License, version 3 or later"
      },
      %{
        id: "sayswho",
        command: "SAYSWHO",
        name: "SaysWho",
        tagline: dgettext("dos", "Memory game: repeat a growing sequence of tones"),
        about: [
          dgettext(
            "dos",
            "SaysWho is a memory game. The computer lights up blocks and plays a tone for each, one after another. You repeat the same sequence. Each round adds one more step to remember."
          ),
          dgettext(
            "dos",
            "Jerome Shidel wrote it in 2022 with his Danger Engine for DOS games. It plays a tone for each block through the PC speaker, and version 0.2 added Adlib sound."
          )
        ],
        open: %{
          lines: ["SAYSWHO"],
          note: dgettext("dos", "Press a key or click to skip the opening pictures.")
        },
        keys: [
          {dpgettext("dos", "key", "Any key"), dgettext("dos", "Skip the intro, start a round")},
          {"↑", dgettext("dos", "Press the top block")},
          {"↓", dgettext("dos", "Press the bottom block")},
          {"←", dgettext("dos", "Press the left block")},
          {"→", dgettext("dos", "Press the right block")},
          {"8/2/4/6", dgettext("dos", "Same blocks from the number keys")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit the game, then the closing picture is shown")
        },
        tips: [
          dgettext("dos", "Watch and listen first. Play only when the computer has finished."),
          dgettext("dos", "You can also click the blocks with the mouse."),
          dgettext(
            "dos",
            "Saying the directions to yourself, like up, left, left, helps you remember."
          ),
          dgettext("dos", "A wrong block costs a try. When the tries run out, the game is over.")
        ],
        license: "BSD 3-Clause License"
      },
      %{
        id: "senet",
        command: "SENET",
        name: "Senet",
        tagline: dgettext("dos", "Board game from ancient Egypt for two players"),
        about: [
          dgettext(
            "dos",
            "Senet is one of the oldest known board games, from ancient Egypt. Two players race five pieces each along a board of three rows. The game throws sticks for you, and the number of white sides tells how far a piece moves. The first player to move all pieces off the board wins."
          ),
          dgettext(
            "dos",
            "Nobody wrote down the original rules, so historians disagree on the details. Jim Hall chose a common rule set. He first released a Senet program in 2011 and rewrote it for FreeDOS in 2020. This version is for two people at one keyboard."
          )
        ],
        open: %{
          lines: ["SENET"],
          note: nil
        },
        keys: [
          {"←/↑/→/↓", dgettext("dos", "Move to another square")},
          {"+/-", dgettext("dos", "Move forward or back along the path of the board")},
          {"Tab", dgettext("dos", "Jump to your next piece")},
          {"Space", dgettext("dos", "Move the selected piece")},
          {"Enter", dgettext("dos", "Move the selected piece")},
          {"Esc", dgettext("dos", "Ask to quit and forfeit the game")},
          {"Y", dgettext("dos", "Confirm quitting")}
        ],
        quit: %{
          key: "Esc",
          action:
            dgettext(
              "dos",
              "Press Esc, then Y to forfeit. Then press any key to return to the prompt."
            )
        },
        tips: [
          dgettext(
            "dos",
            "Pieces move in a backwards S: left to right, then right to left, then left to right."
          ),
          dgettext("dos", "Landing on the other player's piece swaps the two pieces."),
          dgettext("dos", "Square 27 is a trap that sends you back to square 15."),
          dgettext("dos", "You must reach square 26 with an exact throw before you can go on."),
          dgettext("dos", "If the throw is zero, you lose your turn.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "sudoku86",
        command: "SUDOKU86",
        name: "Sudoku86",
        tagline: dgettext("dos", "Sudoku puzzles for the oldest PCs, played with the mouse"),
        about: [
          dgettext(
            "dos",
            "Sudoku is a number puzzle. Fill the grid so that every row, column and 3 by 3 box holds each digit from 1 to 9 once. Pick a digit on the left panel, then click a square to place it. A right click writes a small note instead."
          ),
          dgettext(
            "dos",
            "Mateusz Viste wrote Sudoku86 in 2014 and 2015. It runs even on PCs with the old 8086 and 8088 processors. It comes with many built-in puzzles of different difficulty."
          )
        ],
        open: %{
          lines: ["SUDOKU86"],
          note: dgettext("dos", "A mouse is required.")
        },
        keys: [
          {dpgettext("dos", "key", "Left click"),
           dgettext("dos", "Choose a digit on the left, or place it in a square")},
          {dpgettext("dos", "key", "Right click"),
           dgettext("dos", "Write or remove a note, or clear a square")},
          {"1-9", dgettext("dos", "Choose a digit")},
          {"Space", dgettext("dos", "Choose the next digit")},
          {"C", dgettext("dos", "Clear the grid")},
          {"N", dgettext("dos", "Load a new puzzle")},
          {"F1", dgettext("dos", "Help")},
          {"F5", dgettext("dos", "Save your game")},
          {"F7", dgettext("dos", "Load your saved game")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext(
            "dos",
            "Digits are placed with the mouse; the keyboard only chooses which digit."
          ),
          dgettext("dos", "Use right click notes to mark the digits a square could still hold."),
          dgettext("dos", "Press N if a puzzle is too hard, to get another one."),
          dgettext(
            "dos",
            "When the grid is solved, a message appears. Press a key or click for the next puzzle."
          )
        ],
        license: "Simplified (2-Clause) BSD License"
      },
      %{
        id: "vitetris",
        command: "VITETRIS",
        name: "Vitetris",
        tagline: dgettext("dos", "Tetris in text mode, close to the early Nintendo games"),
        about: [
          dgettext(
            "dos",
            "Pieces fall into a well. You move and rotate them to fill complete lines, which then disappear. The A-type game goes on as long as you last. In a B-type game the goal is to clear 25 lines."
          ),
          dgettext(
            "dos",
            "Victor Nilsson wrote vitetris between 2007 and 2008. Rotation, scoring, levels and speed follow the early Tetris games by Nintendo. The original Tetris was designed by Alexey Pajitnov in 1985."
          )
        ],
        open: %{
          lines: ["VITETRIS"],
          note: nil
        },
        keys: [
          {"↑/↓", dgettext("dos", "Choose in the menus")},
          {"Enter", dgettext("dos", "Confirm a menu choice")},
          {"←/→", dgettext("dos", "Move the piece")},
          {"↑", dgettext("dos", "Rotate")},
          {"↓", dgettext("dos", "Drop faster")},
          {"Space", dgettext("dos", "Drop at once")},
          {"P", dgettext("dos", "Pause a single-player game (Enter also works)")},
          {"Esc", dgettext("dos", "Leave the game, or go back in the menus")},
          {"Q", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Q",
          action: dgettext("dos", "Quit to the prompt at once")
        },
        tips: [
          dgettext("dos", "Enter Options to change colours, and Input Setup to change keys."),
          dgettext(
            "dos",
            "Space drops the piece straight down, which saves time at higher levels."
          ),
          dgettext(
            "dos",
            "A short delay before a piece locks lets you slide it at the last moment."
          )
        ],
        license: "Simplified (2-Clause) BSD License"
      }
    ]
  end
end
