# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Riscos.Content.System do
  @moduledoc "The RISC OS PC's filer, settings and system tools, as the catalogue (`RetroHexChat.Riscos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Riscos.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "filer",
        command: "Filer_OpenDir HostFS:$",
        name: "Filer",
        tagline: dgettext("riscos", "Browse the PC's disc"),
        about: [
          dgettext(
            "riscos",
            "Folders open in windows; double-click an application, whose name starts with !, to start it."
          )
        ],
        open: %{lines: ["Icon bar ▸ HostFS"], note: Shared.run_note("Filer_OpenDir HostFS:$")},
        keys: [
          {dpgettext("riscos", "key", "Double-click"),
           dgettext("riscos", "Open a folder or start a program")},
          {dpgettext("riscos", "key", "The wheel"),
           dgettext("riscos", "Opens the filer's menu: copy, rename, delete")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "riscos",
            "Applications are folders too: Shift and a double-click opens one inside."
          )
        ],
        license: Shared.rool()
      },
      %{
        id: "configure",
        command: "Filer_Run BootResources:Configure",
        name: "Configure",
        tagline: dgettext("riscos", "The PC's settings"),
        about: [
          dgettext(
            "riscos",
            "Screen, mouse, keyboard, fonts, sound, time and screen savers, each in its own setup window."
          )
        ],
        open: %{
          lines: ["Icon bar ▸ HostFS ▸ !Boot"],
          note: Shared.run_note("Filer_Run BootResources:Configure")
        },
        keys: [
          {dpgettext("riscos", "key", "Double-click"), dgettext("riscos", "Open a setup window")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("riscos", "Double-clicking !Boot is RISC OS's way to its settings.")],
        license: Shared.rool()
      },
      %{
        id: "usage",
        command: "Filer_Run HostFS:$.Utilities.!Usage",
        name: "Usage",
        tagline: dgettext("riscos", "How busy the processor is, program by program"),
        about: [
          dgettext(
            "riscos",
            "A graph on the icon bar, and a list of every running task with its share of the processor."
          )
        ],
        open: %{
          lines: ["Icon bar ▸ HostFS ▸ Utilities ▸ !Usage"],
          note: Shared.run_note("Filer_Run HostFS:$.Utilities.!Usage")
        },
        keys: [
          {dpgettext("riscos", "key", "Click"), dgettext("riscos", "Open the list of tasks")}
        ],
        quit: Shared.quit_app(),
        tips: [],
        license: dgettext("riscos", "BSD licence (Ran Mokady), shipped with RISC OS 5")
      }
    ]
  end
end
