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
      }
    ]
  end
end
