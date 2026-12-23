defmodule RetroHexChatWeb.Components.UI.Pdp11Catalog do
  @moduledoc """
  The PDP-11's window: what it is, how the PDP-11 runs in the
  browser and why that is safe, the first steps on its desktop, then a tab
  per category of programs, each card opening its sheet in place — the shared
  PC window (`PcCatalog`) with the PDP-11's own tabs and words.

  The programs are `RetroHexChat.Pdp11.Catalog`'s; their pictures come
  from `make pdp11.shots`.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.PcCatalog, only: [section: 1]

  alias RetroHexChatWeb.Components.UI.PcCatalog
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Site.Pages.Accessory

  @behaviour PcCatalog

  @category_icons %{
    games: :icon_pdp11_games,
    tools: :icon_pdp11_tools
  }

  @impl PcCatalog
  @doc "The icon a category and its programs are drawn with."
  @spec category_icon(atom()) :: atom()
  def category_icon(category), do: Map.fetch!(@category_icons, category)

  @impl PcCatalog
  @doc "A category's name, as its tab and heading read."
  @spec category_name(atom()) :: String.t()
  def category_name(:games), do: dpgettext("pdp11", "pdp11-category", "Games")
  def category_name(:tools), do: dpgettext("pdp11", "pdp11-category", "Tools")

  @impl PcCatalog
  @doc "What a category holds, in a sentence."
  @spec category_blurb(atom()) :: String.t()
  def category_blurb(:games),
    do:
      dgettext(
        "pdp11",
        "Adventure, Zork, Star Trek, Robots, Hunt the Wumpus and more, as Unix played them."
      )

  def category_blurb(:tools),
    do: dgettext("pdp11", "The C compiler, vi, ed, bc, the manual and Unix's own source code.")

  @impl PcCatalog
  @doc "The pictures of `make tools.shots` that open the tabs of the categories they show."
  @spec category_feature(atom()) :: PcCatalog.feature() | nil
  def category_feature(:games),
    do: %{
      shot: Accessory.shot("pdp11_games"),
      text:
        dgettext(
          "landing",
          "Adventure and Zork, the first text adventures; Star Trek, Robots, Worm and Hunt the Wumpus; card games, quizzes and Fortune."
        ),
      alt: dgettext("landing", "Robots on 2.11BSD, on the PDP-11's console")
    }

  def category_feature(:tools),
    do: %{
      shot: Accessory.shot("pdp11_tools"),
      text:
        dgettext(
          "landing",
          "The C compiler, vi and ed, bc and cal, the manual, and the source code of Unix itself, as Ken Thompson and Dennis Ritchie wrote it."
        ),
      alt: dgettext("landing", "Hello world compiled in C on 2.11BSD")
    }

  def category_feature(_category), do: nil

  @impl PcCatalog
  @spec open_label() :: String.t()
  def open_label, do: dgettext("pdp11", "Open the PDP-11")

  @impl PcCatalog
  @spec how_to_open() :: String.t()
  def how_to_open, do: dgettext("pdp11", "Open the PDP-11, then:")

  attr :id, :string, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :screen, :map, required: true, doc: "the PDP-11's screen: src, width, height"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true
  attr :sign_in_path, :string, default: nil, doc: "for a visitor: where Open the PDP-11 leads"
  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  attr :heading, :string,
    default: "h2",
    doc: "the first tab's heading tag: `h1` where the window is the page"

  @spec pdp11_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def pdp11_catalog(assigns) do
    ~H"""
    <PcCatalog.pc_catalog
      id={@id}
      prefix="pdp11"
      content={__MODULE__}
      icon={:icon_pdp11}
      powered_by="Unix"
      categories={@categories}
      selected={@selected}
      tab={@tab}
      target={@target}
      open_path={@open_path}
      sign_in_path={@sign_in_path}
      licences_url={@licences_url}
      source_url={@source_url}
    >
      <:intro value="pdp11" label="PDP-11" icon={:icon_pdp11}>
        <.pdp11_page screen={@screen} heading={@heading} />
      </:intro>
      <:intro value="safety" label={dgettext("pdp11", "How it works")} icon={:icon_shield}>
        <.pdp11_safety />
      </:intro>
      <:intro
        value="first-steps"
        label={dpgettext("pdp11", "pdp11-tab", "First steps")}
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
  Everything on the PDP-11 as a list, category by category: each program's name,
  its line and its RUN path. The help shows this; the
  window shows the same programs as cards with full sheets.
  """
  @spec pdp11_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def pdp11_catalog_list(assigns) do
    ~H"""
    <PcCatalog.pc_catalog_list
      prefix="pdp11"
      content={__MODULE__}
      categories={@categories}
      heading={@heading}
    />
    """
  end

  attr :screen, :map, required: true
  attr :heading, :string, required: true

  defp pdp11_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="pdp11-page-pdp11">
      <PcCatalog.intro_head
        icon={:icon_pdp11}
        heading={@heading}
        heading_id="pdp11-heading"
        title={dgettext("landing", "PDP-11 online: Unix V5 and 2.11BSD in your browser")}
      >
        {dgettext(
          "landing",
          "The PDP-11 is the minicomputer Unix grew up on; here a PDP-11/70 boots Unix V5 from 1974 or 2.11BSD in a tab of your browser, opened from the chat's desktop."
        )}
        {dgettext(
          "landing",
          "Explore Colossal Cave in Adventure, the great underground empire in Zork, compile Hello world in C, or read Unix's own source code from 1974."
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
          alt={dgettext("pdp11", "The PDP-11's console, logged in as root on 2.11BSD")}
          class="dos-catalog__screen"
          data-testid="pdp11-sheet-screen"
          fetchpriority={@heading == "h1" && "high"}
        />
        <.section icon={:icon_hex_stone} title={dgettext("pdp11", "What is the PDP-11?")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "pdp11",
              "The PDP-11 was Digital Equipment Corporation's minicomputer of the 1970s, the size of a wardrobe. Ken Thompson and Dennis Ritchie moved Unix to it at Bell Labs, and rewrote Unix in their new language, C."
            )}
          </p>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "pdp11",
              "This one runs two systems: Unix V5, the Fifth Edition from 1974, and 2.11BSD, Berkeley's Unix for the PDP-11, with vi, the C compiler and dozens of games."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "pdp11",
              "There are no windows and no mouse: you type commands at the # prompt, as people did at a terminal."
            )}
          </p>
        </.section>
      </div>
      <.section icon={:icon_pdp11_games} title={dgettext("pdp11", "What is on the PDP-11?")}>
        <ul class="space-y-retro-4 text-sm">
          <li
            :for={category <- RetroHexChat.Pdp11.Catalog.categories()}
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

  @doc "How the PDP-11 runs in the browser and why that is safe: the window's tab and the public page."
  @spec pdp11_safety(map()) :: Phoenix.LiveView.Rendered.t()
  def pdp11_safety(assigns) do
    ~H"""
    <PcCatalog.safety prefix="pdp11">
      <:emulator>
        <.section icon={:icon_cpu} title={dgettext("pdp11", "A whole computer, simulated")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "pdp11",
              "The PDP-11/70 is simulated by Paul Nankervis's emulator: its processor, memory, disks and console exist only in your browser."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "pdp11",
              "The emulator is written in JavaScript, which every modern browser runs. Nothing is installed on your computer."
            )}
          </p>
        </.section>
      </:emulator>
      <.section icon={:icon_browser} title={dgettext("pdp11", "In a tab of its own")}>
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext(
            "pdp11",
            "It opens in a new tab, so the chat stays fast while it runs. It boots the system you pick, shows its boot messages and logs you in as root: about half a minute for 2.11BSD, a few seconds for Unix V5."
          )}
        </p>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "pdp11",
            "The emulator is about 100 KB; the disk is read as it is needed: about 6 MB until 2.11BSD's prompt, under 1 MB for Unix V5."
          )}
        </p>
      </.section>
      <.section icon={:icon_rules} title={dgettext("pdp11", "Free to use and share")}>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "pdp11",
            "Unix V5 and the Bell Labs code in 2.11BSD were freed by Caldera's licence of 2002, and Berkeley's code is under the BSD licence. The emulator's author lets anyone use it freely. Every license is linked below."
          )}
        </p>
      </.section>
    </PcCatalog.safety>
    """
  end

  defp first_steps_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="pdp11-page-first-steps">
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <.section icon={:icon_pdp11} title={dgettext("pdp11", "The System list")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "pdp11",
              "At the top of the PDP-11's tab, the System list picks Unix V5 or 2.11BSD: the PDP-11 boots it again and logs you in as root."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "pdp11",
              "Every sheet here says which system its program is on and the command that starts it."
            )}
          </p>
        </.section>
        <.section icon={:icon_btn_keyboard} title={dgettext("pdp11", "Typing commands")}>
          <ul class="space-y-retro-4 text-sm leading-relaxed">
            <li>
              {dgettext(
                "pdp11",
                "Click the console and type: a command, then Enter. ls lists files, cd moves between folders."
              )}
            </li>
            <li>
              {dgettext("pdp11", "Unix wants small letters: LS is not ls.")}
            </li>
            <li>
              {dgettext(
                "pdp11",
                "On Unix V5, # rubs out the last letter typed and @ the whole line: its Backspace stops programs."
              )}
            </li>
            <li>
              {dgettext(
                "pdp11",
                "The buttons under the console send keys a phone has not got: ^C (Ctrl+C), ESC and the others."
              )}
            </li>
          </ul>
        </.section>
        <.section icon={:icon_warning} title={dgettext("pdp11", "Stopping a program")}>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "pdp11",
              "On 2.11BSD, Ctrl+C stops most programs; on Unix V5 it is the Backspace key, which sends DEL. Every sheet gives its program's own way out. If the PDP-11 gets stuck, Restart boots it again."
            )}
          </p>
        </.section>
      </div>
      <PcCatalog.help_section topics={~w(ui-pdp11 cmd-pdp11 keyboard-shortcuts)} />
    </div>
    """
  end
end
