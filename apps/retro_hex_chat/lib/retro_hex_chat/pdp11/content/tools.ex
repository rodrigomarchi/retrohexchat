# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Pdp11.Content.Tools do
  @moduledoc "The PDP-11's Unix tools, as the catalogue (`RetroHexChat.Pdp11.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Pdp11.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "cc",
        command: "cc /hello.c && ./a.out",
        system: "bsd211",
        name: "The C compiler",
        tagline: dgettext("pdp11", "Compile and run Hello world in C"),
        about: [
          dgettext(
            "pdp11",
            "C was born on Unix and the PDP-11: the command compiles the classic first program and runs it."
          ),
          dgettext("pdp11", "Write your own with vi, then compile it the same way.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "cc /hello.c && ./a.out"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [dgettext("pdp11", "%{command} shows the program's text.", command: "cat /hello.c")],
        license: Shared.bsd()
      },
      %{
        id: "vi",
        command: "vi /etc/motd",
        system: "bsd211",
        name: "vi",
        tagline: dgettext("pdp11", "Bill Joy's screen editor, born at Berkeley"),
        about: [
          dgettext("pdp11", "The editor that came with BSD: you move and edit with keys alone."),
          dgettext("pdp11", "It starts in command mode: i to type, Esc to go back.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "vi /etc/motd"], note: Shared.typed_note()},
        keys: [
          {"i", dgettext("pdp11", "Start typing")},
          {"Esc", dgettext("pdp11", "Back to commands")},
          {":wq", dgettext("pdp11", "Save and quit")}
        ],
        quit: Shared.quit_vi(),
        tips: [dgettext("pdp11", "Files are lost when its tab is closed.")],
        license: Shared.bsd()
      },
      %{
        id: "bc",
        command: "bc",
        system: "bsd211",
        name: "bc",
        tagline: dgettext("pdp11", "A calculator with no limit to its digits"),
        about: [
          dgettext(
            "pdp11",
            "Type sums and it answers, with as many digits as needed: 2^64 is 18446744073709551616."
          ),
          dgettext("pdp11", "It can also run small programs.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "bc"], note: Shared.typed_note()},
        keys: [
          {"2^64", dgettext("pdp11", "A power")},
          {"scale=20", dgettext("pdp11", "Twenty decimal places")}
        ],
        quit: Shared.type_quit(),
        tips: [dgettext("pdp11", "Type quit to leave.")],
        license: Shared.bsd()
      },
      %{
        id: "cal",
        command: "cal 1975",
        system: "bsd211",
        name: "cal",
        tagline: dgettext("pdp11", "A calendar for any year"),
        about: [
          dgettext(
            "pdp11",
            "Prints a month or a whole year: cal 1975 shows the year the PDP-11/70 came out."
          ),
          dgettext("pdp11", "cal 3 1975 shows a single month.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "cal 1975"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [dgettext("pdp11", "Any year from 1 to 9999 works.")],
        license: Shared.bsd()
      },
      %{
        id: "man",
        command: "man ls",
        system: "bsd211",
        name: "man",
        tagline: dgettext("pdp11", "The manual, page by page"),
        about: [
          dgettext("pdp11", "Every command has its page in the manual: man ls explains ls."),
          dgettext("pdp11", "The manual is how Unix explained itself.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "man ls"], note: Shared.typed_note()},
        keys: [
          {"Space", dgettext("pdp11", "The next page")},
          {"q", dgettext("pdp11", "Back to the shell")}
        ],
        quit: Shared.key_q(),
        tips: [dgettext("pdp11", "The manual has a page about itself, too.")],
        license: Shared.bsd()
      },
      %{
        id: "ps",
        command: "ps aux",
        system: "bsd211",
        name: "ps",
        tagline: dgettext("pdp11", "What the machine is running"),
        about: [
          dgettext(
            "pdp11",
            "Lists the processes running on the PDP-11: the shell, the daemons and ps itself."
          ),
          dgettext("pdp11", "2.11BSD is a multi-user system, running services in the background.")
        ],
        open: %{lines: ["System ▸ 2.11BSD", "ps aux"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [dgettext("pdp11", "Its columns show each process's owner, memory and time.")],
        license: Shared.bsd()
      },
      %{
        id: "uname",
        command: "uname -a",
        system: "bsd211",
        name: "uname",
        tagline: dgettext("pdp11", "Which system this is"),
        about: [
          dgettext(
            "pdp11",
            "Prints the system's name, version and the machine it runs on: 2.11 BSD UNIX on a pdp11."
          ),
          dgettext(
            "pdp11",
            "Its machine name, vixen, came with the disk from the emulator's own site."
          )
        ],
        open: %{lines: ["System ▸ 2.11BSD", "uname -a"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [dgettext("pdp11", "who shows who is logged in.")],
        license: Shared.bsd()
      },
      %{
        id: "v5_who",
        command: "who; date",
        system: "v5",
        name: "who and date",
        tagline: dgettext("pdp11", "Who is logged in, and the date: 1975"),
        about: [
          dgettext(
            "pdp11",
            "who lists who is logged in; date prints the date the system believes, in March 1975."
          ),
          dgettext("pdp11", "The Fifth Edition knows nothing of the years since.")
        ],
        open: %{lines: ["System ▸ Unix V5", "who; date"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [dgettext("pdp11", "Unix V5 has no idea of time zones beyond its own.")],
        license: Shared.caldera()
      },
      %{
        id: "v5_ls",
        command: "ls -l /bin",
        system: "v5",
        name: "ls",
        tagline: dgettext("pdp11", "The programs of Unix in 1974"),
        about: [
          dgettext(
            "pdp11",
            "ls -l /bin lists the commands at the heart of Unix in 1974: a few dozen, each a small program."
          ),
          dgettext(
            "pdp11",
            "Many of them are still there, with the same names, in every Unix and Linux today."
          )
        ],
        open: %{lines: ["System ▸ Unix V5", "ls -l /bin"], note: Shared.typed_note()},
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [
          dgettext("pdp11", "%{command} lists the others, such as grep and diff.",
            command: "ls /usr/bin"
          ),
          dgettext("pdp11", "ls -l /usr/games lists its games.")
        ],
        license: Shared.caldera()
      },
      %{
        id: "v5_ed",
        command: "ed /etc/passwd",
        system: "v5",
        name: "ed",
        tagline: dgettext("pdp11", "The original Unix editor, a line at a time"),
        about: [
          dgettext(
            "pdp11",
            "Ken Thompson's editor: no screen, only commands. 1,3p prints lines one to three."
          ),
          dgettext("pdp11", "The editor Unix itself was written with.")
        ],
        open: %{lines: ["System ▸ Unix V5", "ed /etc/passwd"], note: Shared.typed_note()},
        keys: [
          {"1,3p", dgettext("pdp11", "Print lines 1 to 3")},
          {"q", dgettext("pdp11", "Back to the # prompt")}
        ],
        quit: Shared.key_q(),
        tips: [
          dgettext(
            "pdp11",
            "a adds lines after the current one; a full stop on its own ends them."
          )
        ],
        license: Shared.caldera()
      },
      %{
        id: "v5_source",
        command: "cat /usr/sys/ken/clock.c",
        system: "v5",
        name: "The kernel's source",
        tagline: dgettext("pdp11", "Unix's own source code, from 1974"),
        about: [
          dgettext(
            "pdp11",
            "The Fifth Edition carries its kernel's source in /usr/sys/ken: cat clock.c shows the clock interrupt handler, in early C."
          ),
          dgettext("pdp11", "Ken Thompson and Dennis Ritchie's code, as they wrote it.")
        ],
        open: %{
          lines: ["System ▸ Unix V5", "cat /usr/sys/ken/clock.c"],
          note: Shared.typed_note()
        },
        keys: [],
        quit: Shared.ends_by_itself(),
        tips: [dgettext("pdp11", "ls /usr/sys/ken lists the kernel's files.")],
        license: Shared.caldera()
      }
    ]
  end
end
