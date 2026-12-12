# ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
defmodule RetroHexChat.Commands.Handlers.Atarist do
  @moduledoc "Handler for /atarist — opens the window its menu entry opens"
  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Commands.Handler

  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use RetroHexChat.Commands.Handler,
    name: "atarist",
    category: :basics,
    syntax: "/atarist",
    summary:
      dgettext(
        "commands",
        "Open the Atari ST, with free games and demos, in your browser."
      ),
    description:
      dgettext(
        "commands",
        "Open the Atari ST: the computer of 1985, running the free EmuTOS in your browser, with free games and demos, each on its own floppy. Nothing is saved when it is switched off."
      ),
    examples: ["/atarist"]

  @impl true
  @spec execute([String.t()], Handler.context()) :: Handler.result()
  def execute(_args, _context), do: {:ok, :ui_action, :open_atarist, %{}}
end
