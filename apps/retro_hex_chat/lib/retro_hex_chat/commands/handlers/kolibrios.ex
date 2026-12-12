# ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
defmodule RetroHexChat.Commands.Handlers.Kolibrios do
  @moduledoc "Handler for /kolibrios — opens the window its menu entry opens"
  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Commands.Handler

  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use RetroHexChat.Commands.Handler,
    name: "kolibrios",
    category: :basics,
    syntax: "/kolibrios",
    summary:
      dgettext(
        "commands",
        "Open KolibriOS, a PC whose whole system fits on one floppy, in your browser."
      ),
    description:
      dgettext(
        "commands",
        "Open the KolibriOS PC: a tiny free system with a desktop, games, demos and accessories, booting from a single floppy in your browser. Nothing is saved when it is switched off."
      ),
    examples: ["/kolibrios"]

  @impl true
  @spec execute([String.t()], Handler.context()) :: Handler.result()
  def execute(_args, _context), do: {:ok, :ui_action, :open_kolibrios, %{}}
end
