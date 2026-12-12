# ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
defmodule RetroHexChat.Commands.Handlers.Reactos do
  @moduledoc "Handler for /reactos — opens the window its menu entry opens"
  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Commands.Handler

  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use RetroHexChat.Commands.Handler,
    name: "reactos",
    category: :basics,
    syntax: "/reactos",
    summary:
      dgettext(
        "commands",
        "Open ReactOS, a PC running a free Windows-like system in your browser."
      ),
    description:
      dgettext(
        "commands",
        "Open the ReactOS PC: a free system made to run Windows programs, opening at its desktop in your browser, with its games, accessories and screen savers. Nothing is saved when it is switched off."
      ),
    examples: ["/reactos"]

  @impl true
  @spec execute([String.t()], Handler.context()) :: Handler.result()
  def execute(_args, _context), do: {:ok, :ui_action, :open_reactos, %{}}
end
