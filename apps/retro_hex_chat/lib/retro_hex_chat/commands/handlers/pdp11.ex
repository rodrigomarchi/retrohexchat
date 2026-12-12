# ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
defmodule RetroHexChat.Commands.Handlers.Pdp11 do
  @moduledoc "Handler for /pdp11 — opens the window its menu entry opens"
  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Commands.Handler

  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use RetroHexChat.Commands.Handler,
    name: "pdp11",
    category: :basics,
    syntax: "/pdp11",
    summary:
      dgettext(
        "commands",
        "Open the PDP-11, with Unix V5 and 2.11BSD, in your browser."
      ),
    description:
      dgettext(
        "commands",
        "Open the PDP-11: the DEC minicomputer Unix grew up on, running Unix V5 from 1974 or 2.11BSD, with their games and tools, in your browser. Nothing is saved when it is switched off."
      ),
    examples: ["/pdp11"]

  @impl true
  @spec execute([String.t()], Handler.context()) :: Handler.result()
  def execute(_args, _context), do: {:ok, :ui_action, :open_pdp11, %{}}
end
