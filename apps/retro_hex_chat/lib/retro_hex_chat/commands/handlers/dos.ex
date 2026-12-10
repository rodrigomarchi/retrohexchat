# ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
defmodule RetroHexChat.Commands.Handlers.Dos do
  @moduledoc "Handler for /dos — opens the window its menu entry opens"
  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Commands.Handler

  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use RetroHexChat.Commands.Handler,
    name: "dos",
    category: :basics,
    syntax: "/dos",
    summary: dgettext("commands", "Open the DOS Prompt, a PC running FreeDOS in your browser."),
    description:
      dgettext(
        "commands",
        "Open the DOS Prompt: a PC that boots FreeDOS in your browser, with DOS programs, games and programming languages. Nothing is saved when it is switched off."
      ),
    examples: ["/dos"]

  @impl true
  @spec execute([String.t()], Handler.context()) :: Handler.result()
  def execute(_args, _context), do: {:ok, :ui_action, :open_dos, %{}}
end
