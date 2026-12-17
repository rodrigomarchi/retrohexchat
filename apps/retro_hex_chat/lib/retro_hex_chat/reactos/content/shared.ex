defmodule RetroHexChat.Reactos.Content.Shared do
  @moduledoc """
  The words every program of the ReactOS PC shares in its sheet: how to open
  it from the Run box, and how to close a window.
  """
  use Gettext, backend: RetroHexChat.Gettext

  @doc "How to open a program by its command, from the Run box."
  @spec run_note(String.t()) :: String.t()
  def run_note(command),
    do:
      dgettext("reactos", "Or open Start ▸ Run…, type %{command} and press Enter.",
        command: command
      )

  @doc "How to close a program's window."
  @spec close_window() :: %{key: String.t(), action: String.t()}
  def close_window,
    do: %{key: "Alt+F4", action: dgettext("reactos", "or click the × at the window's top right")}

  @doc """
  How to close a window that never takes the keyboard (the On-Screen
  Keyboard): Alt+F4 would close the window the keys go to.
  """
  @spec close_by_its_cross() :: %{key: nil, action: String.t()}
  def close_by_its_cross,
    do: %{
      key: nil,
      action:
        dgettext(
          "reactos",
          "Click the × at the window's top right: it never takes the keyboard, so Alt+F4 would close another window"
        )
    }

  @doc "How to stop a screen saver."
  @spec stop_screensaver() :: %{key: nil, action: String.t()}
  def stop_screensaver,
    do: %{key: nil, action: dgettext("reactos", "Move the mouse or press any key")}
end
