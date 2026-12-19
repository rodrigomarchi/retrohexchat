# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Pdp11.Content.Games do
  @moduledoc "The PDP-11's games, as the catalogue (`RetroHexChat.Pdp11.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Pdp11.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "adventure",
        command: "/usr/games/adventure",
        system: "bsd211",
        name: "Adventure",
        tagline: dgettext("pdp11", "The first text adventure: a cave full of treasure"),
        about: [
          dgettext(
            "pdp11",
            "You stand at the end of a road before a small brick building; below lies Colossal Cave, its treasures and its dangers. Type two-word commands such as GO NORTH or TAKE LAMP."
          ),
          dgettext(
            "pdp11",
            "Will Crowther and Don Woods's game of 1976-77, the ancestor of every adventure game since."
          )
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/adventure"], note: Shared.typed_note()},
        keys: [
          {"N S E W", dgettext("pdp11", "Walk north, south, east or west")},
          {"take lamp", dgettext("pdp11", "Pick up the lamp")},
          {"inventory", dgettext("pdp11", "What you carry")}
        ],
        quit: Shared.quit_then_yes(),
        tips: [dgettext("pdp11", "Answer no when it offers instructions, or yes to read them.")],
        license: Shared.bsd()
      },
      %{
        id: "zork",
        command: "/usr/games/zork",
        system: "bsd211",
        name: "Zork (Dungeon)",
        tagline: dgettext("pdp11", "The great underground empire, in its first version"),
        about: [
          dgettext(
            "pdp11",
            "You are in an open field west of a big white house, with a boarded front door and a small mailbox. The mainframe Dungeon, written at MIT in 1977-78, which became Zork."
          ),
          dgettext("pdp11", "It understands whole sentences: OPEN THE MAILBOX, READ LEAFLET.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/zork"], note: Shared.typed_note()},
        keys: [
          {"open mailbox", dgettext("pdp11", "The first thing to try")},
          {"look", dgettext("pdp11", "Describe where you are")},
          {"score", dgettext("pdp11", "Your score so far")}
        ],
        quit: Shared.quit_then_y(),
        tips: [dgettext("pdp11", "The best score is 560 points.")],
        license: Shared.bsd()
      },
      %{
        id: "trek",
        command: "/usr/games/trek",
        system: "bsd211",
        name: "Star Trek",
        tagline: dgettext("pdp11", "Command the Enterprise against the Klingons"),
        about: [
          dgettext(
            "pdp11",
            "Hunt Klingon ships across the galaxy's quadrants with phasers and torpedoes before the stardates run out."
          ),
          dgettext(
            "pdp11",
            "Press Enter at its title, then answer s for a short game, n for a novice and any word as the password."
          )
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/trek"], note: Shared.typed_note()},
        keys: [
          {"Enter, s, n", dgettext("pdp11", "A short game for a novice")},
          {"?", dgettext("pdp11", "List the commands")},
          {"srscan", dgettext("pdp11", "Scan the sector around the Enterprise")}
        ],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "Its commands are typed in words, then Enter.")],
        license: Shared.bsd()
      },
      %{
        id: "robots",
        command: "/usr/games/robots",
        system: "bsd211",
        name: "Robots",
        tagline: dgettext("pdp11", "Lure the robots into crashing into each other"),
        about: [
          dgettext(
            "pdp11",
            "Every step you take, each robot steps towards you; two robots that collide leave a heap of junk the others crash into."
          ),
          dgettext(
            "pdp11",
            "Teleport when you are cornered, and wait for the end when you are safe."
          )
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/robots"], note: Shared.typed_note()},
        keys: [
          {"y k u h l b j n", dgettext("pdp11", "Step in eight directions")},
          {"t", dgettext("pdp11", "Teleport")},
          {"w", dgettext("pdp11", "Wait for the end")}
        ],
        quit: Shared.q_then_y(),
        tips: [dgettext("pdp11", "The keys are drawn beside the board.")],
        license: Shared.bsd()
      },
      %{
        id: "worm",
        command: "/usr/games/worm",
        system: "bsd211",
        name: "Worm",
        tagline: dgettext("pdp11", "Grow a worm by eating the numbers"),
        about: [
          dgettext(
            "pdp11",
            "Steer a worm around the screen; each number it eats makes it that much longer."
          ),
          dgettext("pdp11", "Crash into the wall or into yourself and the game ends.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/worm"], note: Shared.typed_note()},
        keys: [{"h j k l", dgettext("pdp11", "Turn left, down, up or right")}],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "The longer the worm, the harder the turns.")],
        license: Shared.bsd()
      },
      %{
        id: "worms",
        command: "/usr/games/worms",
        system: "bsd211",
        name: "Worms",
        tagline: dgettext("pdp11", "Worms that crawl across the screen, to watch"),
        about: [
          dgettext("pdp11", "Little worms wander the screen."),
          dgettext("pdp11", "A screen saver of the terminal days.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/worms"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ctrl_c(),
        tips: [
          dgettext("pdp11", "%{command} makes each leave a trail behind it.",
            command: "/usr/games/worms -trail"
          )
        ],
        license: Shared.bsd()
      },
      %{
        id: "rain",
        command: "/usr/games/rain",
        system: "bsd211",
        name: "Rain",
        tagline: dgettext("pdp11", "Raindrops falling on a pond, to watch"),
        about: [
          dgettext("pdp11", "Drops of rain land on the screen and spread out in rings."),
          dgettext("pdp11", "An animation drawn with nothing but letters.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/rain"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "It runs until you stop it.")],
        license: Shared.bsd()
      },
      %{
        id: "sail",
        command: "/usr/games/sail",
        system: "bsd211",
        name: "Sail",
        tagline: dgettext("pdp11", "Battles of the age of sail"),
        about: [
          dgettext(
            "pdp11",
            "Pick one of thirty-two scenarios, from Constitution against Guerriere to the Battle of Midway, and command a sailing warship."
          ),
          dgettext("pdp11", "Its first screen lists the battles: type a scenario's number.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/sail"], note: Shared.typed_note()},
        keys: [{"0 – 31", dgettext("pdp11", "Pick a scenario")}],
        quit: Shared.ctrl_c(),
        tips: [
          dgettext(
            "pdp11",
            "Then pick your ship, give your name and load the first broadsides: r for round shot."
          )
        ],
        license: Shared.bsd()
      },
      %{
        id: "hangman",
        command: "/usr/games/hangman",
        system: "bsd211",
        name: "Hangman",
        tagline: dgettext("pdp11", "Guess the word before the gallows are built"),
        about: [
          dgettext(
            "pdp11",
            "Guess the hidden word one letter at a time; each wrong letter adds a piece to the gallows."
          ),
          dgettext("pdp11", "It keeps your average across words.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/hangman"], note: Shared.typed_note()},
        keys: [{"a – z", dgettext("pdp11", "Guess a letter")}],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "Start with the vowels.")],
        license: Shared.bsd()
      },
      %{
        id: "mille",
        command: "/usr/games/mille",
        system: "bsd211",
        name: "Mille Bornes",
        tagline: dgettext("pdp11", "Race a car a thousand miles, playing cards"),
        about: [
          dgettext(
            "pdp11",
            "Play distance cards to drive a thousand miles, while your opponent plays flat tyres, empty tanks and speed limits on you."
          ),
          dgettext("pdp11", "Hazards, remedies and safeties, against the computer.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/mille"], note: Shared.typed_note()},
        keys: [
          {"p", dgettext("pdp11", "Pick a card")},
          {"u", dgettext("pdp11", "Use a card: its number, then Enter")},
          {"d", dgettext("pdp11", "Discard a card: its number, then Enter")}
        ],
        quit: Shared.q_then_y(),
        tips: [dgettext("pdp11", "Every turn starts with p, to pick a card.")],
        license: Shared.bsd()
      },
      %{
        id: "cribbage",
        command: "/usr/games/cribbage",
        system: "bsd211",
        name: "Cribbage",
        tagline: dgettext("pdp11", "Play cribbage and move your pegs along the board"),
        about: [
          dgettext(
            "pdp11",
            "Play cribbage against the computer: cut for crib, play to thirty-one, count your hand."
          ),
          dgettext("pdp11", "The board is drawn in letters at the top of the screen.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/cribbage"], note: Shared.typed_note()},
        keys: [{"n", dgettext("pdp11", "No instructions")}],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "A long game goes to 121 points, a short one to 61.")],
        license: Shared.bsd()
      },
      %{
        id: "backgammon",
        command: "/usr/games/backgammon",
        system: "bsd211",
        name: "Backgammon",
        tagline: dgettext("pdp11", "The board game of dice and checkers"),
        about: [
          dgettext(
            "pdp11",
            "Race your fifteen checkers around the board and off it before the computer does."
          ),
          dgettext("pdp11", "Moves are typed as the point you move from and the dice.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/backgammon"], note: Shared.typed_note()},
        keys: [
          {"n, n", dgettext("pdp11", "No rules and no instructions")},
          {"r", dgettext("pdp11", "Play red")},
          {"Space", dgettext("pdp11", "Roll the dice")},
          {"13-8", dgettext("pdp11", "Move a man from point 13 to point 8, then Enter")}
        ],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "Answer y to read the rules first.")],
        license: Shared.bsd()
      },
      %{
        id: "fish",
        command: "/usr/games/fish",
        system: "bsd211",
        name: "Go Fish",
        tagline: dgettext("pdp11", "The children's card game"),
        about: [
          dgettext(
            "pdp11",
            "Ask the computer for cards of a rank; when it has none, go fish from the deck."
          ),
          dgettext("pdp11", "Make books of four to win.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/fish"], note: Shared.typed_note()},
        keys: [
          {"n", dgettext("pdp11", "No instructions")},
          {"A 2–10 J Q K", dgettext("pdp11", "Ask for a rank, then Enter")}
        ],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "Answer y at the start to read the rules.")],
        license: Shared.bsd()
      },
      %{
        id: "bj",
        command: "/usr/games/bj",
        system: "bsd211",
        name: "Blackjack",
        tagline: dgettext("pdp11", "Twenty-one against the dealer"),
        about: [
          dgettext("pdp11", "Get closer to twenty-one than the dealer without going over."),
          dgettext("pdp11", "Hit for another card or stand.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/bj"], note: Shared.typed_note()},
        keys: [{"y n", dgettext("pdp11", "Hit or stand")}],
        quit: Shared.ctrl_c(),
        tips: [
          dgettext("pdp11", "The dealer stands on seventeen."),
          dgettext("pdp11", "It also asks Insurance? and Split pair? when they apply: y or n.")
        ],
        license: Shared.bsd()
      },
      %{
        id: "ttt",
        command: "/usr/games/ttt",
        system: "bsd211",
        name: "Tic-Tac-Toe",
        tagline: dgettext("pdp11", "Noughts and crosses against a computer that learns"),
        about: [
          dgettext(
            "pdp11",
            "Play noughts and crosses; the program remembers the games it loses and plays better."
          ),
          dgettext("pdp11", "It asks first whether to use its accumulated knowledge.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/ttt"], note: Shared.typed_note()},
        keys: [{"1 – 9", dgettext("pdp11", "Pick a square, then Enter")}],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "Answer y to let it use what it has learnt.")],
        license: Shared.bsd()
      },
      %{
        id: "wump",
        command: "/usr/games/wump",
        system: "bsd211",
        name: "Hunt the Wumpus",
        tagline: dgettext("pdp11", "Hunt the wumpus through a cave of tunnels"),
        about: [
          dgettext(
            "pdp11",
            "Move from room to room in a cave of twenty rooms, smelling the wumpus and feeling for pits and bats, then shoot it with a crooked arrow."
          ),
          dgettext("pdp11", "One of the oldest computer games, from 1973.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/wump"], note: Shared.typed_note()},
        keys: [
          {"n", dgettext("pdp11", "No instructions")},
          {"m", dgettext("pdp11", "Move")},
          {"s", dgettext("pdp11", "Shoot")}
        ],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "A draft means a pit nearby; bats carry you away.")],
        license: Shared.bsd()
      },
      %{
        id: "arithmetic",
        command: "/usr/games/arithmetic",
        system: "bsd211",
        name: "Arithmetic",
        tagline: dgettext("pdp11", "Quick sums to practise your arithmetic"),
        about: [
          dgettext("pdp11", "It asks sums and keeps asking until you get them right."),
          dgettext("pdp11", "Made for schoolchildren on Unix.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/arithmetic"], note: Shared.typed_note()},
        keys: [{"0 – 9, Enter", dgettext("pdp11", "Answer")}],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "Each sum waits for your answer and Enter.")],
        license: Shared.bsd()
      },
      %{
        id: "quiz",
        command: "/usr/games/quiz",
        system: "bsd211",
        name: "Quiz",
        tagline: dgettext("pdp11", "Questions on capitals, elements and more"),
        about: [
          dgettext(
            "pdp11",
            "Pick a subject and it asks the questions: state capitals, chemical elements, Latin, Greek and more."
          ),
          dgettext("pdp11", "Run alone, it lists its subjects.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/quiz"], note: Shared.typed_note()},
        keys: [
          {"/usr/games/quiz state capital", dgettext("pdp11", "States, answer with the capital")}
        ],
        quit: Shared.ctrl_c(),
        tips: [dgettext("pdp11", "An empty line shows the right answer.")],
        license: Shared.bsd()
      },
      %{
        id: "fortune",
        command: "/usr/games/fortune",
        system: "bsd211",
        name: "Fortune",
        tagline: dgettext("pdp11", "A saying, a joke or a quotation"),
        about: [
          dgettext("pdp11", "Prints a short saying, joke or quotation, different each time."),
          dgettext("pdp11", "Unix systems once showed one at every login.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "/usr/games/fortune"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [dgettext("pdp11", "Type it again for another.")],
        license: Shared.bsd()
      },
      %{
        id: "banner",
        command: "/usr/games/banner -w RETRO",
        system: "bsd211",
        name: "Banner",
        tagline: dgettext("pdp11", "Big letters made of letters"),
        about: [
          dgettext(
            "pdp11",
            "Prints a word in huge letters built from hash signs, sideways down the screen, as for a strip of printer paper."
          ),
          dgettext("pdp11", "%{flag} fits its letters to the screen's 80 columns.", flag: "-w")
        ],
        open: %{
          lines: ["System ▸ 2.11BSD", "/usr/games/banner -w RETRO"],
          note: Shared.typed_note()
        },
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [dgettext("pdp11", "Try your own name after %{flag}.", flag: "-w")],
        license: Shared.bsd()
      },
      %{
        id: "v5_bj",
        command: "/usr/games/bj",
        system: "v5",
        name: "Blackjack (V5)",
        tagline: dgettext("pdp11", "Twenty-one, as Bell Labs played it in 1974"),
        about: [
          dgettext("pdp11", "The Fifth Edition's blackjack: hit or stand against the dealer."),
          dgettext("pdp11", "Unix's earliest games were written by its own makers.")
        ],
        open: %{lines: ["System ▸ Unix V5", "/usr/games/bj"], note: Shared.typed_note()},
        keys: [{"y n", dgettext("pdp11", "Hit or stand")}],
        quit: Shared.delete_key(),
        tips: [
          dgettext("pdp11", "Answer at the Hit? prompt."),
          dgettext("pdp11", "It also asks Insurance? and Split pair? when they apply: y or n.")
        ],
        license: Shared.caldera()
      },
      %{
        id: "v5_wump",
        command: "/usr/games/wump",
        system: "v5",
        name: "Hunt the Wumpus (V5)",
        tagline: dgettext("pdp11", "The wumpus, in 1974's Unix"),
        about: [
          dgettext(
            "pdp11",
            "Hunt the wumpus through its cave, as the Fifth Edition of Unix shipped it in 1974."
          ),
          dgettext("pdp11", "Smell, drafts and bats warn you of what is near.")
        ],
        open: %{lines: ["System ▸ Unix V5", "/usr/games/wump"], note: Shared.typed_note()},
        keys: [
          {"n", dgettext("pdp11", "No instructions")},
          {"m", dgettext("pdp11", "Move")},
          {"s", dgettext("pdp11", "Shoot")}
        ],
        quit: Shared.delete_key(),
        tips: [dgettext("pdp11", "The tunnels from each room are listed.")],
        license: Shared.caldera()
      },
      %{
        id: "v5_ttt",
        command: "/usr/games/ttt",
        system: "v5",
        name: "Tic-Tac-Toe (V5)",
        tagline: dgettext("pdp11", "Noughts and crosses that learns, from 1974"),
        about: [
          dgettext(
            "pdp11",
            "Play noughts and crosses against a program that learns from its losses."
          ),
          dgettext("pdp11", "It asks whether to use its accumulated knowledge.")
        ],
        open: %{lines: ["System ▸ Unix V5", "/usr/games/ttt"], note: Shared.typed_note()},
        keys: [{"1 – 9", dgettext("pdp11", "Pick a square, then Enter")}],
        quit: Shared.delete_key(),
        tips: [dgettext("pdp11", "Answer y to let it play its best.")],
        license: Shared.caldera()
      },
      %{
        id: "v5_moo",
        command: "/usr/games/moo",
        system: "v5",
        name: "Moo",
        tagline: dgettext("pdp11", "Bulls and cows: guess the four digits"),
        about: [
          dgettext(
            "pdp11",
            "Guess a four-digit number: a bull is a right digit in the right place, a cow a right digit in the wrong place."
          ),
          dgettext("pdp11", "The pencil-and-paper game Mastermind resembles.")
        ],
        open: %{lines: ["System ▸ Unix V5", "/usr/games/moo"], note: Shared.typed_note()},
        keys: [{"0 – 9", dgettext("pdp11", "Type four digits")}],
        quit: Shared.delete_key(),
        tips: [dgettext("pdp11", "Each guess tells you bulls and cows.")],
        license: Shared.caldera()
      },
      %{
        id: "v5_cubic",
        command: "/usr/games/cubic",
        system: "v5",
        name: "Cubic",
        tagline: dgettext("pdp11", "Three-dimensional tic-tac-toe, four by four by four"),
        about: [
          dgettext(
            "pdp11",
            "Four in a row in a four-by-four-by-four cube, against the computer."
          ),
          dgettext("pdp11", "Type y to move first.")
        ],
        open: %{lines: ["System ▸ Unix V5", "/usr/games/cubic"], note: Shared.typed_note()},
        keys: [
          {"y", dgettext("pdp11", "Move first")},
          {"111 – 444", dgettext("pdp11", "A square: three digits, each from 1 to 4")}
        ],
        quit: Shared.delete_key(),
        tips: [dgettext("pdp11", "The computer answers each move with its own.")],
        license: Shared.caldera()
      }
    ]
  end
end
