# ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
defmodule RetroHexChat.Commands.Handlers.Dsl do
  @moduledoc "Handler for /dsl — opens the window its menu entry opens"
  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Commands.Handler

  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use RetroHexChat.Commands.Handler,
    name: "dsl",
    category: :basics,
    syntax: "/dsl",
    summary:
      dgettext(
        "commands",
        "Open Damn Small Linux, a whole Linux desktop from 2008, in your browser."
      ),
    description:
      dgettext(
        "commands",
        "Open Damn Small Linux, DSL for short: a whole Linux desktop in 50 MB, running in your browser, with its card games, office programs and terminal. Nothing is saved when it is switched off."
      ),
    examples: ["/dsl"]

  @impl true
  @spec execute([String.t()], Handler.context()) :: Handler.result()
  def execute(_args, _context), do: {:ok, :ui_action, :open_dsl, %{}}
end
