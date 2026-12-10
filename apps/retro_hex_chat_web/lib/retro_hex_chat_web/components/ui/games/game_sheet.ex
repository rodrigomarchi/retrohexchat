defmodule RetroHexChatWeb.Components.UI.GameSheet do
  @moduledoc """
  An arcade game's sheet: its icon, name, line and engine, its screenshot
  beside what it is, then its keys and its tips, and why it may be given away
  (its licence, its engine's source, the full licence texts). The game's public
  page and the in-app Arcade show this same sheet, so the game reads the same
  before and after signing in; only the buttons differ, and they sit in the
  same place — the `actions` slot, beside the name.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Keycap
  import RetroHexChatWeb.Components.UI.Badge
  import RetroHexChatWeb.Components.UI.Landing.GameCards, only: [game_screenshot: 1, item_icon: 1]

  attr :game, :map, required: true, doc: "a `RetroHexChatWeb.GameCatalog` arcade game"
  attr :heading, :string, default: "h2", doc: "the name's tag: the public page's h1"
  attr :heading_id, :string, default: nil
  attr :class, :string, default: nil
  attr :rest, :global

  slot :actions, doc: "the ways in, beside the name"
  slot :how, doc: "how the item is opened, under what it is (a DOS program's command)"

  @spec game_sheet(map()) :: Phoenix.LiveView.Rendered.t()
  def game_sheet(assigns) do
    ~H"""
    <div class={classes(["flex flex-col gap-retro-10", @class])} {@rest}>
      <div class="flex flex-wrap items-center gap-retro-12">
        <.item_icon game={@game} class="h-12 w-12 flex-shrink-0" />
        <div class="min-w-[12rem] flex-1 space-y-retro-2">
          <.dynamic tag={@heading} id={@heading_id} class="text-lg font-bold leading-tight text-text">
            {@game.name}
          </.dynamic>
          <p class="text-sm leading-snug">{@game.tagline}</p>
          <.badge :if={@game.engine_name} variant="secondary">
            {dgettext("games", "%{engine} Engine", engine: @game.engine_name)}
          </.badge>
        </div>
        <div :if={@actions != []} class="flex flex-wrap gap-retro-6">
          {render_slot(@actions)}
        </div>
      </div>

      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <div class="shadow-retro-field">
          <.game_screenshot game={@game} main />
        </div>
        <fieldset :if={@game.about != []} class="retro-fieldset min-w-0 p-retro-8">
          <legend class="px-retro-4 text-xs font-bold">{dgettext("games", "About")}</legend>
          <p :for={paragraph <- @game.about} class="mb-retro-6 text-sm leading-relaxed last:mb-0">
            {paragraph}
          </p>
        </fieldset>
      </div>

      <fieldset :if={@how != []} class="retro-fieldset min-w-0 p-retro-8" data-testid="game-how">
        <legend class="px-retro-4 text-xs font-bold">{dgettext("games", "How to Open It")}</legend>
        {render_slot(@how)}
      </fieldset>

      <div
        :if={@game.keys != [] or @game.tips != []}
        class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2"
      >
        <fieldset
          :if={@game.keys != []}
          class="retro-fieldset min-w-0 p-retro-8"
          data-testid="game-controls"
        >
          <legend class="px-retro-4 text-xs font-bold">
            {dgettext("games", "Keyboard Controls")}
          </legend>
          <table class="w-full text-xs leading-snug">
            <thead>
              <tr>
                <th class="w-[7.75rem] border-b border-gray-400 py-retro-2 pr-retro-6 text-left font-bold">
                  {dgettext("games", "Key")}
                </th>
                <th class="border-b border-gray-400 py-retro-2 text-left font-bold">
                  {dgettext("games", "Action")}
                </th>
              </tr>
            </thead>
            <tbody>
              <tr :for={{key, action} <- @game.keys}>
                <td class="w-[7.75rem] whitespace-nowrap py-retro-2 pr-retro-6 align-top">
                  <.keycap>{key}</.keycap>
                </td>
                <td class="py-retro-2 align-top">{action}</td>
              </tr>
            </tbody>
          </table>
        </fieldset>

        <fieldset :if={@game.tips != []} class="retro-fieldset min-w-0 p-retro-8">
          <legend class="px-retro-4 text-xs font-bold">{dgettext("games", "Tips")}</legend>
          <ul class="list-disc space-y-retro-4 pl-retro-16 text-sm leading-relaxed">
            <li :for={tip <- @game.tips}>{tip}</li>
          </ul>
        </fieldset>
      </div>

      <fieldset
        :if={@game.license}
        class="retro-fieldset min-w-0 p-retro-8"
        data-testid="game-license"
      >
        <legend class="px-retro-4 text-xs font-bold">
          {dgettext("games", "License & Credits")}
        </legend>
        <p class="mb-retro-6 text-sm leading-relaxed">{@game.license.data}</p>
        <p class="mb-retro-6 text-sm leading-relaxed">
          <span :if={@game.license[:engine]}>
            {dgettext("games", "Engine: %{engine}, under the %{license}.",
              engine: @game.license.engine,
              license: @game.license.engine_license
            )}
          </span>
          <.link
            href={@game.license.source_url}
            target="_blank"
            rel="noopener"
            class="underline"
            data-testid="game-license-source"
          >
            {dgettext("games", "Source code")}
          </.link>
        </p>
        <.link
          href={@game.license.url}
          target="_blank"
          rel="noopener"
          class="text-sm underline"
          data-testid="game-license-file"
        >
          {dgettext("games", "Full license texts")}
        </.link>
      </fieldset>
    </div>
    """
  end
end
