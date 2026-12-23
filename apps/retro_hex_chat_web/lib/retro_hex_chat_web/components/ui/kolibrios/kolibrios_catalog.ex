defmodule RetroHexChatWeb.Components.UI.KolibriosCatalog do
  @moduledoc """
  KolibriOS's window: what KolibriOS is, how KolibriOS runs in the
  browser and why that is safe, the first steps on its desktop, then a tab
  per category of programs, each card opening its sheet in place — the shared
  PC window (`PcCatalog`) with KolibriOS's own tabs and words.

  The programs are `RetroHexChat.Kolibrios.Catalog`'s; their pictures come
  from `make kolibrios.shots`.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Keycap
  import RetroHexChatWeb.Components.UI.PcCatalog, only: [section: 1]

  alias RetroHexChatWeb.Components.UI.PcCatalog
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Site.Pages.Accessory

  @behaviour PcCatalog

  @category_icons %{
    games: :icon_kolibrios_games,
    demos: :icon_kolibrios_demos,
    accessories: :icon_kolibrios_accessories,
    system: :icon_kolibrios_system
  }

  @impl PcCatalog
  @doc "The icon a category and its programs are drawn with."
  @spec category_icon(atom()) :: atom()
  def category_icon(category), do: Map.fetch!(@category_icons, category)

  @impl PcCatalog
  @doc "A category's name, as its tab and heading read."
  @spec category_name(atom()) :: String.t()
  def category_name(:games), do: dpgettext("kolibrios", "kolibrios-category", "Games")
  def category_name(:demos), do: dpgettext("kolibrios", "kolibrios-category", "Demos")

  def category_name(:accessories),
    do: dpgettext("kolibrios", "kolibrios-category", "Accessories")

  def category_name(:system), do: dpgettext("kolibrios", "kolibrios-category", "System")

  @impl PcCatalog
  @doc "What a category holds, in a sentence."
  @spec category_blurb(atom()) :: String.t()
  def category_blurb(:games),
    do: dgettext("kolibrios", "Tetris, Snake, FreeCell, Minesweeper, Pong and more small games.")

  def category_blurb(:demos),
    do: dgettext("kolibrios", "Plasma, fireworks, a 3D tunnel and spinning gears, to watch.")

  def category_blurb(:accessories),
    do:
      dgettext(
        "kolibrios",
        "Paint, a text editor, a spreadsheet, calculators and music players."
      )

  def category_blurb(:system),
    do:
      dgettext(
        "kolibrios",
        "File managers, the process list, settings and the machine's insides."
      )

  @impl PcCatalog
  @doc "The pictures of `make tools.shots` that open the tabs of the categories they show."
  @spec category_feature(atom()) :: PcCatalog.feature() | nil
  def category_feature(:accessories),
    do: %{
      shot: Accessory.shot("kolibrios_accessories"),
      text:
        dgettext(
          "landing",
          "Draw in Animage, write in TinyPad, keep accounts in its spreadsheet, play an MP3 with sound, or work out sums on the calculator."
        ),
      alt: dgettext("landing", "Accessories open on the KolibriOS desktop")
    }

  def category_feature(:demos),
    do: %{
      shot: Accessory.shot("kolibrios_demos"),
      text:
        dgettext(
          "landing",
          "Plasma, fireworks, a ray tracer and spinning 3D gears: the small graphics programs the demoscene loved, running on the emulated PC."
        ),
      alt: dgettext("landing", "Demos running on KolibriOS")
    }

  def category_feature(:games),
    do: %{
      shot: Accessory.shot("kolibrios_games"),
      text:
        dgettext(
          "landing",
          "Tetris, Snake, FreeCell, Minesweeper, Pong, Xonix, tanks and puzzles, each a few kilobytes of assembly or C."
        ),
      alt: dgettext("landing", "Games open on the KolibriOS desktop")
    }

  def category_feature(_category), do: nil

  @impl PcCatalog
  @spec open_label() :: String.t()
  def open_label, do: dgettext("kolibrios", "Open KolibriOS")

  @impl PcCatalog
  @spec how_to_open() :: String.t()
  def how_to_open, do: dgettext("kolibrios", "Open KolibriOS, then:")

  attr :id, :string, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :screen, :map, required: true, doc: "KolibriOS's screen: src, width, height"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true
  attr :sign_in_path, :string, default: nil, doc: "for a visitor: where Open KolibriOS leads"
  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  attr :heading, :string,
    default: "h2",
    doc: "the first tab's heading tag: `h1` where the window is the page"

  @spec kolibrios_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def kolibrios_catalog(assigns) do
    ~H"""
    <PcCatalog.pc_catalog
      id={@id}
      prefix="kolibrios"
      content={__MODULE__}
      icon={:icon_kolibrios}
      powered_by="KolibriOS"
      categories={@categories}
      selected={@selected}
      tab={@tab}
      target={@target}
      open_path={@open_path}
      sign_in_path={@sign_in_path}
      licences_url={@licences_url}
      source_url={@source_url}
    >
      <:intro value="kolibrios" label="KolibriOS" icon={:icon_kolibrios}>
        <.kolibrios_page screen={@screen} heading={@heading} />
      </:intro>
      <:intro value="safety" label={dgettext("kolibrios", "How it works")} icon={:icon_shield}>
        <.kolibrios_safety />
      </:intro>
      <:intro
        value="first-steps"
        label={dpgettext("kolibrios", "kolibrios-tab", "First steps")}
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
  Everything on KolibriOS as a list, category by category: each program's name,
  its line and its RUN path. The help shows this; the
  window shows the same programs as cards with full sheets.
  """
  @spec kolibrios_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def kolibrios_catalog_list(assigns) do
    ~H"""
    <PcCatalog.pc_catalog_list
      prefix="kolibrios"
      content={__MODULE__}
      categories={@categories}
      heading={@heading}
    />
    """
  end

  attr :screen, :map, required: true
  attr :heading, :string, required: true

  defp kolibrios_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="kolibrios-page-kolibrios">
      <PcCatalog.intro_head
        icon={:icon_kolibrios}
        heading={@heading}
        heading_id="kolibrios-heading"
        title={dgettext("landing", "KolibriOS online: a whole system on one floppy, in your browser")}
      >
        {dgettext(
          "landing",
          "KolibriOS, a tiny free operating system written in assembly language, boots in a tab of your browser, opened from the chat's desktop."
        )}
        {dgettext(
          "landing",
          "Its desktop, its games, its demos and its programs all fit on one 1.44 MB floppy: play Tetris or Snake, watch the plasma and 3D demos, draw in Animage, write in TinyPad."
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
          alt={dgettext("kolibrios", "The KolibriOS desktop, with its icons and taskbar")}
          class="dos-catalog__screen"
          data-testid="kolibrios-sheet-screen"
          fetchpriority={@heading == "h1" && "high"}
        />
        <.section icon={:icon_hex_stone} title={dgettext("kolibrios", "What is KolibriOS?")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "kolibrios",
              "KolibriOS is a tiny free operating system for PCs, written almost entirely in assembly language. Its kernel, its desktop and dozens of programs fit on a single 1.44 MB floppy disk."
            )}
          </p>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "kolibrios",
              "It grew out of MenuetOS in 2004 and is still made by a small team of volunteers. Kolibri is Russian for hummingbird: small and fast."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "kolibrios",
              "It is not a copy of another system: its windows, menus and programs are its own."
            )}
          </p>
        </.section>
      </div>
      <.section
        icon={:icon_kolibrios_games}
        title={dgettext("kolibrios", "What comes with KolibriOS?")}
      >
        <ul class="space-y-retro-4 text-sm">
          <li
            :for={category <- RetroHexChat.Kolibrios.Catalog.categories()}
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

  @doc "How KolibriOS runs in the browser and why that is safe: the window's tab and the public page."
  @spec kolibrios_safety(map()) :: Phoenix.LiveView.Rendered.t()
  def kolibrios_safety(assigns) do
    ~H"""
    <PcCatalog.safety prefix="kolibrios">
      <.section icon={:icon_browser} title={dgettext("kolibrios", "In a tab of its own")}>
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext(
            "kolibrios",
            "It opens in a new tab, so the chat stays fast while it runs. It boots from its floppy every time: a settings screen waits five seconds, then the desktop appears, about fifteen seconds in all."
          )}
        </p>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "kolibrios",
            "The first time, it downloads about 5 megabytes: the emulator and the floppy itself."
          )}
        </p>
      </.section>
      <.section icon={:icon_rules} title={dgettext("kolibrios", "Free to use and share")}>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "kolibrios",
            "KolibriOS and v86 are free software. The floppy is the project's own, with nothing added; a few files whose licence could not be shown were taken off. Every license, and the source code, is linked below."
          )}
        </p>
      </.section>
    </PcCatalog.safety>
    """
  end

  defp first_steps_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="kolibrios-page-first-steps">
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <.section icon={:icon_kolibrios} title={dgettext("kolibrios", "The desktop")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "kolibrios",
              "The Menu button, at the bottom left, opens the menu of every program. Click an icon on the desktop once to open it."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "kolibrios",
              "Every sheet here says where its program is in the menu, and the path that opens it from RUN."
            )}
          </p>
        </.section>
        <.section icon={:icon_btn_keyboard} title={dgettext("kolibrios", "Mouse and keyboard")}>
          <ul class="space-y-retro-4 text-sm leading-relaxed">
            <li>
              {dgettext(
                "kolibrios",
                "Click the screen and your mouse moves the pointer; press Esc to have your mouse back."
              )}
            </li>
            <li>
              {dgettext("kolibrios", "KolibriOS uses an American keyboard, whatever yours is.")}
            </li>
            <li>
              {dgettext(
                "kolibrios",
                "On a phone, drag a finger across the screen to move the pointer, as on a laptop's touchpad; the Keyboard button at the top opens your keyboard. It is easiest with a mouse."
              )}
            </li>
            <li>
              <.keycap>Win+R</.keycap>
              {dgettext("kolibrios", "opens RUN, where a program's path starts it.")}
            </li>
            <li>
              <.keycap>Ctrl+Alt+Del</.keycap>
              {dgettext(
                "kolibrios",
                "opens the process list; it is a button at the top of KolibriOS's tab, since the browser keeps those keys."
              )}
            </li>
          </ul>
        </.section>
        <.section icon={:icon_warning} title={dgettext("kolibrios", "Closing a program")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "kolibrios",
              "Alt+F4, or the × at a window's top right, closes it. If KolibriOS gets stuck, Restart in its tab boots it again from the floppy."
            )}
          </p>
        </.section>
        <.section icon={:icon_radio} title={dgettext("kolibrios", "With sound")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "kolibrios",
              "KolibriOS drives the Sound Blaster card emulated here: its music players play MP3 and WAV files aloud."
            )}
          </p>
        </.section>
      </div>
      <PcCatalog.help_section topics={~w(ui-kolibrios cmd-kolibrios keyboard-shortcuts)} />
    </div>
    """
  end
end
