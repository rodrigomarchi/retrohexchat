# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dos.Content.Action do
  @moduledoc "The DOS PC's action and arcade games, as the catalogue (`RetroHexChat.Dos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "kroz",
        command: "KINGDOM",
        name: "Kroz",
        tagline: dgettext("dos", "Apogee's first game: whip your way through text-mode dungeons"),
        about: [
          dgettext(
            "dos",
            "In Kroz you are a smiley face in dungeons drawn with text characters. Monsters chase you, and touching one costs you gems, which are your life. You crack walls with your whip, collect keys and treasure, teleport out of trouble and look for the stairs to the next level."
          ),
          dgettext(
            "dos",
            "Scott Miller made Kroz in 1987, and it founded Apogee, the shareware publisher behind Commander Keen and Duke Nukem. Its games were sold as episodes: try the first for free, then order the rest by mail. Apogee released the whole series as freeware with its source code under the GNU GPL in 2009."
          )
        ],
        open: %{
          lines: ["KINGDOM"],
          note:
            dgettext(
              "dos",
              "Press C for color, N for Novice, N to skip the instructions, then any key to begin. Each game of the series has its own command."
            )
        },
        variants: [
          %{command: "CAVERNS", name: "Caverns of Kroz"},
          %{command: "CASTLE", name: "Castle of Kroz"},
          %{command: "KINGDOM2", name: "Kingdom of Kroz II"},
          %{command: "CAVERNS2", name: "Caverns of Kroz II"},
          %{command: "SHRINE", name: "Shrine of Kroz"},
          %{command: "RETURN", name: "Return to Kroz"},
          %{command: "TEMPLE", name: "Temple of Kroz"},
          %{command: "CRUSADE", name: "The Final Crusade of Kroz"},
          %{command: "LOSTKROZ", name: "The Lost Adventures of Kroz"},
          %{command: "KROZHINT", name: "Hints for Kroz"}
        ],
        keys: [
          {"← ↑ → ↓", dgettext("dos", "Move")},
          {"Home / PgUp / End / PgDn", dgettext("dos", "Move diagonally")},
          {"I J K M",
           dgettext("dos", "Move up, left, right or down with letters, as on a phone")},
          {"U O N ,", dgettext("dos", "Move diagonally with letters")},
          {"W", dgettext("dos", "Crack your whip around you")},
          {"T", dgettext("dos", "Teleport to a random place")},
          {"P", dgettext("dos", "Pause the game")},
          {"S / R", dgettext("dos", "Save or restore the game")},
          {"Q", dgettext("dos", "Quit the game, after a Y to confirm")}
        ],
        quit: %{
          key: "Q",
          action: dgettext("dos", "Press Q, then Y to confirm")
        },
        tips: [
          dgettext(
            "dos",
            "Touch every new object once: a line at the bottom tells you what it is."
          ),
          dgettext("dos", "Fast monsters cost three gems, slow ones only one."),
          dgettext("dos", "Whips are better spent on crumbled walls than on monsters."),
          dgettext(
            "dos",
            "Scott Miller's own play order: Caverns, Kingdom, Return, Temple, The Final Crusade, Kingdom II."
          )
        ],
        license: "GNU General Public License, Version 2 (Apogee, 2009)"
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
      },
      %{
        id: "sopwith",
        command: "SOPWITH",
        name: "Sopwith",
        tagline: dgettext("dos", "Fly a biplane over the countryside and bomb the enemy base"),
        about: [
          dgettext(
            "dos",
            "In Sopwith you fly a little First World War biplane side to side over hills, factories and fuel tanks. You take off from your base, shoot down enemy planes, drop bombs on their buildings, and fly home to refuel and rearm before you run out."
          ),
          dgettext(
            "dos",
            "David L. Clark wrote it in 1984 at BMB Compuscience in Canada, and it became one of the best-known games of the first IBM PCs. He released this Author's Edition under the GNU GPL in 2003."
          )
        ],
        open: %{
          lines: ["SOPWITH"],
          note: dgettext("dos", "Press S for a single player, then N for novice.")
        },
        keys: [
          {"X / Z", dgettext("dos", "Speed up or slow down")},
          {", / /", dgettext("dos", "Pull the nose up or push it down")},
          {".", dgettext("dos", "Flip the plane over")},
          {dpgettext("dos", "key", "Space"), dgettext("dos", "Fire the machine gun")},
          {"B", dgettext("dos", "Drop a bomb")},
          {"H", dgettext("dos", "Fly back home to land")},
          {"S", dgettext("dos", "Turn the sound on or off")}
        ],
        quit: %{
          key: "Ctrl+Break",
          action: dgettext("dos", "Press Ctrl+Break, then N if DOS asks about the batch file")
        },
        tips: [
          dgettext("dos", "Gain speed on the runway with X before you pull up."),
          dgettext("dos", "Press H to fly home automatically when fuel or bombs run low."),
          dgettext(
            "dos",
            "The radar strip at the bottom shows the whole map and where the targets are."
          ),
          dgettext("dos", "Ctrl+Break is Ctrl with the Pause/Break key.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "liero",
        command: "LIERO",
        name: "Liero",
        tagline: dgettext("dos", "Two worms, a destructible cave and forty weapons"),
        about: [
          dgettext(
            "dos",
            "Liero is a real-time duel between two worms in a cave you can dig through. Each worm swings a ninja rope, jumps and picks among dozens of weapons, from shotguns to mines, and the walls crumble under every blast. Two people share the keyboard."
          ),
          dgettext(
            "dos",
            "Joosa Riekkinen made Liero in Finland in 1998, and it became a favourite of Finnish players. He released its data and program under the WTFPL, one of the most permissive licenses there is."
          )
        ],
        open: %{
          lines: ["LIERO"],
          note: dgettext("dos", "Press a key, then choose NEW GAME in the menu.")
        },
        keys: [
          {"D / G", dgettext("dos", "Player 1: move left or right")},
          {"R / F", dgettext("dos", "Player 1: aim up or down")},
          {"Left Ctrl", dgettext("dos", "Player 1: fire")},
          {"Left Alt", dgettext("dos", "Player 1: jump")},
          {"← → ↑ ↓", dgettext("dos", "Player 2: move and aim")},
          {"Right Ctrl", dgettext("dos", "Player 2: fire")},
          {"Esc", dgettext("dos", "Back to the menu")}
        ],
        quit: %{
          key: "Esc ⏎",
          action: dgettext("dos", "In the menu, press Esc to reach QUIT TO OS, then Enter")
        },
        tips: [
          dgettext("dos", "Hold the change-weapon key and press left or right to pick a weapon."),
          dgettext("dos", "Change weapon plus jump throws the ninja rope."),
          dgettext("dos", "Dig by holding one direction and tapping the other one quickly."),
          dgettext("dos", "In OPTIONS you can play against the computer.")
        ],
        license: "WTFPL (Joosa Riekkinen)"
      },
      %{
        id: "kenslab",
        command: "KENLAB",
        name: "Ken's Labyrinth",
        tagline: dgettext("dos", "A 3D maze full of monsters, by the author of the Build engine"),
        about: [
          dgettext(
            "dos",
            "Ken's Labyrinth is a first-person maze game: you walk through corridors, collect keys and coins, open doors and shoot the creatures that chase you. Soda and slot machines sell you power-ups, and there are three episodes to finish."
          ),
          dgettext(
            "dos",
            "Ken Silverman wrote it as a teenager, and Epic MegaGames published it in 1993. He went on to write the Build engine behind Duke Nukem 3D. In 1999 he let everyone copy the full game freely."
          )
        ],
        open: %{
          lines: ["KENLAB"],
          note: dgettext("dos", "Press Enter to skip the introduction and choose an episode.")
        },
        keys: [
          {"↑ / ↓", dgettext("dos", "Walk forward or back")},
          {"← / →", dgettext("dos", "Turn")},
          {"Left Ctrl", dgettext("dos", "Shoot")},
          {"Left Shift", dgettext("dos", "Run")},
          {dpgettext("dos", "key", "Space"),
           dgettext("dos", "Open, unlock or use what is in front of you")},
          {"F1-F3", dgettext("dos", "Choose a weapon")},
          {"Esc", dgettext("dos", "Open the menu")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Press Esc, choose Exit to DOS and confirm with Enter")
        },
        tips: [
          dgettext("dos", "Gold keys open gold doors and silver keys silver ones."),
          dgettext(
            "dos",
            "Save coins for the soda machines: they sell health and better weapons."
          ),
          dgettext("dos", "The easy level is called Don't touch me."),
          dgettext(
            "dos",
            "The menu still says not shareware, but the author freed the game in 1999."
          )
        ],
        license: "Freeware (Ken Silverman, 1999)"
      },
      %{
        id: "jumpbump",
        command: "JUMPBUMP",
        name: "Jump 'n Bump",
        tagline: dgettext("dos", "Bunnies jumping on each other's heads, for several players"),
        about: [
          dgettext(
            "dos",
            "Jump 'n Bump is a party game for up to four bunnies in one arena. The only rule is to land on top of the others: each bunny you squash scores a point, and the screen fills with fur. Two people can share the keyboard."
          ),
          dgettext(
            "dos",
            "Mattias and Andreas Brynervall and their friends at Brainchild Design made it in Sweden in 1998, and asked only for an e-mail in return. They encouraged everyone to share it."
          )
        ],
        open: %{
          lines: ["JUMPBUMP"],
          note: dgettext("dos", "Jump over the log and hop off to the right to start a round.")
        },
        keys: [
          {"← → ↑", dgettext("dos", "Dott: move and jump")},
          {"A D W", dgettext("dos", "Jiffy: move and jump")},
          {"Esc", dgettext("dos", "Leave the game")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Press Esc on the title screen")
        },
        tips: [
          dgettext("dos", "Bunnies that are not played stand still, so call a friend."),
          dgettext("dos", "Jump from higher up to land on someone's head."),
          dgettext(
            "dos",
            "The packed level file can be changed with the tools in its MODIFY folder."
          )
        ],
        license: "Freeware (Brainchild Design)"
      },
      %{
        id: "scorch",
        command: "SCORCH",
        name: "Scorched Earth",
        tagline: dgettext("dos", "\"The Mother of All Games\": tanks, angles and nukes"),
        about: [
          dgettext(
            "dos",
            "Scorched Earth is a turn-based artillery game: tanks sit on a hilly landscape, and on your turn you set the angle and power of your shot and fire. Wind, gravity and the terrain matter, and between rounds you spend your winnings on bigger weapons and shields."
          ),
          dgettext(
            "dos",
            "Wendell Hicken released it as shareware in 1991, and it inspired games like Worms. This is the shareware version 1.5, which he lets anyone share."
          )
        ],
        open: %{
          lines: ["SCORCH"],
          note: dgettext("dos", "Press S to start and set up the players.")
        },
        keys: [
          {"← / →", dgettext("dos", "Change the angle")},
          {"↑ / ↓", dgettext("dos", "Change the power")},
          {dpgettext("dos", "key", "Space"), dgettext("dos", "Fire")},
          {"Tab", dgettext("dos", "Choose a weapon")},
          {"F1", dgettext("dos", "Open the system menu")}
        ],
        quit: %{
          key: "F1",
          action: dgettext("dos", "Press F1, then Q for Quit Game, Y, and any key")
        },
        tips: [
          dgettext(
            "dos",
            "Press Tab before the computer joins: it lists the computer opponents."
          ),
          dgettext("dos", "Turn on Trace in the options to see where your shots go."),
          dgettext("dos", "Buy a Baby Nuke after your first win."),
          dgettext(
            "dos",
            "The mouse works too: click the power and angle, then both buttons to fire."
          )
        ],
        license: "Shareware (Wendell Hicken)"
      },
      %{
        id: "td2192",
        command: "TD1",
        name: "Traffic Department 2192",
        tagline: dgettext("dos", "Fly a police ship through a city at war, in three episodes"),
        about: [
          dgettext(
            "dos",
            "Traffic Department 2192 is a top-down shooter with a story: you are a pilot of the city's police, flying a hover ship against a gang that has taken over the streets. Between missions, comic-style scenes move the story on, and each episode ends in a big battle."
          ),
          dgettext(
            "dos",
            "John Pallett-Plowright made the trilogy, and Safari Software published it in 1994. In 2007 he released the full games under a Creative Commons license."
          )
        ],
        open: %{
          lines: ["TD1"],
          note:
            dgettext(
              "dos",
              "Press Esc to skip the opening, then 1 for the original script or 2 for the edited one."
            )
        },
        variants: [
          %{command: "TD2", name: "Traffic Department 2192: Episode 2"},
          %{command: "TD3", name: "Traffic Department 2192: Episode 3"}
        ],
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Fly")},
          {dpgettext("dos", "key", "Space"), dgettext("dos", "Shoot guns or missiles")},
          {"Tab", dgettext("dos", "Switch between guns and missiles")},
          {"0 / +", dgettext("dos", "Fire the afterburner")},
          {"F5", dgettext("dos", "Show the mission map")},
          {"Alt", dgettext("dos", "Infra-red view at night")},
          {"Esc", dgettext("dos", "Open the menu")}
        ],
        quit: %{
          key: "↑ ⏎",
          action: dgettext("dos", "In the menu, move up to QUIT TO DOS, press Enter, then Y")
        },
        tips: [
          dgettext(
            "dos",
            "The original script has coarse language; press 2 for the edited version."
          ),
          dgettext("dos", "Read each briefing: it says which targets matter."),
          dgettext("dos", "Save the afterburner for escaping crowded streets."),
          dgettext(
            "dos",
            "Sound effects play through the Sound Blaster; the music is AdLib, which this PC lacks."
          )
        ],
        license: "Creative Commons Attribution-NoDerivs 3.0"
      },
      %{
        id: "pinball",
        command: "PINBALL",
        name: "Epic Pinball",
        tagline: dgettext("dos", "The pinball table that showed what a PC could do"),
        about: [
          dgettext(
            "dos",
            "Epic Pinball puts a whole pinball machine on the screen, scrolling up and down as the ball flies, with ramps, bumpers, a dot-matrix display and music. This shareware edition plays the Android table."
          ),
          dgettext(
            "dos",
            "James Schmalz programmed it, and Epic MegaGames published it in 1993. It was one of the best-selling shareware games of its time, and Schmalz went on to co-found Digital Extremes, the studio behind Unreal."
          )
        ],
        open: %{
          lines: ["PINBALL"],
          note:
            dgettext(
              "dos",
              "The first time it asks for a sound card: choose Sound Blaster 16, accept the settings and a quality, then Exit and Save."
            )
        },
        keys: [
          {"Left Shift", dgettext("dos", "Left flipper")},
          {"Right Shift", dgettext("dos", "Right flipper")},
          {dpgettext("dos", "key", "Space"), dgettext("dos", "Pull and launch the ball")},
          {"Esc", dgettext("dos", "Leave the table, or the game from the table list")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "In the table list, press Esc, then Y")
        },
        tips: [
          dgettext("dos", "Hold Space longer for a stronger launch."),
          dgettext("dos", "Ramps and lit lanes score most: watch the display for the next goal."),
          dgettext("dos", "The other tables of the list belong to the paid editions.")
        ],
        license: "Shareware (Epic MegaGames)"
      },
      %{
        id: "catabyss",
        command: "CATABYSS",
        name: "The Catacomb Abyss",
        tagline: dgettext("dos", "A 1992 3D dungeon of magic missiles, from Gamer's Edge"),
        about: [
          dgettext(
            "dos",
            "In The Catacomb Abyss you walk through crypts, caves and a temple in first person, throwing magick missiles at zombies, demons and trolls. You find keys and scrolls, and gems open the way through the levels."
          ),
          dgettext(
            "dos",
            "Softdisk's Gamer's Edge line published it in 1992. It descends from the Catacomb games id Software wrote just before Wolfenstein 3D. This is the shareware episode, which Softdisk let anyone share."
          )
        ],
        open: %{
          lines: ["CATABYSS"],
          note: dgettext("dos", "A menu opens first: press 6 to play.")
        },
        keys: [
          {"↑ / ↓", dgettext("dos", "Walk forward or back")},
          {"← / →", dgettext("dos", "Turn")},
          {"Ctrl", dgettext("dos", "Throw a magick missile")},
          {"Z", dgettext("dos", "Fire a stream of missiles")},
          {"C / Space", dgettext("dos", "Cure yourself")},
          {"1-8", dgettext("dos", "Read a scroll you found")},
          {"Esc", dgettext("dos", "Leave the game")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Press Esc, then a key past each closing screen")
        },
        tips: [
          dgettext("dos", "Read every scroll: they hold the clues."),
          dgettext("dos", "Use the cure potions before your health runs out, not after."),
          dgettext("dos", "The menu's option 2 explains the whole game.")
        ],
        license: "Shareware (Softdisk, Gamer's Edge)"
      },
      %{
        id: "omf",
        command: "OMF",
        name: "One Must Fall 2097",
        tagline:
          dgettext("dos", "Giant robots fighting in an arena, two players on one keyboard"),
        about: [
          dgettext(
            "dos",
            "One Must Fall 2097 is a fighting game with giant robots. You choose a pilot and a robot, each with its own strengths and special moves, and fight across arenas with spikes, electric walls and fighter jets. Two people can share the keyboard, and there are tournaments to win."
          ),
          dgettext(
            "dos",
            "Diversions Entertainment made it, and Epic MegaGames published it in 1994. Diversions declared the full game freeware in 1999."
          )
        ],
        open: %{
          lines: ["OMF"],
          note:
            dgettext(
              "dos",
              "It asks for a sound card first: choose Sound Blaster 16 and accept the settings."
            )
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Move, jump and crouch")},
          {"Enter", dgettext("dos", "Punch")},
          {"Right Shift", dgettext("dos", "Kick")},
          {"P", dgettext("dos", "Pause the fight")},
          {"Esc", dgettext("dos", "Open the menu during a fight")}
        ],
        quit: %{
          key: "↓ ⏎",
          action: dgettext("dos", "In the main menu, move down to Exit and press Enter")
        },
        tips: [
          dgettext("dos", "Try Regular Game first, then the tournament."),
          dgettext(
            "dos",
            "Each robot has special moves: combinations of directions and punch or kick."
          ),
          dgettext("dos", "The second player's keys are set in Setup.")
        ],
        license: "Freeware (Diversions Entertainment, 1999)"
      },
      %{
        id: "keen1",
        command: "KEEN1",
        name: "Commander Keen: Marooned on Mars",
        tagline: dgettext("dos", "The boy genius in a football helmet, stranded on Mars"),
        about: [
          dgettext(
            "dos",
            "Billy Blaze, eight years old, builds a spaceship in his backyard and flies to Mars as Commander Keen. The Vorticons steal four parts of his ship, and he hops, pogo-jumps and zaps his way through the Martian cities to get them back."
          ),
          dgettext(
            "dos",
            "id Software made it in 1990, the year before Wolfenstein 3D, and Apogee sold it as shareware: the first episode free, the rest by mail. It was the first PC game to scroll smoothly like a console. This is that free first episode."
          )
        ],
        open: %{
          lines: ["KEEN1"],
          note: dgettext("dos", "Press a key at the title for the menu, and choose New Game.")
        },
        keys: [
          {"← / →", dgettext("dos", "Walk")},
          {"Ctrl", dgettext("dos", "Jump")},
          {"Alt", dgettext("dos", "Pogo stick, once you find it")},
          {"Ctrl+Alt", dgettext("dos", "Fire the raygun")},
          {"F1", dgettext("dos", "Help")},
          {"Esc", dgettext("dos", "The menu, and quit from there")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Press Esc, then Y")
        },
        tips: [
          dgettext("dos", "Find the pogo stick early: it reaches places a jump cannot."),
          dgettext("dos", "Raygun charges are few; jump over the slow creatures instead."),
          dgettext("dos", "Each city on the map is a level; the ship parts hide in four of them.")
        ],
        license: "Shareware (id Software, distributed by Apogee)"
      },
      %{
        id: "keen4",
        command: "KEEN4",
        name: "Commander Keen: Secret of the Oracle",
        tagline: dgettext("dos", "Keen's bigger adventure: rescue the Council of the Oracle"),
        about: [
          dgettext(
            "dos",
            "In Goodbye, Galaxy! Keen learns the Shikadi plan to blow up the galaxy, and goes to the planet Gnosticus IV to rescue the eight members of the Oracle's council who could warn him how. The worlds are bigger, the graphics richer, and you walk a map between levels."
          ),
          dgettext(
            "dos",
            "id Software made it in 1991, and Apogee distributed this fourth episode as shareware. Its music is for the AdLib card, which this PC lacks, so it plays with PC speaker effects."
          )
        ],
        open: %{
          lines: ["KEEN4"],
          note: dgettext("dos", "Press a key at the first screen, then Esc for the main menu.")
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Walk, look and enter doors")},
          {"Ctrl", dgettext("dos", "Jump")},
          {"Alt", dgettext("dos", "Pogo stick")},
          {dpgettext("dos", "key", "Space"), dgettext("dos", "Fire the neural stunner")},
          {"Enter", dgettext("dos", "Show your status")},
          {"Esc", dgettext("dos", "The main menu")}
        ],
        quit: %{
          key: "Esc",
          action:
            dgettext(
              "dos",
              "Press Esc for the main menu, then Esc again (or choose Quit) and answer Y"
            )
        },
        tips: [
          dgettext("dos", "Lifewater drops give extra lives: collect a hundred."),
          dgettext("dos", "The menu has Paddle War, a little Pong game of its own."),
          dgettext(
            "dos",
            "Save in the menu before a hard level; the save lasts until you close the tab."
          )
        ],
        license: "Shareware (id Software, distributed by Apogee)"
      },
      %{
        id: "cosmo",
        command: "COSMO",
        name: "Cosmo's Cosmic Adventure",
        tagline:
          dgettext("dos", "A little green alien with suction-cup hands, lost on a strange planet"),
        about: [
          dgettext(
            "dos",
            "Cosmo crash-lands with his parents on an unknown planet on the way to Disneyworld, and they vanish. He climbs walls with his suction-cup hands, bounces on enemies and throws bombs through colorful levels to find them."
          ),
          dgettext(
            "dos",
            "Todd Replogle made it at Apogee in 1992. This is the first of its three episodes, which Apogee let anyone share."
          )
        ],
        open: %{
          lines: ["COSMO"],
          note: dgettext("dos", "Press a key past the title for the main menu, then B to begin.")
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Walk, climb and look")},
          {"F1", dgettext("dos", "Help, with the other keys")},
          {"Esc", dgettext("dos", "Back to the main menu, and quit from there")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "In the main menu, press Esc (or Q), then Y")
        },
        tips: [
          dgettext("dos", "Jump on enemies' heads to defeat them, like in the console games."),
          dgettext("dos", "Hold toward a wall in the air to cling to it."),
          dgettext("dos", "Stars give points; hearts give back health.")
        ],
        license: "Shareware (Apogee)"
      },
      %{
        id: "crystal",
        command: "CRYSTAL",
        name: "Crystal Caves",
        tagline:
          dgettext("dos", "Mylo Steamwitz mines crystals to get rich, with traps everywhere"),
        about: [
          dgettext(
            "dos",
            "Mylo Steamwitz, a space trader in debt, sets out to mine crystals in the caves of a distant planet to buy a twibble farm. Each cave is one screen full of crystals, switches, traps and creatures, and you leave only when every crystal is yours."
          ),
          dgettext(
            "dos",
            "Apogee made it in 1991, with Scott Miller's design and Jim Norwood's art. This is its first volume, Troubles with Twibbles, which Apogee let anyone share."
          )
        ],
        open: %{
          lines: ["CRYSTAL"],
          note: dgettext("dos", "Press a key at the title for the menu, then N for a new game.")
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Walk, jump and climb")},
          {"F1", dgettext("dos", "The help menu, with the other keys")},
          {"Q", dgettext("dos", "End the game, then leave from the menu")}
        ],
        quit: %{
          key: "Q",
          action: dgettext("dos", "In the main menu, press Q, then Y")
        },
        tips: [
          dgettext("dos", "Pick up every crystal: the exit opens only then."),
          dgettext("dos", "Switches turn the lights and machines on and off."),
          dgettext("dos", "Shoot from a distance: most creatures hurt on touch.")
        ],
        license: "Shareware (Apogee)"
      },
      %{
        id: "secretag",
        command: "SECRETAG",
        name: "Secret Agent",
        tagline: dgettext("dos", "Agent 006 blows up a villain's island bases"),
        about: [
          dgettext(
            "dos",
            "As Agent 006 you parachute onto an island fortress, collect the codes and dynamite you need, and blow up the radar dish of each base before you move on. Guards, robots and spies patrol every level."
          ),
          dgettext(
            "dos",
            "Peder Jungck programmed it, with George Broussard's art, and Apogee published it in 1992. This is its first episode, which Apogee let anyone share."
          )
        ],
        open: %{
          lines: ["SECRETAG"],
          note:
            dgettext(
              "dos",
              "Press a key past the title for the main menu, then N for a new game."
            )
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Walk, jump and enter doors")},
          {"F1", dgettext("dos", "Help, with the other keys")},
          {"Q", dgettext("dos", "End the game, then leave from the menu")}
        ],
        quit: %{
          key: "Q",
          action: dgettext("dos", "In the main menu, press Q, then Y")
        },
        tips: [
          dgettext(
            "dos",
            "Find the dynamite before the radar dish: you need it to blow the dish up."
          ),
          dgettext("dos", "Doors need the right colored key.")
        ],
        license: "Shareware (Apogee)"
      },
      %{
        id: "mbash",
        command: "MBASH",
        name: "Monster Bash",
        tagline: dgettext("dos", "A boy with a slingshot against a house full of monsters"),
        about: [
          dgettext(
            "dos",
            "Johnny Dash sneaks out in his pajamas to free the neighborhood's pets from Count Chuckula's monsters. Armed with a slingshot, he runs and jumps through graveyards and haunted halls, opening cages as he goes."
          ),
          dgettext(
            "dos",
            "Frank Maddin programmed it, and Apogee published it in 1993. This is the first of its three episodes, which Apogee let anyone share."
          )
        ],
        open: %{
          lines: ["MBASH"],
          note: dgettext("dos", "Press a key past the titles for the menu.")
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Run, jump and duck")},
          {"Esc", dgettext("dos", "The menu, and quit from there")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Press Esc, then Y; Esc closes each ordering screen after it")
        },
        tips: [
          dgettext("dos", "The menu's instructions list every key."),
          dgettext("dos", "Free every pet in a level before the exit counts."),
          dgettext("dos", "Its music is AdLib, which this PC lacks; the effects play.")
        ],
        license: "Shareware (Apogee)"
      },
      %{
        id: "duke2",
        command: "DUKE2",
        name: "Duke Nukem II",
        tagline: dgettext("dos", "Duke, kidnapped by aliens, shoots his way back to Earth"),
        about: [
          dgettext(
            "dos",
            "Aliens kidnap Duke in the middle of a TV interview to use his brain in their plan to invade Earth. He breaks out and shoots, jumps and climbs through their bases, collecting weapons and items on the way."
          ),
          dgettext(
            "dos",
            "Apogee made it in 1993, between the first Duke Nukem and Duke Nukem 3D. This is the shareware episode, which Apogee let anyone share."
          )
        ],
        open: %{
          lines: ["DUKE2"],
          note: dgettext("dos", "Press a key past the titles for the main menu.")
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Walk, look and climb")},
          {"H", dgettext("dos", "Help, with every key")},
          {"F1", dgettext("dos", "Options")},
          {"Esc", dgettext("dos", "Back to the menu")}
        ],
        quit: %{
          key: nil,
          action:
            dgettext(
              "dos",
              "In the main menu press Q for Quit Game, Enter, then Y; Esc closes the ordering screens"
            )
        },
        tips: [
          dgettext("dos", "Shoot the boxes: they hide weapons and items."),
          dgettext("dos", "Press H during play for the controls."),
          dgettext("dos", "Its music is AdLib, which this PC lacks; the sound effects play.")
        ],
        license: "Shareware (Apogee)"
      },
      %{
        id: "hocus",
        command: "HOCUS",
        name: "Hocus Pocus",
        tagline: dgettext("dos", "An apprentice wizard collects crystals to join the Council"),
        about: [
          dgettext(
            "dos",
            "Hocus, a young wizard, must prove himself to the Council of Wizards by collecting every crystal in each level, with lightning bolts as his weapon and potions to grow stronger. The game is colorful, fast and full of secret passages."
          ),
          dgettext(
            "dos",
            "Moonlite Software made it, and Apogee published it in 1994. This is the first of its four episodes, which Apogee let anyone share."
          )
        ],
        open: %{
          lines: ["HOCUS"],
          note:
            dgettext(
              "dos",
              "The first time, its setup opens: choose Save Settings, and the game starts after it."
            )
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Walk, jump and enter doors")},
          {"Esc", dgettext("dos", "Back to the menu")}
        ],
        quit: %{
          key: nil,
          action:
            dgettext(
              "dos",
              "In the menu press Q for Quit, then Enter; Esc closes the ordering pages after it"
            )
        },
        tips: [
          dgettext("dos", "The menu's Instructions list every key."),
          dgettext("dos", "Collect all the crystals: the exit opens only then."),
          dgettext("dos", "Hidden walls hide secrets; shoot or walk into suspicious spots.")
        ],
        license: "Shareware (Moonlite Software, distributed by Apogee)"
      },
      %{
        id: "raptor",
        command: "RAPTOR",
        name: "Raptor: Call of the Shadows",
        tagline: dgettext("dos", "A mercenary fighter pilot in a vertical shooter"),
        about: [
          dgettext(
            "dos",
            "In Raptor you fly a fighter jet for hire, shooting down waves of enemy planes and ground targets as the landscape scrolls under you. Between missions you spend your earnings on better weapons and shields."
          ),
          dgettext(
            "dos",
            "Cygnus Studios made it, and Apogee published it in 1994. This is its shareware edition, which Apogee let anyone share."
          )
        ],
        open: %{
          lines: ["RAPTOR"],
          note:
            dgettext(
              "dos",
              "The first time, its setup opens: press Enter at every question to keep the keyboard and the Sound Blaster, then Save Settings."
            )
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Fly")},
          {"F1", dgettext("dos", "Help, with every key")},
          {"Esc", dgettext("dos", "Back to the menu")}
        ],
        quit: %{
          key: "↑ ⏎",
          action:
            dgettext("dos", "In the main menu, move up to Quit, press Enter, then Enter on Yes")
        },
        tips: [
          dgettext("dos", "Buy shields early: they let you survive the later waves."),
          dgettext("dos", "Ground targets pay too, not only planes."),
          dgettext("dos", "Its music needs a MIDI or AdLib card this PC lacks; the effects play.")
        ],
        license: "Shareware (Cygnus Studios, distributed by Apogee)"
      },
      %{
        id: "stryker",
        command: "STRYKER",
        name: "Major Stryker",
        tagline: dgettext("dos", "A vertical shooter over fire, ice and alien worlds"),
        about: [
          dgettext(
            "dos",
            "Major Stryker flies his fighter over a scrolling alien world against waves of enemy ships. Power-ups add guns and shields, and the stages end with big guardians."
          ),
          dgettext(
            "dos",
            "Allen H. Blum III made it, and Apogee published it in 1993. This is its first episode, which Apogee's license lets anyone share at no charge."
          )
        ],
        open: %{
          lines: ["STRYKER"],
          note: dgettext("dos", "Press a key past the titles for the menu.")
        },
        keys: [
          {"← → ↑ ↓", dgettext("dos", "Fly")},
          {"Esc", dgettext("dos", "Quit, after a Y")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Press Esc, then Y")
        },
        tips: [
          dgettext("dos", "Collect the power-ups that drift down: they add guns."),
          dgettext("dos", "The menu explains the other keys."),
          dgettext("dos", "Its music is AdLib, which this PC lacks.")
        ],
        license: "Shareware (Apogee)"
      }
    ]
  end
end
