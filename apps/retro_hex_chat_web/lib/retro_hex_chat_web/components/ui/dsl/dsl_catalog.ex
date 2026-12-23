defmodule RetroHexChatWeb.Components.UI.DslCatalog do
  @moduledoc """
  DSL's window: what DSL is, how DSL runs in the
  browser and why that is safe, the first steps on its desktop, then a tab
  per category of programs, each card opening its sheet in place — the shared
  PC window (`PcCatalog`) with DSL's own tabs and words.

  The programs are `RetroHexChat.Dsl.Catalog`'s; their pictures come
  from `make dsl.shots`.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Keycap
  import RetroHexChatWeb.Components.UI.PcCatalog, only: [section: 1]

  alias RetroHexChatWeb.Components.UI.PcCatalog
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Site.Pages.Accessory

  @behaviour PcCatalog

  @category_icons %{
    games: :icon_dsl_games,
    apps: :icon_dsl_apps,
    system: :icon_dsl_system
  }

  @impl PcCatalog
  @doc "The icon a category and its programs are drawn with."
  @spec category_icon(atom()) :: atom()
  def category_icon(category), do: Map.fetch!(@category_icons, category)

  @impl PcCatalog
  @doc "A category's name, as its tab and heading read."
  @spec category_name(atom()) :: String.t()
  def category_name(:games), do: dpgettext("dsl", "dsl-category", "Games")
  def category_name(:apps), do: dpgettext("dsl", "dsl-category", "Programs")
  def category_name(:system), do: dpgettext("dsl", "dsl-category", "System")

  @impl PcCatalog
  @doc "What a category holds, in a sentence."
  @spec category_blurb(atom()) :: String.t()
  def category_blurb(:games),
    do:
      dgettext(
        "dsl",
        "Solitaire, Freecell, Minesweeper, Taipei and more, from The Ace of Penguins."
      )

  def category_blurb(:apps),
    do:
      dgettext(
        "dsl",
        "A paint program, a word processor, a spreadsheet, editors, a calculator and a music player."
      )

  def category_blurb(:system),
    do: dgettext("dsl", "The desktop, a terminal, a file manager and the control panel.")

  @impl PcCatalog
  @doc "The pictures of `make tools.shots` that open the tabs of the categories they show."
  @spec category_feature(atom()) :: PcCatalog.feature() | nil
  def category_feature(:games),
    do: %{
      shot: Accessory.shot("dsl_games"),
      text:
        dgettext(
          "landing",
          "Solitaire, Freecell, Golf, Canfield, Taipei, Minesweeper, Mastermind and Pegged, from The Ace of Penguins, with their penguins on the cards."
        ),
      alt: dgettext("landing", "Solitaire from The Ace of Penguins on Damn Small Linux")
    }

  def category_feature(:apps),
    do: %{
      shot: Accessory.shot("dsl_apps"),
      text:
        dgettext(
          "landing",
          "mtPaint for pictures, Ted for documents, Siag for spreadsheets, Beaver and Vim for text, a calculator, a calendar and XMMS for music."
        ),
      alt: dgettext("landing", "mtPaint on Damn Small Linux")
    }

  def category_feature(_category), do: nil

  @impl PcCatalog
  @spec open_label() :: String.t()
  def open_label, do: dgettext("dsl", "Open Damn Small Linux")

  @impl PcCatalog
  @spec how_to_open() :: String.t()
  def how_to_open, do: dgettext("dsl", "Open Damn Small Linux, then:")

  attr :id, :string, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :screen, :map, required: true, doc: "DSL's screen: src, width, height"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true

  attr :sign_in_path, :string,
    default: nil,
    doc: "for a visitor: where Open Damn Small Linux leads"

  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  attr :heading, :string,
    default: "h2",
    doc: "the first tab's heading tag: `h1` where the window is the page"

  @spec dsl_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def dsl_catalog(assigns) do
    ~H"""
    <PcCatalog.pc_catalog
      id={@id}
      prefix="dsl"
      content={__MODULE__}
      icon={:icon_dsl}
      powered_by="Damn Small Linux"
      categories={@categories}
      selected={@selected}
      tab={@tab}
      target={@target}
      open_path={@open_path}
      sign_in_path={@sign_in_path}
      licences_url={@licences_url}
      source_url={@source_url}
    >
      <:intro value="dsl" label="DSL" icon={:icon_dsl}>
        <.dsl_page screen={@screen} heading={@heading} />
      </:intro>
      <:intro value="safety" label={dgettext("dsl", "How it works")} icon={:icon_shield}>
        <.dsl_safety />
      </:intro>
      <:intro
        value="first-steps"
        label={dpgettext("dsl", "dsl-tab", "First steps")}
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
  Everything on DSL as a list, category by category: each program's name,
  its line and its RUN path. The help shows this; the
  window shows the same programs as cards with full sheets.
  """
  @spec dsl_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def dsl_catalog_list(assigns) do
    ~H"""
    <PcCatalog.pc_catalog_list
      prefix="dsl"
      content={__MODULE__}
      categories={@categories}
      heading={@heading}
    />
    """
  end

  attr :screen, :map, required: true
  attr :heading, :string, required: true

  defp dsl_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="dsl-page-dsl">
      <PcCatalog.intro_head
        icon={:icon_dsl}
        heading={@heading}
        heading_id="dsl-heading"
        title={dgettext("landing", "Damn Small Linux online: a whole Linux desktop in your browser")}
      >
        {dgettext(
          "landing",
          "Damn Small Linux fits a whole Linux desktop on a 50 MB CD; here it boots in a tab of your browser, opened from the chat's desktop."
        )}
        {dgettext(
          "landing",
          "Play Solitaire, Freecell and Minesweeper, paint in mtPaint, write in Ted, or type commands in a real Linux terminal."
        )}
        {dgettext(
          "landing",
          "Nothing is installed and nothing is saved: every time it is opened, it starts afresh."
        )}
      </PcCatalog.intro_head>
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <img
          src={@screen.src}
          width={@screen.width}
          height={@screen.height}
          alt={dgettext("dsl", "The DSL desktop, with its icons, system monitor and taskbar")}
          class="dos-catalog__screen"
          data-testid="dsl-sheet-screen"
          fetchpriority={@heading == "h1" && "high"}
        />
        <.section icon={:icon_hex_stone} title={dgettext("dsl", "What is Damn Small Linux?")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "dsl",
              "Damn Small Linux, DSL for short, is a whole Linux desktop squeezed onto a 50 MB CD, the size of a business card: windows, a web browser, office programs and games, made to bring old PCs back to life."
            )}
          </p>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "dsl",
              "Its makers built it on Knoppix and Debian. This is its 4.11 release candidate, published in 2012, with the Linux 2.4 kernel."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "dsl",
              "The CD here is the project's own, exactly as it was published."
            )}
          </p>
        </.section>
      </div>
      <.section icon={:icon_dsl_games} title={dgettext("dsl", "What comes with DSL?")}>
        <ul class="space-y-retro-4 text-sm">
          <li
            :for={category <- RetroHexChat.Dsl.Catalog.categories()}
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

  @doc "How DSL runs in the browser and why that is safe: the window's tab and the public page."
  @spec dsl_safety(map()) :: Phoenix.LiveView.Rendered.t()
  def dsl_safety(assigns) do
    ~H"""
    <PcCatalog.safety prefix="dsl">
      <.section icon={:icon_browser} title={dgettext("dsl", "In a tab of its own")}>
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext(
            "dsl",
            "It opens in a new tab, so the chat stays fast while it runs. It boots from its CD every time: the boot: prompt waits half a minute, as it always did, then Linux starts and the desktop appears, about a minute in all. Enter at the prompt starts it at once."
          )}
        </p>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "dsl",
            "The first time, it downloads about 3 megabytes, the emulator; the CD is then read as it is needed, never more than its 50 megabytes."
          )}
        </p>
      </.section>
      <.section icon={:icon_rules} title={dgettext("dsl", "Free to use and share")}>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "dsl",
            "Damn Small Linux and v86 are free software. The CD is the project's own, byte for byte; it carries one closed wireless driver, which its makers let anyone share unchanged and which is never used here. Every license, and the source code, is linked below."
          )}
        </p>
      </.section>
    </PcCatalog.safety>
    """
  end

  defp first_steps_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="dsl-page-first-steps">
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <.section icon={:icon_dsl} title={dgettext("dsl", "The desktop")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "dsl",
              "DSL starts with its guide, Getting Started with DSL, open in a browser window: close it with the × at its top right, or read it first."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "dsl",
              "The DSL button, at the bottom left, opens the menu of every program; every sheet here says where its program is in it. The icons down the desktop's left side open the main programs too."
            )}
          </p>
        </.section>
        <.section icon={:icon_btn_keyboard} title={dgettext("dsl", "Mouse and keyboard")}>
          <ul class="space-y-retro-4 text-sm leading-relaxed">
            <li>
              {dgettext(
                "dsl",
                "Click the screen and your mouse moves the pointer; press Esc to have your mouse back."
              )}
            </li>
            <li>
              {dgettext("dsl", "DSL uses an American keyboard, whatever yours is.")}
            </li>
            <li>
              {dgettext(
                "dsl",
                "On a phone, drag a finger across the screen to move the pointer, as on a laptop's touchpad; the Keyboard button at the top opens your keyboard. It is easiest with a mouse."
              )}
            </li>
            <li>
              <.keycap>Alt+F1</.keycap>
              {dgettext("dsl", "opens the menu, like the DSL button.")}
            </li>
            <li>
              <.keycap>Ctrl+Alt+Enter</.keycap>
              {dgettext("dsl", "opens a terminal.")}
            </li>
          </ul>
        </.section>
        <.section icon={:icon_warning} title={dgettext("dsl", "Closing a program")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "dsl",
              "Alt+F4, or the × at a window's top right, closes it; the card games also quit with Q. If DSL gets stuck, Restart in its tab boots it again from the CD."
            )}
          </p>
        </.section>
      </div>
      <PcCatalog.help_section topics={~w(ui-dsl cmd-dsl keyboard-shortcuts)} />
    </div>
    """
  end
end
