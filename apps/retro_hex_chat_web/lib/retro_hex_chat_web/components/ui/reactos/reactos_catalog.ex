defmodule RetroHexChatWeb.Components.UI.ReactosCatalog do
  @moduledoc """
  ReactOS's window: what ReactOS is, how ReactOS runs in the browser
  and why that is safe, the first steps on its desktop, then a tab per
  category of programs, each card opening its sheet in place — the shared PC
  window (`PcCatalog`) with ReactOS's own tabs and words.

  The programs are `RetroHexChat.Reactos.Catalog`'s; their pictures come
  from `make reactos.shots`.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Keycap
  import RetroHexChatWeb.Components.UI.PcCatalog, only: [section: 1]

  alias RetroHexChatWeb.Components.UI.PcCatalog
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Site.Pages.Accessory

  @behaviour PcCatalog

  @category_icons %{
    games: :icon_reactos_games,
    accessories: :icon_reactos_accessories,
    system: :icon_reactos_system,
    screensavers: :icon_reactos_screensavers
  }

  @impl PcCatalog
  @doc "The icon a category and its programs are drawn with."
  @spec category_icon(atom()) :: atom()
  def category_icon(category), do: Map.fetch!(@category_icons, category)

  @impl PcCatalog
  @doc "A category's name, as its tab and heading read."
  @spec category_name(atom()) :: String.t()
  def category_name(:games), do: dpgettext("reactos", "reactos-category", "Games")
  def category_name(:accessories), do: dpgettext("reactos", "reactos-category", "Accessories")
  def category_name(:system), do: dpgettext("reactos", "reactos-category", "System")
  def category_name(:screensavers), do: dpgettext("reactos", "reactos-category", "Screen Savers")

  @impl PcCatalog
  @doc "What a category holds, in a sentence."
  @spec category_blurb(atom()) :: String.t()
  def category_blurb(:games),
    do: dgettext("reactos", "Solitaire, Spider and Minesweeper, played with the mouse.")

  def category_blurb(:accessories),
    do: dgettext("reactos", "Paint, WordPad, Notepad, the calculator and other small tools.")

  def category_blurb(:system),
    do: dgettext("reactos", "Files, the command prompt, settings and the machine's insides.")

  def category_blurb(:screensavers),
    do: dgettext("reactos", "The animations a PC showed when nobody was using it.")

  @impl PcCatalog
  @doc "The pictures of `make tools.shots` that open the tabs of the categories they show."
  @spec category_feature(atom()) :: PcCatalog.feature() | nil
  def category_feature(:accessories),
    do: %{
      shot: Accessory.shot("reactos_accessories"),
      text:
        dgettext(
          "landing",
          "Draw in Paint, write a letter in WordPad, take notes in Notepad or work out sums on the calculator."
        ),
      alt:
        dgettext(
          "landing",
          "Paint open on ReactOS, its tools and colours around the canvas"
        )
    }

  def category_feature(:games),
    do: %{
      shot: Accessory.shot("reactos_games"),
      text:
        dgettext(
          "landing",
          "Solitaire, Spider Solitaire and Minesweeper, the games every PC of the era came with, played with the mouse."
        ),
      alt: dgettext("landing", "Solitaire on ReactOS, the cards dealt on green")
    }

  def category_feature(:screensavers),
    do: %{
      shot: Accessory.shot("reactos_screensavers"),
      text:
        dgettext(
          "landing",
          "The animations a PC showed when nobody used it: the Matrix rain, a maze that solves itself, starfields and butterflies in 3D."
        ),
      alt: dgettext("landing", "The maze screen saver on ReactOS, finding its way through")
    }

  def category_feature(_category), do: nil

  @impl PcCatalog
  @spec open_label() :: String.t()
  def open_label, do: dgettext("reactos", "Open ReactOS")

  @impl PcCatalog
  @spec how_to_open() :: String.t()
  def how_to_open, do: dgettext("reactos", "Open ReactOS, then:")

  attr :id, :string, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :screen, :map, required: true, doc: "ReactOS's screen: src, width, height"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true
  attr :sign_in_path, :string, default: nil, doc: "for a visitor: where Open ReactOS leads"
  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  attr :heading, :string,
    default: "h2",
    doc: "the first tab's heading tag: `h1` where the window is the page"

  @spec reactos_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def reactos_catalog(assigns) do
    ~H"""
    <PcCatalog.pc_catalog
      id={@id}
      prefix="reactos"
      content={__MODULE__}
      icon={:icon_reactos}
      powered_by="ReactOS"
      categories={@categories}
      selected={@selected}
      tab={@tab}
      target={@target}
      open_path={@open_path}
      sign_in_path={@sign_in_path}
      licences_url={@licences_url}
      source_url={@source_url}
    >
      <:intro value="reactos" label="ReactOS" icon={:icon_reactos}>
        <.reactos_page screen={@screen} heading={@heading} />
      </:intro>
      <:intro value="safety" label={dgettext("reactos", "How it works")} icon={:icon_shield}>
        <.reactos_safety />
      </:intro>
      <:intro
        value="first-steps"
        label={dpgettext("reactos", "reactos-tab", "First steps")}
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
  Everything on ReactOS as a list, category by category: each program's name,
  its line and its Run command. The help shows this; the
  window shows the same programs as cards with full sheets.
  """
  @spec reactos_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def reactos_catalog_list(assigns) do
    ~H"""
    <PcCatalog.pc_catalog_list
      prefix="reactos"
      content={__MODULE__}
      categories={@categories}
      heading={@heading}
    />
    """
  end

  attr :screen, :map, required: true
  attr :heading, :string, required: true

  defp reactos_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="reactos-page-reactos">
      <PcCatalog.intro_head
        icon={:icon_reactos}
        heading={@heading}
        heading_id="reactos-heading"
        title={dgettext("landing", "ReactOS online: a free Windows-like system in your browser")}
      >
        {dgettext(
          "landing",
          "ReactOS, a free operating system made to run Windows programs, runs in a tab of your browser, opened from the chat's desktop."
        )}
        {dgettext(
          "landing",
          "It opens at its desktop in a few seconds: play Solitaire, draw in Paint, write in WordPad, look around Explorer and the Control Panel."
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
          alt={dgettext("reactos", "The ReactOS desktop, with its Start menu and icons")}
          class="dos-catalog__screen"
          data-testid="reactos-sheet-screen"
          fetchpriority={@heading == "h1" && "high"}
        />
        <.section icon={:icon_hex_stone} title={dgettext("reactos", "What is ReactOS?")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "reactos",
              "ReactOS is a free operating system made to run the programs and drivers written for Windows, and it looks like the Windows of the early 2000s: a Start menu, a taskbar, windows and icons."
            )}
          </p>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "reactos",
              "None of it is Microsoft's: volunteers around the world have been writing it from scratch since the late 1990s, as free software anyone can study and share."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "reactos",
              "Its own makers call it alpha software: some programs work well, others not yet. Here that does no harm, since nothing in it is kept."
            )}
          </p>
        </.section>
      </div>
      <.section icon={:icon_reactos_games} title={dgettext("reactos", "What comes with ReactOS?")}>
        <ul class="space-y-retro-4 text-sm">
          <li
            :for={category <- RetroHexChat.Reactos.Catalog.categories()}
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

  @doc "How ReactOS runs in the browser and why that is safe: the window's tab and the public page."
  @spec reactos_safety(map()) :: Phoenix.LiveView.Rendered.t()
  def reactos_safety(assigns) do
    ~H"""
    <PcCatalog.safety prefix="reactos">
      <.section icon={:icon_browser} title={dgettext("reactos", "In a tab of its own")}>
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext(
            "reactos",
            "It opens in a new tab, so the chat stays fast while it runs. It opens straight at its desktop: it was started once, ahead of time, and saved there."
          )}
        </p>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "reactos",
            "The first time, it downloads about 25 megabytes to start. Each program downloads the first time you use it."
          )}
        </p>
      </.section>
      <.section icon={:icon_rules} title={dgettext("reactos", "Free to use and share")}>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "reactos",
            "ReactOS and v86 are free software, installed here unchanged, with nothing added. Every license, and the source code, is linked below."
          )}
        </p>
      </.section>
    </PcCatalog.safety>
    """
  end

  defp first_steps_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="reactos-page-first-steps">
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <.section icon={:icon_reactos} title={dgettext("reactos", "The desktop")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "reactos",
              "The Start button, at the bottom left, opens the menu of every program. Double-click an icon on the desktop to open it."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "reactos",
              "Every sheet here says where its program is in the Start menu, and the command that opens it from the Run box."
            )}
          </p>
        </.section>
        <.section icon={:icon_btn_keyboard} title={dgettext("reactos", "Mouse and keyboard")}>
          <ul class="space-y-retro-4 text-sm leading-relaxed">
            <li>
              {dgettext(
                "reactos",
                "Click the screen and your mouse moves the pointer; press Esc to have your mouse back."
              )}
            </li>
            <li>
              {dgettext("reactos", "ReactOS uses an American keyboard, whatever yours is.")}
            </li>
            <li>
              {dgettext(
                "reactos",
                "On a phone, drag a finger across the screen to move the pointer, as on a laptop's touchpad; the Keyboard button at the top opens your keyboard. It is easiest with a mouse."
              )}
            </li>
            <li>
              <.keycap>Ctrl+Alt+Del</.keycap>
              {dgettext(
                "reactos",
                "is a button at the top of ReactOS's tab: the browser keeps those keys."
              )}
            </li>
          </ul>
        </.section>
        <.section icon={:icon_warning} title={dgettext("reactos", "Closing a program")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "reactos",
              "Alt+F4, or the × at a window's top right, closes it. If ReactOS gets stuck, Restart in its tab brings back the desktop as it was."
            )}
          </p>
        </.section>
        <.section icon={:icon_dos_games} title={dgettext("reactos", "No sound")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "reactos",
              "ReactOS has no driver yet for the sound card emulated here, so it plays silently."
            )}
          </p>
        </.section>
      </div>
      <PcCatalog.help_section topics={~w(ui-reactos cmd-reactos keyboard-shortcuts)} />
    </div>
    """
  end
end
