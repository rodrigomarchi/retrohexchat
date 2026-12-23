defmodule RetroHexChatWeb.Components.UI.RiscosCatalog do
  @moduledoc """
  The Risc PC's window: what RISC OS is, how the Risc PC runs in the browser
  and why that is safe, the first steps on its desktop, then a tab per
  category of programs, each card opening its sheet in place — the shared PC
  window (`PcCatalog`) with RISC OS's own tabs and words.

  The programs are `RetroHexChat.Riscos.Catalog`'s; their pictures come from
  `make riscos.shots`.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Keycap
  import RetroHexChatWeb.Components.UI.PcCatalog, only: [section: 1]

  alias RetroHexChatWeb.Components.UI.PcCatalog
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Site.Pages.Accessory

  @behaviour PcCatalog

  @category_icons %{
    games: :icon_riscos_games,
    accessories: :icon_riscos_accessories,
    system: :icon_riscos_system
  }

  @impl PcCatalog
  @doc "The icon a category and its programs are drawn with."
  @spec category_icon(atom()) :: atom()
  def category_icon(category), do: Map.fetch!(@category_icons, category)

  @impl PcCatalog
  @doc "A category's name, as its tab and heading read."
  @spec category_name(atom()) :: String.t()
  def category_name(:games), do: dpgettext("riscos", "riscos-category", "Games")
  def category_name(:accessories), do: dpgettext("riscos", "riscos-category", "Accessories")
  def category_name(:system), do: dpgettext("riscos", "riscos-category", "System")

  @impl PcCatalog
  @doc "What a category holds, in a sentence."
  @spec category_blurb(atom()) :: String.t()
  def category_blurb(:games),
    do: dgettext("riscos", "Meteors, MineHunt, Patience, Blocks and the sliding puzzle.")

  def category_blurb(:accessories),
    do: dgettext("riscos", "Draw, Paint, Edit, Maestro, a calculator and small tools.")

  def category_blurb(:system),
    do: dgettext("riscos", "The filer, the settings and how busy the processor is.")

  @impl PcCatalog
  @doc "The pictures of `make tools.shots` that open the tabs of the categories they show."
  @spec category_feature(atom()) :: PcCatalog.feature() | nil
  def category_feature(:accessories),
    do: %{
      shot: Accessory.shot("riscos_accessories"),
      text:
        dgettext(
          "landing",
          "Draw shapes and maps in Draw, paint in Paint, write music in Maestro and notes in Edit."
        ),
      alt: dgettext("landing", "Draw and Maestro open on RISC OS")
    }

  def category_feature(:games),
    do: %{
      shot: Accessory.shot("riscos_games"),
      text:
        dgettext(
          "landing",
          "Meteors, MineHunt, Patience, Blocks and the sliding puzzle: the games that came on the Acorn disc."
        ),
      alt: dgettext("landing", "Games open on RISC OS")
    }

  def category_feature(_category), do: nil

  @impl PcCatalog
  @spec open_label() :: String.t()
  def open_label, do: dgettext("riscos", "Open RISC OS")

  @impl PcCatalog
  @spec how_to_open() :: String.t()
  def how_to_open, do: dgettext("riscos", "Open RISC OS, then:")

  attr :id, :string, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :screen, :map, required: true, doc: "the Risc PC's screen: src, width, height"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true
  attr :sign_in_path, :string, default: nil, doc: "for a visitor: where Open RISC OS leads"
  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  attr :heading, :string,
    default: "h2",
    doc: "the first tab's heading tag: `h1` where the window is the page"

  @spec riscos_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def riscos_catalog(assigns) do
    ~H"""
    <PcCatalog.pc_catalog
      id={@id}
      prefix="riscos"
      content={__MODULE__}
      icon={:icon_riscos}
      powered_by="RISC OS"
      categories={@categories}
      selected={@selected}
      tab={@tab}
      target={@target}
      open_path={@open_path}
      sign_in_path={@sign_in_path}
      licences_url={@licences_url}
      source_url={@source_url}
    >
      <:intro value="riscos" label="RISC OS" icon={:icon_riscos}>
        <.riscos_page screen={@screen} heading={@heading} />
      </:intro>
      <:intro value="safety" label={dgettext("riscos", "How it works")} icon={:icon_shield}>
        <.riscos_safety />
      </:intro>
      <:intro
        value="first-steps"
        label={dpgettext("riscos", "riscos-tab", "First steps")}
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
  Everything on the Risc PC as a list, category by category: each program's name,
  its line and its command. The help shows this; the
  window shows the same programs as cards with full sheets.
  """
  @spec riscos_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def riscos_catalog_list(assigns) do
    ~H"""
    <PcCatalog.pc_catalog_list
      prefix="riscos"
      content={__MODULE__}
      categories={@categories}
      heading={@heading}
    />
    """
  end

  attr :screen, :map, required: true
  attr :heading, :string, required: true

  defp riscos_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="riscos-page-riscos">
      <PcCatalog.intro_head
        icon={:icon_riscos}
        heading={@heading}
        heading_id="riscos-heading"
        title={dgettext("landing", "RISC OS online: the Acorn desktop in your browser")}
      >
        {dgettext(
          "landing",
          "RISC OS 5, the operating system of the Acorn computers, runs on an emulated Risc PC in a tab of your browser, opened from the chat's desktop."
        )}
        {dgettext(
          "landing",
          "Draw a map in Draw, paint in Paint, play Bach in Maestro, or shoot meteors: the programs come with RISC OS itself."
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
          alt={dgettext("riscos", "The RISC OS desktop, with its icon bar along the bottom")}
          class="dos-catalog__screen"
          data-testid="riscos-sheet-screen"
          fetchpriority={@heading == "h1" && "high"}
        />
        <.section icon={:icon_hex_stone} title={dgettext("riscos", "What is RISC OS?")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "RISC OS is the operating system Acorn Computers made in 1987 for its Archimedes, the first computers with an ARM processor, the kind of chip in almost every phone today."
            )}
          </p>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "Its desktop has no Start menu: programs sit as icons on the icon bar along the bottom, and every menu opens with the middle mouse button, where the pointer is."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "RISC OS 5 is open source and still made today by RISC OS Open; it runs here on an emulated Acorn Risc PC, the computer of 1994."
            )}
          </p>
        </.section>
      </div>
      <.section icon={:icon_riscos_games} title={dgettext("riscos", "What comes with RISC OS?")}>
        <ul class="space-y-retro-4 text-sm">
          <li
            :for={category <- RetroHexChat.Riscos.Catalog.categories()}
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

  @doc "How the Risc PC runs in the browser and why that is safe: the window's tab and the public page."
  @spec riscos_safety(map()) :: Phoenix.LiveView.Rendered.t()
  def riscos_safety(assigns) do
    ~H"""
    <PcCatalog.safety prefix="riscos">
      <:emulator>
        <.section icon={:icon_cpu} title={dgettext("riscos", "A whole computer, simulated")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "The Risc PC is simulated by RPCEmu, an emulator: its ARM processor, memory, screen, keyboard and disc exist only in your browser."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "RPCEmu is built as WebAssembly, the fast code every modern browser runs. Nothing is installed on your computer."
            )}
          </p>
        </.section>
      </:emulator>
      <.section icon={:icon_browser} title={dgettext("riscos", "In a tab of its own")}>
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext(
            "riscos",
            "It opens in a new tab, so the chat stays fast while it runs. The first time, the tab reloads itself once, then RISC OS starts from its ROM and its disc."
          )}
        </p>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "riscos",
            "The first time, it downloads about 20 megabytes: the emulator, RISC OS and its disc."
          )}
        </p>
      </.section>
      <.section icon={:icon_rules} title={dgettext("riscos", "Free to use and share")}>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "riscos",
            "RISC OS 5 is open source, from RISC OS Open, and the emulator is free software. A few programs whose licence could not be shown were left off the disc. Every license, and the source code, is linked below."
          )}
        </p>
      </.section>
    </PcCatalog.safety>
    """
  end

  defp first_steps_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="riscos-page-first-steps">
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <.section icon={:icon_riscos} title={dgettext("riscos", "The icon bar")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "The strip along the bottom is the icon bar. Click HostFS to open the disc, and Apps for the programs built into RISC OS; double-click a program, whose name starts with !, to start it."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "A program starts as an icon on the icon bar: click that icon to open its window."
            )}
          </p>
        </.section>
        <.section icon={:icon_btn_keyboard} title={dgettext("riscos", "Mouse and keyboard")}>
          <ul class="space-y-retro-4 text-sm leading-relaxed">
            <li>
              {dgettext(
                "riscos",
                "The pointer follows your mouse. The left button selects; the middle button, the wheel, opens the menu of whatever is under the pointer; the right button adjusts."
              )}
            </li>
            <li>
              {dgettext("riscos", "The Risc PC uses an American keyboard, whatever yours is.")}
            </li>
            <li>
              <.keycap>F12</.keycap>
              {dgettext(
                "riscos",
                "opens the command line at the bottom of the screen; Return on an empty line goes back to the desktop."
              )}
            </li>
          </ul>
        </.section>
        <.section icon={:icon_warning} title={dgettext("riscos", "Closing a program")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "A window's close button is at its top left. A program keeps running on the icon bar: open its menu there and choose Quit. If the Risc PC gets stuck, Restart in its tab starts it again."
            )}
          </p>
        </.section>
        <.section icon={:icon_radio} title={dgettext("riscos", "On a phone")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "riscos",
              "On a phone the whole screen fits: tap to click, tap twice to open, drag to move a window, and hold a finger still to open a menu, as the middle button does. It is easiest with a mouse."
            )}
          </p>
        </.section>
      </div>
      <PcCatalog.help_section topics={~w(ui-riscos cmd-riscos keyboard-shortcuts)} />
    </div>
    """
  end
end
