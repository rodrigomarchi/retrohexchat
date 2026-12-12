# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Atarist.Content.System do
  @moduledoc "The Atari ST's desktop, as the catalogue (`RetroHexChat.Atarist.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Atarist.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "desktop",
        command: "",
        name: "The desktop",
        tagline: dgettext("atarist", "EmuTOS's GEM desktop"),
        about: [
          dgettext(
            "atarist",
            "The Atari ST's desktop, with its drive icons, menus and windows, as EmuTOS draws it."
          ),
          dgettext("atarist", "EmuTOS is a free TOS, written by volunteers to replace Atari's.")
        ],
        open: %{lines: ["Disk ▸ No disk: the desktop"], note: Shared.desktop_note()},
        keys: [
          {dpgettext("atarist", "key", "Double-click"),
           dgettext("atarist", "Open a disk or start a program")},
          {dpgettext("atarist", "key", "Drag"), dgettext("atarist", "Move icons and windows")}
        ],
        quit: Shared.change_disk(),
        tips: [dgettext("atarist", "The Desk menu says which EmuTOS this is.")],
        license: dgettext("atarist", "GNU GPL version 2 (EmuTOS)")
      }
    ]
  end
end
