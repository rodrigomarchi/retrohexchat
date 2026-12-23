defmodule RetroHexChat.Atarist.Content.Shared do
  @moduledoc """
  The words every program of the Atari ST shares in its sheet: every program
  is a floppy of its own, picked in the Atari ST's toolbar, and leaving it is
  picking another.
  """
  use Gettext, backend: RetroHexChat.Gettext

  @doc "How to start a program: its disk, picked in the toolbar."
  @spec disk_note(String.t()) :: String.t()
  def disk_note(name),
    do:
      dgettext(
        "atarist",
        "Pick %{name} in the Disk list at the top of the Atari ST's tab: the ST starts afresh with it.",
        name: name
      )

  @doc "How to reach the desktop: no disk."
  @spec desktop_note() :: String.t()
  def desktop_note,
    do:
      dgettext(
        "atarist",
        "Pick No disk in the Disk list at the top of the Atari ST's tab: the ST starts at its desktop."
      )

  @doc "How to leave a program: pick another disk, or restart."
  @spec change_disk() :: %{key: nil, action: String.t()}
  def change_disk,
    do: %{
      key: nil,
      action: dgettext("atarist", "Pick another disk in the Disk list, or press Restart")
    }
end
