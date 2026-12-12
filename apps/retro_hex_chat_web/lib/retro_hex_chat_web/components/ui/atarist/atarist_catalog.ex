defmodule RetroHexChatWeb.Components.UI.AtaristCatalog do
  @moduledoc """
  The Atari ST PC's window: what Atari ST is, how the PC runs in the browser
  and why that is safe, the first steps on its desktop, then a tab per
  category of programs, each card opening its sheet in place — the shared PC
  window (`PcCatalog`) with Atari ST's own tabs and words.

  The programs are `RetroHexChat.Atarist.Catalog`'s; their pictures come from
  `make atarist.shots`.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.PcCatalog, only: [section: 1]

  alias RetroHexChatWeb.Components.UI.PcCatalog
  alias RetroHexChatWeb.Icons

  @behaviour PcCatalog

  @category_icons %{
    games: :icon_atarist_games,
    demos: :icon_atarist_demos,
    system: :icon_atarist_system
  }

  @impl PcCatalog
  @doc "The icon a category and its programs are drawn with."
  @spec category_icon(atom()) :: atom()
  def category_icon(category), do: Map.fetch!(@category_icons, category)

  @impl PcCatalog
  @doc "A category's name, as its tab and heading read."
  @spec category_name(atom()) :: String.t()
  def category_name(:games), do: dpgettext("atarist", "atarist-category", "Games")
  def category_name(:demos), do: dpgettext("atarist", "atarist-category", "Demos")
  def category_name(:system), do: dpgettext("atarist", "atarist-category", "System")

  @impl PcCatalog
  @doc "What a category holds, in a sentence."
  @spec category_blurb(atom()) :: String.t()
  def category_blurb(:games),
    do: dgettext("atarist", "Landers, shooters, a frog and puzzles, free from their authors.")

  def category_blurb(:demos),
    do: dgettext("atarist", "Graphics and music from today's Atari ST demoscene.")

  def category_blurb(:system),
    do: dgettext("atarist", "EmuTOS's desktop, with its windows and menus.")

  @impl PcCatalog
  @spec how_to_open() :: String.t()
  def how_to_open, do: dgettext("atarist", "Open the PC, then:")

  attr :id, :string, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :screen, :map, required: true, doc: "the PC's screen: src, width, height"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true
  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  @spec atarist_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def atarist_catalog(assigns) do
    ~H"""
    <PcCatalog.pc_catalog
      id={@id}
      prefix="atarist"
      content={__MODULE__}
      icon={:icon_atarist}
      powered_by="EmuTOS"
      categories={@categories}
      selected={@selected}
      tab={@tab}
      target={@target}
      open_path={@open_path}
      licences_url={@licences_url}
      source_url={@source_url}
    >
      <:intro value="atarist" label="Atari ST" icon={:icon_atarist}>
        <.atarist_page screen={@screen} />
      </:intro>
      <:intro value="safety" label={dgettext("atarist", "How it works")} icon={:icon_shield}>
        <.atarist_safety />
      </:intro>
      <:intro
        value="first-steps"
        label={dpgettext("atarist", "atarist-tab", "First steps")}
        icon={:icon_lightbulb}
      >
        <.first_steps_page />
      </:intro>
    </PcCatalog.pc_catalog>
    """
  end

  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :heading, :string, default: "h3", doc: "each category's heading tag"

  @doc """
  Everything on the PC as a list, category by category: each program's name,
  its line and its command. The public page and the help show this; the
  window shows the same programs as cards with full sheets.
  """
  @spec atarist_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def atarist_catalog_list(assigns) do
    ~H"""
    <PcCatalog.pc_catalog_list
      prefix="atarist"
      content={__MODULE__}
      categories={@categories}
      heading={@heading}
    />
    """
  end

  attr :screen, :map, required: true

  defp atarist_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="atarist-page-atarist">
      <div class="flex flex-wrap items-center gap-retro-12">
        <Icons.icon_atarist class="h-12 w-12 flex-shrink-0" />
        <div class="min-w-[12rem] flex-1">
          <h2 class="text-lg font-bold leading-tight">
            {dgettext("atarist", "The Atari ST, in your browser")}
          </h2>
          <p class="text-sm">
            {dgettext(
              "atarist",
              "An Atari ST running the free EmuTOS, with games and demos whose authors let anyone share them."
            )}
          </p>
        </div>
      </div>
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <img
          src={@screen.src}
          width={@screen.width}
          height={@screen.height}
          alt={dgettext("atarist", "The Atari ST's green desktop, with its disk icons")}
          class="dos-catalog__screen"
          data-testid="atarist-sheet-screen"
        />
        <.section icon={:icon_hex_stone} title={dgettext("atarist", "What is the Atari ST?")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "The Atari ST came out in 1985: a mouse, windows and a desktop for far less than the computers that had them before, and the favourite of musicians, game makers and the demoscene."
            )}
          </p>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "Atari's own system, TOS, is not free to share; this ST runs EmuTOS, a free replacement written by volunteers, which runs the same programs."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "Every program here is a floppy disk of its own: pick one, and the ST starts with it."
            )}
          </p>
        </.section>
      </div>
      <.section icon={:icon_atarist_games} title={dgettext("atarist", "What is on this PC?")}>
        <ul class="space-y-retro-4 text-sm">
          <li
            :for={category <- RetroHexChat.Atarist.Catalog.categories()}
            class="flex items-start gap-retro-6"
          >
            {apply(Icons, category_icon(category), [%{class: "h-4 w-4 flex-shrink-0"}])}
            <span><b>{category_name(category)}</b> — {category_blurb(category)}</span>
          </li>
        </ul>
      </.section>
    </div>
    """
  end

  @doc "How the PC runs in the browser and why that is safe: the window's tab and the public page."
  @spec atarist_safety(map()) :: Phoenix.LiveView.Rendered.t()
  def atarist_safety(assigns) do
    ~H"""
    <PcCatalog.safety prefix="atarist">
      <:emulator>
        <.section icon={:icon_cpu} title={dgettext("atarist", "A whole computer, simulated")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "The Atari ST is simulated by EstyJS, an emulator: its processor, memory, screen, keyboard and floppy drives exist only in your browser."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "EstyJS is written in JavaScript, which every modern browser runs. Nothing is installed on your computer."
            )}
          </p>
        </.section>
      </:emulator>
      <.section icon={:icon_browser} title={dgettext("atarist", "In a tab of its own")}>
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext(
            "atarist",
            "The PC opens in a new tab, so the chat stays fast while it runs. It starts in a few seconds; picking a disk starts it again with that disk."
          )}
        </p>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "atarist",
            "The first time, it downloads about 1 megabyte, and each disk under 1 megabyte more."
          )}
        </p>
      </.section>
      <.section icon={:icon_rules} title={dgettext("atarist", "Free to use and share")}>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "atarist",
            "EmuTOS and EstyJS are free software, and every program's author lets anyone share it, in the words quoted in the licenses. Every license, and the source code, is linked below."
          )}
        </p>
      </.section>
    </PcCatalog.safety>
    """
  end

  defp first_steps_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="atarist-page-first-steps">
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <.section icon={:icon_atarist} title={dgettext("atarist", "The Disk list")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "At the top of the PC's tab, the Disk list holds every program: pick one and the ST starts afresh with that floppy, which starts the program by itself."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "No disk starts the ST at its desktop, where double-clicking an icon opens it."
            )}
          </p>
        </.section>
        <.section icon={:icon_btn_keyboard} title={dgettext("atarist", "Mouse and keyboard")}>
          <ul class="space-y-retro-4 text-sm leading-relaxed">
            <li>
              {dgettext(
                "atarist",
                "The ST's pointer follows your mouse. Games are played with the arrow keys and Space, or the keys their title screen shows."
              )}
            </li>
            <li>
              {dgettext("atarist", "The ST uses an American keyboard, whatever yours is.")}
            </li>
          </ul>
        </.section>
        <.section icon={:icon_radio} title={dgettext("atarist", "Sound")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "The ST starts silent: press Sound off, at the top of its tab, and its sound chip plays."
            )}
          </p>
        </.section>
        <.section icon={:icon_warning} title={dgettext("atarist", "Leaving a program")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "atarist",
              "Pick another disk, or press Restart: the ST starts again from the beginning."
            )}
          </p>
        </.section>
      </div>
    </div>
    """
  end
end
