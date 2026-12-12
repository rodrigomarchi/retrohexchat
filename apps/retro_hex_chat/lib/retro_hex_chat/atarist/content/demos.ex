# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Atarist.Content.Demos do
  @moduledoc "The Atari ST's demos, as the catalogue (`RetroHexChat.Atarist.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Atarist.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "stepback",
        command: "stepback",
        name: "Stepping Back",
        tagline: dgettext("atarist", "A demo by the MegaBuSTers, from 2024"),
        about: [
          dgettext(
            "atarist",
            "Graphics and music made in 2024 for the Atari ST of 1985, the way the demoscene still does."
          )
        ],
        open: %{lines: ["Disk ▸ Stepping Back"], note: Shared.disk_note("Stepping Back")},
        keys: [],
        quit: Shared.change_disk(),
        tips: [],
        license: dgettext("atarist", "GNU AGPL version 3 or later (the MegaBuSTers)")
      },
      %{
        id: "tstd0hmg",
        command: "tstd0hmg",
        name: "TSTD0HMG",
        tagline: dgettext("atarist", "A cracktro-style demo, from 2025"),
        about: [
          dgettext(
            "atarist",
            "A short demo in the style of the intros crackers once put before games, made new in 2025."
          )
        ],
        open: %{lines: ["Disk ▸ TSTD0HMG"], note: Shared.disk_note("TSTD0HMG")},
        keys: [],
        quit: Shared.change_disk(),
        tips: [],
        license: dgettext("atarist", "GNU AGPL version 3 or later (the MegaBuSTers)")
      }
    ]
  end
end
