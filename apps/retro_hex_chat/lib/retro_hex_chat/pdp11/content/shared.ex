defmodule RetroHexChat.Pdp11.Content.Shared do
  @moduledoc """
  The words every program of the PDP-11 PC shares in its sheet: how a
  command is typed, the keys that end a program, and the licences of the
  two systems.
  """
  use Gettext, backend: RetroHexChat.Gettext

  @doc "How a program is started."
  @spec typed_note() :: String.t()
  def typed_note,
    do:
      dgettext(
        "pdp11",
        "Pick the system in the System list at the top of the PC's tab, then type the command at the # prompt and press Enter."
      )

  @doc "A program stopped with Ctrl+C, Unix's interrupt."
  @spec ctrl_c() :: %{key: String.t(), action: String.t()}
  def ctrl_c,
    do: %{key: "Ctrl+C", action: dgettext("pdp11", "stops it and brings back the # prompt")}

  @doc "Unix V5's interrupt is DEL, which the console's Backspace key sends."
  @spec delete_key() :: %{key: String.t(), action: String.t()}
  def delete_key,
    do: %{
      key: "Backspace",
      action: dgettext("pdp11", "sends DEL, Unix V5's interrupt: it stops the program")
    }

  @spec key_q() :: %{key: String.t(), action: String.t()}
  def key_q, do: %{key: "Q", action: dgettext("pdp11", "brings back the # prompt")}

  @spec q_then_y() :: %{key: String.t(), action: String.t()}
  def q_then_y, do: %{key: "Q", action: dgettext("pdp11", "then Y to confirm")}

  @spec type_quit() :: %{key: String.t(), action: String.t()}
  def type_quit, do: %{key: "quit", action: dgettext("pdp11", "then Enter")}

  @spec quit_then_y() :: %{key: String.t(), action: String.t()}
  def quit_then_y, do: %{key: "quit", action: dgettext("pdp11", "then Enter, Y and Enter")}

  @spec quit_then_yes() :: %{key: String.t(), action: String.t()}
  def quit_then_yes, do: %{key: "quit", action: dgettext("pdp11", "then Enter, yes and Enter")}

  @spec quit_vi() :: %{key: String.t(), action: String.t()}
  def quit_vi, do: %{key: ":q!", action: dgettext("pdp11", "then Enter: vi quits without saving")}

  @doc "A command that prints and ends by itself."
  @spec ends_by_itself() :: %{key: nil, action: String.t()}
  def ends_by_itself,
    do: %{
      key: nil,
      action: dgettext("pdp11", "It prints its answer and the # prompt comes back.")
    }

  @doc "Unix V5's licence."
  @spec caldera() :: String.t()
  def caldera, do: dgettext("pdp11", "Caldera's 2002 licence for UNIX Versions 1–7")

  @doc "2.11BSD's licences."
  @spec bsd() :: String.t()
  def bsd, do: dgettext("pdp11", "The BSD licence and Caldera's licence for UNIX (2.11BSD)")
end
