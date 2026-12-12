defmodule RetroHexChatWeb.ChatLive.UiActions.Accessories do
  @moduledoc """
  The Accessories — Hex Paint, ASCII Art, Hex Radio, the DOS Prompt,
  ReactOS, KolibriOS, RISC OS, the Atari ST, DSL and the PDP-11 — opened by their commands (`/paint`,
  `/ascii`, `/radio`, `/dos`, `/reactos`, `/kolibrios`, `/riscos`,
  `/atarist`, `/dsl`, `/pdp11`) the way
  their menu entries open them.
  """

  alias RetroHexChatWeb.ChatLive.Windows

  @spec handle_ui_action(Phoenix.LiveView.Socket.t(), atom(), map()) ::
          Phoenix.LiveView.Socket.t()
  def handle_ui_action(socket, :open_paint, _payload), do: Windows.open(socket, "paint")
  def handle_ui_action(socket, :open_ascii_art, _payload), do: Windows.open(socket, "ascii-art")
  def handle_ui_action(socket, :open_radio, _payload), do: Windows.open(socket, "radio")
  def handle_ui_action(socket, :open_dos, _payload), do: Windows.open(socket, "dos")
  def handle_ui_action(socket, :open_reactos, _payload), do: Windows.open(socket, "reactos")
  def handle_ui_action(socket, :open_kolibrios, _payload), do: Windows.open(socket, "kolibrios")
  def handle_ui_action(socket, :open_riscos, _payload), do: Windows.open(socket, "riscos")
  def handle_ui_action(socket, :open_atarist, _payload), do: Windows.open(socket, "atarist")
  def handle_ui_action(socket, :open_dsl, _payload), do: Windows.open(socket, "dsl")
  def handle_ui_action(socket, :open_pdp11, _payload), do: Windows.open(socket, "pdp11")
end
