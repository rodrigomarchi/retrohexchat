defmodule RetroHexChat.Riscos.Content.Shared do
  @moduledoc """
  The words every program of the RISC OS PC shares in its sheet: how to open
  it from the command line, how to close its window or quit it, and the
  licence most of them carry.
  """
  use Gettext, backend: RetroHexChat.Gettext

  @doc "How to open a program by its command line."
  @spec run_note(String.t()) :: String.t()
  def run_note(command),
    do:
      dgettext("riscos", "Or press F12, type %{command} and press Return twice.",
        command: command
      )

  @doc "How to quit a program that waits on the icon bar."
  @spec quit_app() :: %{key: nil, action: String.t()}
  def quit_app,
    do: %{
      key: nil,
      action:
        dgettext(
          "riscos",
          "Click the window's close button, top left; to quit, open the menu (the wheel) over its icon-bar icon and choose Quit"
        )
    }

  @doc "How to close a window."
  @spec close_window() :: %{key: nil, action: String.t()}
  def close_window,
    do: %{key: nil, action: dgettext("riscos", "Click the window's close button, top left")}

  @doc "The licence of the programs RISC OS Open ships as part of RISC OS 5."
  @spec rool() :: String.t()
  def rool, do: dgettext("riscos", "Part of RISC OS 5, from RISC OS Open (Apache 2.0)")
end
