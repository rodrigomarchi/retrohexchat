defmodule RetroHexChat.Kolibrios.Content.Shared do
  @moduledoc """
  The words every program of the KolibriOS PC shares in its sheet: how to
  open it from RUN, how to close a window, and the licence most of them carry.
  """
  use Gettext, backend: RetroHexChat.Gettext

  @doc "How to open a program by its path, from RUN."
  @spec run_note(String.t()) :: String.t()
  def run_note(command),
    do:
      dgettext(
        "kolibrios",
        "Or open Menu ▸ Run (or press Win+R), type %{command} and press Enter.",
        command: command
      )

  @doc "How to close a program's window."
  @spec close_window() :: %{key: String.t(), action: String.t()}
  def close_window,
    do: %{
      key: "Alt+F4",
      action: dgettext("kolibrios", "or click the × at the window's top right")
    }

  @doc "How to close a program that also quits with Esc."
  @spec close_with_esc() :: %{key: String.t(), action: String.t()}
  def close_with_esc,
    do: %{
      key: "Esc",
      action: dgettext("kolibrios", "or Alt+F4, or the × at the window's top right")
    }

  @doc "How to close a program that fills the screen, with no window to close."
  @spec close_full_screen_with_esc() :: %{key: String.t(), action: String.t()}
  def close_full_screen_with_esc,
    do: %{key: "Esc", action: dgettext("kolibrios", "or Alt+F4")}

  @doc "The licence of the KolibriOS project, which most programs carry."
  @spec gpl() :: String.t()
  def gpl, do: dgettext("kolibrios", "GNU GPL version 2 (part of KolibriOS)")
end
