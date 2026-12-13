# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dos.Content.Adventures do
  @moduledoc "The DOS PC's adventures, role-playing games and dungeons, as the catalogue (`RetroHexChat.Dos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "zork",
        command: "ZORK1",
        name: "Zork I, II and III",
        tagline: dgettext("dos", "The text adventures that made the genre famous"),
        about: [
          dgettext(
            "dos",
            "Zork is a world you explore by typing. The screen describes where you are, and you answer with short sentences like OPEN MAILBOX or GO NORTH. You collect treasures, solve puzzles and try not to be eaten by a grue in the dark."
          ),
          dgettext(
            "dos",
            "Tim Anderson, Marc Blank, Bruce Daniels and Dave Lebling wrote the first Zork at MIT in the late 1970s. Infocom split it into three games for home computers. Microsoft released their source under the MIT License in 2025, and these are Infocom's own story files, played with the Frotz interpreter."
          )
        ],
        open: %{
          lines: ["ZORK1"],
          note: dgettext("dos", "The game starts at once, west of a white house.")
        },
        variants: [
          %{command: "ZORK2", name: "Zork II: The Wizard of Frobozz"},
          %{command: "ZORK3", name: "Zork III: The Dungeon Master"}
        ],
        keys: [
          {"N / S / E / W", dgettext("dos", "Walk north, south, east or west")},
          {"U / D", dgettext("dos", "Go up or down")},
          {"LOOK", dgettext("dos", "Describe the place again")},
          {"INVENTORY", dgettext("dos", "List what you carry")},
          {"TAKE / DROP", dgettext("dos", "Pick something up or put it down")},
          {"Alt+U", dgettext("dos", "Undo your last move")},
          {"QUIT", dgettext("dos", "End the game")}
        ],
        quit: %{
          key: "QUIT ⏎",
          action: dgettext("dos", "Type QUIT, answer Y, then press any key")
        },
        tips: [
          dgettext(
            "dos",
            "Draw a map on paper as you go. Every place has exits in several directions."
          ),
          dgettext("dos", "EXAMINE everything you find. Many answers hide in the descriptions."),
          dgettext("dos", "Never walk into a dark place without a light."),
          dgettext("dos", "You can type several commands on one line, joined by THEN.")
        ],
        license: "MIT License (Microsoft, 2025)"
      },
      %{
        id: "titanic",
        command: "TITANIC",
        name: "Beyond the Titanic",
        tagline: dgettext("dos", "Survive the sinking of the Titanic, in text"),
        about: [
          dgettext(
            "dos",
            "You stand on the deck of the Titanic on her first voyage, and you know how that night ends. Your goal is to survive and find your way home, typing sentences like OPEN HATCH THEN CLIMB DOWN THE LADDER. The game understands over 750 words and plays sound effects through the PC speaker."
          ),
          dgettext(
            "dos",
            "Scott Miller wrote it in 1986, the year before he founded Apogee, which went on to publish Commander Keen and Duke Nukem. Apogee released it as freeware in 1998 and its source code under the GNU GPL in 2009."
          )
        ],
        open: %{
          lines: ["TITANIC"],
          note:
            dgettext(
              "dos",
              "It asks two questions first: press Y for a color screen and 1 for one disk drive. Then press a key twice."
            )
        },
        keys: [
          {"EX", dgettext("dos", "Examine something closely")},
          {"I", dgettext("dos", "List what you carry")},
          {"N / S / E / W", dgettext("dos", "Walk in a direction")},
          {"L", dgettext("dos", "Look around again")},
          {"DIAGNOSE", dgettext("dos", "Check your health and hunger")},
          {"SCORE", dgettext("dos", "Show your score")},
          {"QUIT", dgettext("dos", "End the game")}
        ],
        quit: %{
          key: "QUIT ⏎",
          action: dgettext("dos", "Type QUIT, press N to skip saving, then Y")
        },
        tips: [
          dgettext("dos", "Examine everything and make a map as you move."),
          dgettext(
            "dos",
            "Every puzzle has a logical answer: ask yourself what you would do if you were there."
          ),
          dgettext(
            "dos",
            "Keep an eye on hunger and cold. DIAGNOSE tells you how you are doing."
          ),
          dgettext(
            "dos",
            "The game still talks about registering, but that offer ended long ago."
          )
        ],
        license: "GNU General Public License, Version 2 (Apogee, 2009)"
      },
      %{
        id: "supernova",
        command: "NOVA",
        name: "Supernova",
        tagline: dgettext("dos", "A science fiction text adventure from Apogee"),
        about: [
          dgettext(
            "dos",
            "You begin as a miner on a remote planet, with nothing to look forward to but another hard day in the mines, until something far bigger comes your way. You read each description, examine what looks important and type sentences like SHOOT THE CREATURE WITH THE RAY GUN. The game knows over 1000 words."
          ),
          dgettext(
            "dos",
            "Scott Miller wrote Supernova in 1986, as a follow-up to Beyond the Titanic, before Apogee's platform games. It was released as freeware in 1998 and its source code under the GNU GPL in 2009."
          )
        ],
        open: %{
          lines: ["NOVA"],
          note:
            dgettext(
              "dos",
              "Press C for color, then a key twice. It asks for your code name: type any name and press Enter."
            )
        },
        keys: [
          {"CLUE", dgettext("dos", "Get a hint for the place you are in")},
          {"EX", dgettext("dos", "Examine something closely")},
          {"I", dgettext("dos", "List what you carry")},
          {"N / S / E / W", dgettext("dos", "Walk in a direction")},
          {"L", dgettext("dos", "Look around again")},
          {"VERBS", dgettext("dos", "List the words the game knows")},
          {"QUIT", dgettext("dos", "End the game")}
        ],
        quit: %{
          key: "QUIT ⏎",
          action: dgettext("dos", "Type QUIT, then Y to confirm")
        },
        tips: [
          dgettext("dos", "Stuck? Type CLUE for a hint about where you are."),
          dgettext("dos", "Join commands with a period or THEN: EAST. NORTH. OPEN HATCH."),
          dgettext("dos", "The game reads only the first seven letters of each word."),
          dgettext(
            "dos",
            "Talk to someone by typing their name first: ALIENS, TELL ME ABOUT THE CRYSTAL."
          )
        ],
        license: "GNU General Public License, Version 2 (Apogee, 2009)"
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
        id: "zzt",
        command: "ZZT",
        name: "ZZT",
        tagline:
          dgettext("dos", "Adventures made of text characters, and an editor to make your own"),
        about: [
          dgettext(
            "dos",
            "In ZZT you are a smiley face in worlds drawn with text characters. You collect gems and keys, shoot creatures, push boulders and read scrolls that tell the story. It comes with four worlds: Town of ZZT, Caves, Dungeons and City."
          ),
          dgettext(
            "dos",
            "Tim Sweeney made ZZT in 1991, and it was the first game of Epic MegaGames, today's Epic Games. Its board editor let players build their own worlds, and thousands were shared on bulletin boards. Epic has let it be passed on at no charge since 1997."
          )
        ],
        open: %{
          lines: ["ZZT"],
          note:
            dgettext(
              "dos",
              "Press K for the keyboard and C for color. Press Esc to close the About box, W to pick a world and P to play."
            )
        },
        keys: [
          {"← ↑ → ↓", dgettext("dos", "Move")},
          {"Shift+Arrows", dgettext("dos", "Shoot in that direction")},
          {"T", dgettext("dos", "Light a torch in dark rooms")},
          {"P", dgettext("dos", "Pause the game")},
          {"S", dgettext("dos", "Save the game")},
          {"E", dgettext("dos", "Open the board editor, at the title screen")},
          {"Q", dgettext("dos", "Leave the world for the title screen, or quit ZZT from there")}
        ],
        quit: %{
          key: "Q",
          action: dgettext("dos", "At the title screen, press Q, then Y")
        },
        tips: [
          dgettext("dos", "Start with the Town of ZZT: it is the original adventure."),
          dgettext("dos", "Touch a scroll to read it, and walk into people to talk."),
          dgettext("dos", "Ammo and torches run out, so pick up every one you see."),
          dgettext("dos", "Try the board editor: it is how a generation learned to make games.")
        ],
        license: "Epic MegaGames license: distributed at no charge"
      },
      %{
        id: "superzzt",
        command: "SUPERZZT",
        name: "Super ZZT",
        tagline: dgettext("dos", "ZZT's sequel, with bigger scrolling worlds"),
        about: [
          dgettext(
            "dos",
            "Super ZZT keeps ZZT's text-character worlds but makes each board larger than the screen, scrolling as you move. It comes with three adventures: Proving Grounds, Lost Forest and Monster Zoo."
          ),
          dgettext(
            "dos",
            "Allen Pilgrim and Tim Sweeney made it at Epic MegaGames in 1991. Like ZZT, Epic has let it be passed on at no charge since 1997."
          )
        ],
        open: %{
          lines: ["SUPERZZT"],
          note: dgettext("dos", "Press K for the keyboard and C for color, then P to play.")
        },
        keys: [
          {"← ↑ → ↓", dgettext("dos", "Move")},
          {"Shift+Arrows", dgettext("dos", "Shoot in that direction")},
          {"P", dgettext("dos", "Play, at the title screen")},
          {"I", dgettext("dos", "Read the introduction, at the title screen")},
          {"Q", dgettext("dos", "Leave the world for the title screen, or quit ZZT from there")}
        ],
        quit: %{
          key: "Q",
          action: dgettext("dos", "At the title screen, press Q, then Y")
        },
        tips: [
          dgettext("dos", "Read the introduction first: it explains the new items."),
          dgettext("dos", "The board scrolls with you, so explore its edges."),
          dgettext("dos", "Proving Grounds is the gentlest of the three worlds.")
        ],
        license: "Epic MegaGames license: distributed at no charge"
      },
      %{
        id: "umoria",
        command: "MORIA",
        name: "Umoria",
        tagline: dgettext("dos", "Descend into the Mines of Moria to face the Balrog"),
        about: [
          dgettext(
            "dos",
            "Umoria is a dungeon adventure drawn with letters and symbols, like Rogue and NetHack. You create a hero, shop in the town at the top, then take the stairs down into the mines. Each level is deeper and more dangerous, and the Balrog waits at the bottom."
          ),
          dgettext(
            "dos",
            "Robert Alan Koeneke wrote Moria in 1983 at the University of Oklahoma, inspired by Tolkien. James E. Wilson rewrote it as Umoria, and David Grabiner kept it going. All its authors agreed to release it under the GNU GPL in 2008."
          )
        ],
        open: %{
          lines: ["MORIA"],
          note:
            dgettext(
              "dos",
              "Press Esc after the news. Then choose your race, sex and class with letters, press Esc to accept your abilities, and type a name."
            )
        },
        keys: [
          {"h j k l y u b n",
           dgettext("dos", "Walk in eight directions (the arrow keys walk too)")},
          {"x", dgettext("dos", "Look at what is around you, one thing at a time")},
          {"> / <", dgettext("dos", "Go down or up the stairs")},
          {"i", dgettext("dos", "List what you carry")},
          {"w", dgettext("dos", "Wield a weapon or wear armor")},
          {"?", dgettext("dos", "Show every command")},
          {"Ctrl+X", dgettext("dos", "Save the game and leave Moria")}
        ],
        quit: %{
          key: "Ctrl+X",
          action:
            dgettext("dos", "Save the game and leave it, then press Enter and the space bar")
        },
        tips: [
          dgettext(
            "dos",
            "The numbered doors in town are shops. Walk into one to buy food, armor and torches."
          ),
          dgettext("dos", "A warrior is the easiest hero to start with."),
          dgettext(
            "dos",
            "Every letter on the map is a monster. Press x to look at each thing around you and learn its name."
          ),
          dgettext(
            "dos",
            "The digits above the letters start a repeat count for the next command; they do not walk."
          ),
          dgettext("dos", "The save stays only until you close the tab.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "lure",
        command: "LURE",
        name: "Lure of the Temptress",
        tagline:
          dgettext("dos", "Revolution's first adventure: escape the enchantress's dungeon"),
        about: [
          dgettext(
            "dos",
            "Lure of the Temptress is a point-and-click adventure. You are Diermot, a peasant locked in a dungeon after the enchantress Selena takes over the town, and you explore, talk and solve puzzles to free it. The people of the town go about their own lives while you play."
          ),
          dgettext(
            "dos",
            "Revolution Software made it in 1992, before Beneath a Steel Sky and Broken Sword, and later released it as freeware. This is the original DOS program."
          )
        ],
        open: %{
          lines: ["LURE"],
          note:
            dgettext(
              "dos",
              "The opening story plays by itself for a few minutes: press Esc to skip it. When the game asks a question from the manual, use the menu at the top to restart instead: that skips it."
            )
        },
        keys: [
          {"Esc", dgettext("dos", "Skip the opening story")},
          {dpgettext("dos", "key", "Click"), dgettext("dos", "Walk, look and pick actions")},
          {dgettext("dos", "Top of the screen"),
           dgettext("dos", "The menu: restart, save and restore")}
        ],
        quit: %{
          key: nil,
          action:
            dgettext(
              "dos",
              "It is played with the mouse and has no keyboard way out: use Restart in the PC's tab"
            )
        },
        tips: [
          dgettext("dos", "Right-click a person or object for the list of actions."),
          dgettext("dos", "Ratpouch, your companion, can be asked to do things for you."),
          dgettext("dos", "The Arcade also plays this game, through ScummVM.")
        ],
        license: "Freeware (Revolution Software)"
      }
    ]
  end
end
