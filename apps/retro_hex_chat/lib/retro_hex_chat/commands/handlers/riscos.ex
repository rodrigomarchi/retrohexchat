# ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
defmodule RetroHexChat.Commands.Handlers.Riscos do
  @moduledoc "Handler for /riscos — opens the window its menu entry opens"
  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Commands.Handler

  # ex_dna:disable-for-next-line a command's declaration: literal gettext texts, one module per command
  use RetroHexChat.Commands.Handler,
    name: "riscos",
    category: :basics,
    syntax: "/riscos",
    summary:
      dgettext(
        "commands",
        "Open RISC OS, the Acorn desktop of the 1990s, in your browser."
      ),
    description:
      dgettext(
        "commands",
        "Open the RISC OS PC: an Acorn Risc PC running RISC OS 5 in your browser, with Draw, Paint, Edit, Maestro and its games. Nothing is saved when it is switched off."
      ),
    examples: ["/riscos"]

  @impl true
  @spec execute([String.t()], Handler.context()) :: Handler.result()
  def execute(_args, _context), do: {:ok, :ui_action, :open_riscos, %{}}
end
