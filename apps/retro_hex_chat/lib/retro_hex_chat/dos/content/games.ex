# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dos.Content.Games do
  @moduledoc "The DOS PC's games, as the catalogue (`RetroHexChat.Dos.Catalog`) shows them."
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
        id: "eliza",
        command: "ELIZA",
        name: "Eliza",
        tagline: dgettext("dos", "Chat with one of the first computer chatbots"),
        about: [
          dgettext(
            "dos",
            "Eliza is a chat program that acts like a therapist. You type a sentence about how you feel and press Enter. Eliza looks for key words in what you wrote and answers with a question or a comment."
          ),
          dgettext(
            "dos",
            "Michael Day wrote this version in Turbo Pascal in 1988 and gave it to the public domain. He translated it from an older BASIC program for CP/M computers. The package describes Eliza as one of the earliest computer chatbots."
          )
        ],
        open: %{
          lines: ["ELIZA"],
          note: nil
        },
        keys: [
          {dpgettext("dos", "key", "Type a sentence"), dgettext("dos", "Tell Eliza something")},
          {"Enter", dgettext("dos", "Send your sentence and read the answer")},
          {"QUIT ⏎", dgettext("dos", "Leave Eliza")},
          {"STOP ⏎", dgettext("dos", "Also leaves Eliza")}
        ],
        quit: %{
          key: "QUIT",
          action: dgettext("dos", "Type QUIT and press Enter to return to the prompt")
        },
        tips: [
          dgettext("dos", "Write full sentences, such as 'I feel tired' or 'I want a holiday'."),
          dgettext(
            "dos",
            "Eliza reacts to words like 'I feel', 'I want', 'why', 'dream' and 'computer'."
          ),
          dgettext("dos", "If you type the same thing twice, Eliza notices it."),
          dgettext(
            "dos",
            "Eliza does not understand you. It only follows simple word rules, which is the fun of it."
          )
        ],
        license: "Public Domain"
      },
      %{
        id: "empong",
        command: "EMPONG",
        name: "Emeritus Pong",
        tagline: dgettext("dos", "The classic Pong table tennis game"),
        about: [
          dgettext(
            "dos",
            "Emeritus Pong is a copy of Pong, one of the first video games. You move a paddle up and down to hit a ball back to the other side. You can play against the computer, against a friend on the same keyboard, or alone against a wall."
          ),
          dgettext(
            "dos",
            "Mateusz Viste wrote it between 2008 and 2013, with versions for DOS, Windows and Linux. The DOS version plays its sounds on the PC speaker. The original Pong was an arcade game released by Atari in 1972."
          )
        ],
        open: %{
          lines: ["EMPONG"],
          note: nil
        },
        keys: [
          {"↑/↓", dgettext("dos", "Choose in the menu, or move your paddle")},
          {"Enter", dgettext("dos", "Start the chosen menu item")},
          {"Keypad -", dgettext("dos", "Move the second player's paddle up")},
          {"Keypad +", dgettext("dos", "Move the second player's paddle down")},
          {"P", dgettext("dos", "Pause the game; any key resumes")},
          {"Esc", dgettext("dos", "Leave the game, or quit from the menu")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "In the main menu, quit to the prompt")
        },
        tips: [
          dgettext("dos", "Choose 'Play vs CPU' for a game against the computer."),
          dgettext(
            "dos",
            "In 'Play solo' you play alone against a wall, and the screen shows the speed instead of a score."
          ),
          dgettext("dos", "'Pong Clock' is a demo that shows the time in place of the scores."),
          dgettext("dos", "The ball gets faster as the rally goes on.")
        ],
        license: "GNU General Public License, Version 3"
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
        id: "ivan",
        command: "IVAN",
        name: "IVAN",
        tagline: dgettext("dos", "A graphical roguelike adventure with permanent death"),
        about: [
          dgettext(
            "dos",
            "IVAN is a roguelike game: you lead one hero through dungeons that are different each time, fighting monsters and finding items. It uses graphics instead of letters and tracks every body part, so you can lose an arm or a leg. When your hero dies, the save is gone."
          ),
          dgettext(
            "dos",
            "The full name, Iter Vehemens ad Necem, is Latin for 'Violent Road to Death'. Timo Kiviluoto created it, and it is copyright 2001 to 2004. This is version 0.50, built for DOS with DJGPP."
          )
        ],
        open: %{
          lines: ["IVAN"],
          note: nil
        },
        keys: [
          {"1-5", dgettext("dos", "Choose in the main menu (5 is Quit)")},
          {dpgettext("dos", "key", "Arrow keys"), dgettext("dos", "Move or attack")},
          {"Home/PgUp/End/PgDn", dgettext("dos", "Move diagonally")},
          {"?", dgettext("dos", "Show all keys")},
          {"i", dgettext("dos", "Show the inventory")},
          {",", dgettext("dos", "Pick up items")},
          {"<  >", dgettext("dos", "Go up or down stairs")},
          {"h", dgettext("dos", "Rest and heal")},
          {"S", dgettext("dos", "Save the game")},
          {"Q", dgettext("dos", "Quit the game (asks to confirm)")}
        ],
        quit: %{
          key: "5",
          action: dgettext("dos", "In the main menu, choose Quit to return to the prompt")
        },
        tips: [
          dgettext("dos", "Press ? in the game to see every command."),
          dgettext("dos", "Choose Start Game and type a name for your hero."),
          dgettext("dos", "Death is permanent. You get one life per game."),
          dgettext(
            "dos",
            "The numbers on the right are your attributes, such as Dex for dexterity and Per for perception."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "lincrawl",
        command: "LINCRAWL",
        name: "Linley's Dungeon Crawl",
        tagline: dgettext("dos", "A classic text roguelike: find the Orb of Zot"),
        about: [
          dgettext(
            "dos",
            "Dungeon Crawl is a roguelike game drawn with letters and symbols. You choose a species and a class, then go down into a dungeon that is different each game. Your goal is to bring back the Orb of Zot from the depths."
          ),
          dgettext(
            "dos",
            "Linley Henzell created Crawl, and this is version 4.0.0 beta 26. It is a descendant of the old game Rogue. Jude Hungerford built this DOS version in 2003."
          )
        ],
        open: %{
          lines: ["LINCRAWL"],
          note: nil
        },
        keys: [
          {"h j k l y u b n",
           dgettext("dos", "Move in eight directions (or the keypad with Num Lock off)")},
          {"?", dgettext("dos", "List all commands")},
          {"x", dgettext("dos", "Examine what is on the screen")},
          {"o", dgettext("dos", "Open a door")},
          {"<  >", dgettext("dos", "Climb stairs up or down")},
          {"g / ,", dgettext("dos", "Pick up an item")},
          {"i", dgettext("dos", "Show the inventory")},
          {"s / .", dgettext("dos", "Rest for one turn")},
          {"S", dgettext("dos", "Save the game and exit")},
          {"Q", dgettext("dos", "Quit (your hero dies)")}
        ],
        quit: %{
          key: "X",
          action:
            dgettext("dos", "At the start: press Enter for the name, then X in the species menu")
        },
        tips: [
          dgettext("dos", "Your first heroes will not last long. That is normal."),
          dgettext("dos", "A dwarf, orc, ogre or troll Fighter is a good first choice."),
          dgettext("dos", "Fight in corridors so monsters come to you one at a time."),
          dgettext("dos", "Rest to heal between fights, and run away from what you cannot beat."),
          dgettext("dos", "Press X for a map of the whole level.")
        ],
        license: "Crawl General Public License"
      },
      %{
        id: "liquiwar",
        command: "LIQUIWAR",
        name: "Liquid War",
        tagline: dgettext("dos", "Lead an army of liquid and swallow your rivals"),
        about: [
          dgettext(
            "dos",
            "In Liquid War you do not shoot. You move a cursor, and your army of thousands of tiny fighters flows toward it by the shortest path. When your fighters press against enemy fighters, they eat them and the enemies join your color. The team with the most fighters wins."
          ),
          dgettext(
            "dos",
            "Thomas Colcombet invented the rules while working on shortest path algorithms. Christian Mauduit, known as U-Foot, wrote the later versions between 1998 and 2007. This is version 5.6.4. Up to six teams can play, and the game is made for many players."
          )
        ],
        open: %{
          lines: ["LIQUIWAR"],
          note: dgettext("dos", "Use the mouse in the menus. Click Play to start.")
        },
        keys: [
          {dpgettext("dos", "key", "Arrow keys"),
           dgettext("dos", "Move your cursor (first team)")},
          {"F3", dgettext("dos", "Pause the game")},
          {"F1", dgettext("dos", "Show or hide the info zone")},
          {"F2", dgettext("dos", "Move the info zone around the screen")},
          {"F4", dgettext("dos", "Turn the wave effect on or off")},
          {"Esc", dgettext("dos", "End the current round")},
          {"F10", dgettext("dos", "Quit the game at once")}
        ],
        quit: %{
          key: "F10",
          action: dgettext("dos", "Quit to the prompt at once, without asking")
        },
        tips: [
          dgettext("dos", "Try to surround the other team. It works well."),
          dgettext("dos", "Do not keep your cursor still in the middle of your own fighters."),
          dgettext("dos", "The computer plays poorly, so it is a good first opponent."),
          dgettext("dos", "Open Teams to set who controls each team and to change the keys."),
          dgettext("dos", "Open Map to choose another battlefield.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "mistral",
        command: "MISTRAL",
        name: "The Mistral Report",
        tagline: dgettext("dos", "A spy game: explore hideouts across Europe"),
        about: [
          dgettext(
            "dos",
            "The Mistral Report: Invisible Affairs is a turn-based spy role-playing game. You visit hideouts in cities across Europe, explore them in a 3D view, avoid being seen, free captured agents and collect clues that lead to the next mission."
          ),
          dgettext(
            "dos",
            "Daniel Monteiro made the game, with code by Mateus Mesquita and art by Livia Valle. It is copyright 2018 to 2020 by The Brotherhood of 13th. Some textures come from the Stone Soup project, and the city pictures come from public photo collections."
          )
        ],
        open: %{
          lines: ["MISTRAL"],
          note:
            dgettext(
              "dos",
              "First it asks for a sound driver: press 4 for no sound. The main menu takes a moment before it answers keys."
            )
        },
        keys: [
          {"1-4", dgettext("dos", "Choose the sound at the start")},
          {"↑/↓", dgettext("dos", "Move forward and back, or move in menus")},
          {"←/→", dgettext("dos", "Turn")},
          {"S / D", dgettext("dos", "Step left or right")},
          {"Enter / Z", dgettext("dos", "Choose, or shoot")},
          {"X", dgettext("dos", "Aim before you shoot")},
          {"C", dgettext("dos", "Pick up objects")},
          {"Esc / Q", dgettext("dos", "Go back, or quit from the main menu")}
        ],
        quit: %{
          key: "↓ ⏎",
          action: dgettext("dos", "In the main menu, move down to Quit and press Enter")
        },
        tips: [
          dgettext("dos", "Read Help in the main menu for the story and controls."),
          dgettext("dos", "You must aim with X before you can shoot."),
          dgettext("dos", "Move along the walls to stay hidden and avoid detection."),
          dgettext("dos", "Find the captured agents and collect all the information you can.")
        ],
        license: "GNU General Public License, Version 3"
      },
      %{
        id: "nethack",
        command: "NETHACK",
        name: "NetHack",
        tagline: dgettext("dos", "Classic dungeon adventure drawn with text symbols"),
        about: [
          dgettext(
            "dos",
            "NetHack is a single player adventure in a dungeon drawn with letters and symbols. You are the @ sign. You explore each level, fight monsters, collect items and take the stairs down. To win, you must find the Amulet of Yendor deep in the dungeon and bring it back out."
          ),
          dgettext(
            "dos",
            "It descends from Rogue and from Hack, which Jay Fenlason wrote. Mike Stephenson merged several versions of Hack into NetHack, and a development team has continued it since. This is version 3.6.7, released in 2023."
          )
        ],
        open: %{
          lines: ["NETHACK"],
          note: dgettext("dos", "The game first asks for your name. Type one and press Enter.")
        },
        keys: [
          {"←/↑/→/↓", dgettext("dos", "Move one step")},
          {"1-9", dgettext("dos", "Move in the direction of the number pad, diagonals included")},
          {">", dgettext("dos", "Go down the stairs")},
          {"<", dgettext("dos", "Go up the stairs")},
          {",", dgettext("dos", "Pick up what is on the floor")},
          {"i", dgettext("dos", "Show what you carry")},
          {"s", dgettext("dos", "Search for hidden doors and traps")},
          {"/", dgettext("dos", "Ask what a symbol on the screen means")},
          {"?", dgettext("dos", "Help menu")},
          {"S", dgettext("dos", "Save the game and leave")},
          {"Esc", dgettext("dos", "Cancel a question")}
        ],
        quit: %{
          key: "#quit",
          action:
            dgettext(
              "dos",
              "Type #quit and press Enter, then answer y. The game ends without saving."
            )
        },
        tips: [
          dgettext(
            "dos",
            "When asked \"Shall I pick a character for you?\", answer y and the game chooses one for you."
          ),
          dgettext("dos", "Walk into a monster to attack it."),
          dgettext("dos", "Press / and point at anything on the map to learn what it is."),
          dgettext(
            "dos",
            "Press S to save. Start again with the same name and your game continues."
          ),
          dgettext("dos", "Press ? whenever you are lost. The help menu lists every command.")
        ],
        license: "NetHack General Public License"
      },
      %{
        id: "nge_nibb",
        command: "NGE_NIBB",
        name: "NGE Nibbles",
        tagline: dgettext("dos", "Snake game: steer a growing worm to the food"),
        about: [
          dgettext(
            "dos",
            "You steer a worm around the screen with the arrow keys. Each piece of food you eat makes the worm longer. Eat all the food on a level to move to the next one. Hitting an obstacle costs a life."
          ),
          dgettext(
            "dos",
            "Andrea Fazzi wrote this graphical version of the classic snake game around 2000, in C++ with a small VGA graphics engine. It is free software under the GNU GPL."
          )
        ],
        open: %{
          lines: ["NGE_NIBB"],
          note: dgettext("dos", "Press Enter on the title screen to start.")
        },
        keys: [
          {"Enter", dgettext("dos", "Start the game from the title screen")},
          {"↑", dgettext("dos", "Turn up")},
          {"↓", dgettext("dos", "Turn down")},
          {"←", dgettext("dos", "Turn left")},
          {"→", dgettext("dos", "Turn right")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt, from the title screen or during play")
        },
        tips: [
          dgettext("dos", "The worm never stops, so plan your turns early."),
          dgettext("dos", "The worm grows with each bite, so the level gets harder as you eat."),
          dgettext("dos", "There is no pause key. Press Esc only when you want to stop.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "noudar",
        command: "NOUDAR",
        name: "Dungeons of Noudar 3D",
        tagline: dgettext("dos", "3D dungeon crawler in the style of 1990s role-playing games"),
        about: [
          dgettext(
            "dos",
            "You walk through a dungeon seen through your own eyes, one step at a time. You play an old knight who was once a priest, sent to a citadel to stop a demon. You fight monks and fallen warriors and pick up weapons and items on the way."
          ),
          dgettext(
            "dos",
            "Daniel Monteiro wrote it in C++ as a love letter to the role-playing games of the 1990s. It began as a virtual reality game for Android and later moved to real DOS. This is version 1.2, from 2022."
          )
        ],
        open: %{
          lines: ["NOUDAR"],
          note: dgettext("dos", "First press a number to choose the sound. 4 means no sound.")
        },
        keys: [
          {"Enter", dgettext("dos", "Start, and continue past story screens")},
          {"↑", dgettext("dos", "Step forward")},
          {"↓", dgettext("dos", "Step back")},
          {"←/→", dgettext("dos", "Turn left or right")},
          {"Z/X", dgettext("dos", "Step sideways to the left or right")},
          {"A", dgettext("dos", "Pick up an item")},
          {"S", dgettext("dos", "Switch to your next item")},
          {"Space", dgettext("dos", "Use the current item")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt during play")
        },
        tips: [
          dgettext(
            "dos",
            "At the sound menu, 1 is the PC speaker, 2 is Adlib and 5 quits at once."
          ),
          dgettext("dos", "Each chapter opens with a story screen. Press Enter to continue."),
          dgettext("dos", "Use Z and X to step sideways without turning."),
          dgettext("dos", "Press S to see your other items, then Space to use the one shown.")
        ],
        license: "Modified BSD (2-Clause) License"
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
        id: "smiley",
        command: "SMILEY",
        name: "Smiley",
        tagline: dgettext("dos", "Pong-style game: keep the smiley face in play"),
        about: [
          dgettext(
            "dos",
            "Smiley is a simple game in the style of Pong. A smiley face bounces around the screen and you move a paddle to keep it from getting past you. You earn points as it bounces, and the game speeds up as the score grows."
          ),
          dgettext(
            "dos",
            "Jerome Shidel made it in 2021, mostly to test his Danger Engine for DOS games. It is an early alpha version. A mouse is highly recommended."
          )
        ],
        open: %{
          lines: ["SMILEY"],
          note: nil
        },
        keys: [
          {"Space", dgettext("dos", "Launch the smiley")},
          {dpgettext("dos", "key", "Mouse"),
           dgettext("dos", "Move the paddle; a click launches the smiley")},
          {"↑/↓", dgettext("dos", "Move the paddle up or down")},
          {"←/→", dgettext("dos", "Move the paddle left or right")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt; your final score is shown")
        },
        tips: [
          dgettext("dos", "Press Space or click to send the smiley moving."),
          dgettext("dos", "The mouse gives finer control than the arrow keys."),
          dgettext("dos", "A smiley that leaves the screen costs a life."),
          dgettext("dos", "Reaching certain scores earns an extra life.")
        ],
        license: "BSD 3-Clause License"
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
      },
      %{
        id: "zmiy",
        command: "ZMIY",
        name: "Zmiy",
        tagline: dgettext("dos", "Fast snake game for the oldest PCs"),
        about: [
          dgettext(
            "dos",
            "You steer a snake with the arrow keys and collect items for points. Hitting an obstacle kills the snake. If you have 100 points at that moment, they pay for a new try at the same level. Otherwise the game is over."
          ),
          dgettext(
            "dos",
            "Mateusz Viste wrote Zmiy between 2013 and 2015. It runs even on PCs with the old 8086 and 8088 processors. It draws its graphics with text characters in an 80 by 50 text mode."
          )
        ],
        open: %{
          lines: ["ZMIY"],
          note: nil
        },
        keys: [
          {"↑/↓/←/→", dgettext("dos", "Change the direction of the snake")},
          {"Enter", dgettext("dos", "Pause, or continue after a message")},
          {"P", dgettext("dos", "Pause")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt at once")
        },
        tips: [
          dgettext("dos", "Each item is worth 10 points."),
          dgettext(
            "dos",
            "A higher score makes the snake faster at the start of the next level."
          ),
          dgettext("dos", "Losing a life costs 100 points, so the game also slows down again."),
          dgettext("dos", "Run ZMIY /? to see its options.")
        ],
        license: "Simplified (2-Clause) BSD License"
      }
    ]
  end
end
