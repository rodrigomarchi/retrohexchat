defmodule RetroHexChat.Dsl.Content.Shared do
  @moduledoc """
  The words every program of the DSL PC shares in its sheet: where the menu
  is, how a window, a terminal and the Ace of Penguins games are closed, and
  the licence of Damn Small Linux, which most programs fall under.
  """
  use Gettext, backend: RetroHexChat.Gettext

  @doc "Where the menu every program is opened from is."
  @spec menu_note() :: String.t()
  def menu_note,
    do:
      dgettext(
        "dsl",
        "The menu opens from the DSL button at the bottom left of the screen, or with Alt+F1."
      )

  @doc "How a terminal is opened."
  @spec terminal_note() :: String.t()
  def terminal_note,
    do: dgettext("dsl", "Or press Ctrl+Alt+Enter anywhere on the desktop.")

  @doc "How a program's window is closed."
  @spec close_window() :: %{key: String.t(), action: String.t()}
  def close_window,
    do: %{
      key: "Alt+F4",
      action: dgettext("dsl", "or click the × at the window's top right")
    }

  @doc "How the Ace of Penguins games quit."
  @spec quit_ace() :: %{key: String.t(), action: String.t()}
  def quit_ace,
    do: %{key: "Q", action: dgettext("dsl", "or Esc, or the × at the window's top right")}

  @doc "How Vim quits."
  @spec quit_vim() :: %{key: String.t(), action: String.t()}
  def quit_vim,
    do: %{key: ":q!", action: dgettext("dsl", "then Enter: Vim quits without saving")}

  @doc "How a terminal is closed."
  @spec quit_terminal() :: %{key: String.t(), action: String.t()}
  def quit_terminal,
    do: %{key: "exit", action: dgettext("dsl", "then Enter, or the × at the window's top right")}

  @doc "The desktop is not closed: the PC's tab is."
  @spec desktop_stays() :: %{key: nil, action: String.t()}
  def desktop_stays,
    do: %{key: nil, action: dgettext("dsl", "Close the PC's tab to switch it off.")}

  @doc "The licence of Damn Small Linux, which its programs fall under."
  @spec gpl() :: String.t()
  def gpl, do: dgettext("dsl", "GNU GPL version 2 (part of Damn Small Linux)")
end
