defmodule RetroHexChatWeb.Components.UI.DosCatalog do
  @moduledoc """
  The DOS Prompt's window: what DOS and FreeDOS are, how the PC runs in the
  browser and why that is safe, the first steps at `C:\\>`, then a tab per
  category of programs — cards like the arcade's, each opening its sheet in
  place, with a way back. The PC itself opens in a tab of its own (the
  footer's Open the PC).

  The programs are `RetroHexChat.Dos.Catalog`'s; their pictures come from
  `make dos.shots`. Built from the shared tabs, the arcade's card and sheet,
  keycaps and fieldsets.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Keycap
  import RetroHexChatWeb.Components.UI.PcCatalog, only: [section: 1]

  alias RetroHexChatWeb.Components.UI.PcCatalog
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Site.Pages.Accessory

  @behaviour PcCatalog

  @category_icons %{
    action: :icon_dos_action,
    adventures: :icon_dos_adventures,
    puzzles: :icon_dos_puzzles,
    desktops: :icon_dos_desktops,
    editors: :icon_dos_editors,
    tools: :icon_dos_tools,
    programming: :icon_dos_code
  }

  @impl PcCatalog
  @doc "The icon a category and its programs are drawn with."
  @spec category_icon(atom()) :: atom()
  def category_icon(category), do: Map.fetch!(@category_icons, category)

  @impl PcCatalog
  @doc "A category's name, as its tab and heading read."
  @spec category_name(atom()) :: String.t()
  def category_name(:action), do: dpgettext("dos", "dos-category", "Action")
  def category_name(:adventures), do: dpgettext("dos", "dos-category", "Adventures")
  def category_name(:puzzles), do: dpgettext("dos", "dos-category", "Puzzles and Board Games")
  def category_name(:desktops), do: dpgettext("dos", "dos-category", "Desktops")
  def category_name(:editors), do: dpgettext("dos", "dos-category", "Editors")
  def category_name(:tools), do: dpgettext("dos", "dos-category", "Tools")
  def category_name(:programming), do: dpgettext("dos", "dos-category", "Programming")

  @impl PcCatalog
  @doc "What a category holds, in a sentence."
  @spec category_blurb(atom()) :: String.t()
  def category_blurb(:action),
    do: dgettext("dos", "Arcade and platform games: run, jump, shoot and dodge.")

  def category_blurb(:adventures),
    do:
      dgettext(
        "dos",
        "Text adventures, role-playing games and dungeons: explore, read and decide."
      )

  def category_blurb(:puzzles),
    do:
      dgettext(
        "dos",
        "Falling blocks, mines, chess and other board games: think before you move."
      )

  def category_blurb(:desktops),
    do: dgettext("dos", "Windows, icons and menus over the prompt, for the mouse and the arrows.")

  def category_blurb(:editors),
    do: dgettext("dos", "Programs to write and change text files, from the simplest to Vim.")

  def category_blurb(:tools),
    do: dgettext("dos", "Files, pictures, numbers and the machine itself.")

  def category_blurb(:programming),
    do: dgettext("dos", "Languages, compilers and assemblers: write a program and run it here.")

  @impl PcCatalog
  @doc "The pictures of `make tools.shots` that open the puzzles', programming and desktops' tabs."
  @spec category_feature(atom()) :: PcCatalog.feature() | nil
  def category_feature(:puzzles),
    do: %{
      shot: Accessory.shot("dos_games"),
      text:
        dgettext(
          "landing",
          "Free DOS games come on the PC: falling blocks, chess, mines, sudoku, roguelikes and more."
        ) <>
          " " <>
          dgettext("landing", "Type GAMES for the list, then the name of a game to start it."),
      alt: dgettext("landing", "A falling blocks game on the DOS Prompt, its menu in colour")
    }

  def category_feature(:programming),
    do: %{
      shot: Accessory.shot("dos_code"),
      text:
        dgettext(
          "landing",
          "Program the way people did on DOS: Free Pascal with its blue IDE, C with DJGPP, BASIC and assembly."
        ) <>
          " " <> dgettext("landing", "Write a program, compile it and run it, all inside the PC."),
      alt: dgettext("landing", "A Pascal program open in Free Pascal's IDE on the DOS Prompt")
    }

  def category_feature(:desktops),
    do: %{
      shot: Accessory.shot("dos_gem"),
      text:
        dgettext(
          "landing",
          "Type GEM to start OpenGEM, a desktop with windows, icons and a mouse from the days before Windows took over."
        ) <> " " <> dgettext("landing", "Type MENU for a menu of the programs on the PC."),
      alt: dgettext("landing", "The OpenGEM desktop on the DOS Prompt, its disks on the right")
    }

  def category_feature(_category), do: nil

  @impl PcCatalog
  @spec open_label() :: String.t()
  def open_label, do: dgettext("dos", "Open the PC")

  @impl PcCatalog
  @spec how_to_open() :: String.t()
  def how_to_open, do: dgettext("dos", "Open the PC, then type at C:\\>:")

  attr :id, :string, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :screen, :map, required: true, doc: "the PC's screen: src, width, height"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true
  attr :sign_in_path, :string, default: nil, doc: "for a visitor: where Open the PC leads"
  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  attr :heading, :string,
    default: "h2",
    doc: "the FreeDOS tab's heading tag: `h1` where the window is the page (`/dos`)"

  @spec dos_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def dos_catalog(assigns) do
    ~H"""
    <PcCatalog.pc_catalog
      id={@id}
      prefix="dos"
      content={__MODULE__}
      icon={:icon_dos}
      powered_by="FreeDOS"
      categories={@categories}
      selected={@selected}
      tab={@tab}
      target={@target}
      open_path={@open_path}
      sign_in_path={@sign_in_path}
      licences_url={@licences_url}
      source_url={@source_url}
    >
      <:intro value="freedos" label="FreeDOS" icon={:icon_dos}>
        <.freedos_page screen={@screen} heading={@heading} />
      </:intro>
      <:intro value="safety" label={dgettext("dos", "How it works")} icon={:icon_shield}>
        <.dos_safety />
      </:intro>
      <:intro
        value="first-steps"
        label={dpgettext("dos", "dos-tab", "First steps")}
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
  its line and the command that starts it. The help shows this; the window —
  in the chat and as the page `/dos` — shows the same programs as cards with
  full sheets.
  """
  @spec dos_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def dos_catalog_list(assigns) do
    ~H"""
    <PcCatalog.pc_catalog_list
      prefix="dos"
      content={__MODULE__}
      categories={@categories}
      heading={@heading}
    />
    """
  end

  attr :screen, :map, required: true
  attr :heading, :string, required: true

  defp freedos_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="dos-page-freedos">
      <PcCatalog.intro_head
        icon={:icon_dos}
        heading={@heading}
        heading_id="dos-heading"
        title={dgettext("landing", "DOS online: a FreeDOS PC in your browser")}
      >
        {dgettext(
          "landing",
          "The DOS Prompt is a PC that boots FreeDOS, a free DOS, in a tab of your browser, opened from the chat's desktop."
        )}
        {dgettext(
          "landing",
          "Type DIR at the C:\\> prompt, play DOS games, open the OpenGEM desktop or write a program in Free Pascal, C or BASIC."
        )}
        {dgettext(
          "landing",
          "Nothing is installed and nothing is saved: every time it is opened, the PC starts afresh."
        )}
      </PcCatalog.intro_head>
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <img
          src={@screen.src}
          width={@screen.width}
          height={@screen.height}
          alt={dgettext("dos", "The PC at the C:\\> prompt, under its banner")}
          class="dos-catalog__screen"
          data-testid="dos-sheet-screen"
          fetchpriority={@heading == "h1" && "high"}
        />
        <.section icon={:icon_clock} title={dgettext("dos", "What was DOS?")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "dos",
              "Before Windows, a PC started into DOS: a black screen with a line of text where you typed commands."
            )}
          </p>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "dos",
              "There were no windows and often no mouse. You started a program by typing its name, and it took the whole screen until you left it."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "dos",
              "Games, word processors and the first programming languages people learned all ran this way, through the 1980s and 1990s."
            )}
          </p>
        </.section>
      </div>
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <.section icon={:icon_hex_stone} title={dgettext("dos", "What is FreeDOS?")}>
          <p class="mb-retro-6 text-sm leading-relaxed">
            {dgettext(
              "dos",
              "FreeDOS is a free DOS that runs the programs made for MS-DOS. Jim Hall started it in 1994, when DOS was about to be replaced."
            )}
          </p>
          <p class="text-sm leading-relaxed">
            {dgettext(
              "dos",
              "It is free software, written and kept up to date by volunteers ever since. Most programs on this PC are free software too, and the classic games are freeware or shareware their owners let anyone share."
            )}
          </p>
        </.section>
        <.section icon={:icon_dos_games} title={dgettext("dos", "What is on this PC?")}>
          <ul class="space-y-retro-4 text-sm">
            <li
              :for={category <- RetroHexChat.Dos.Catalog.categories()}
              class="flex items-start gap-retro-6"
            >
              {apply(Icons, category_icon(category), [%{class: "h-4 w-4 flex-shrink-0"}])}
              <span><b>{category_name(category)}</b> — {category_blurb(category)}</span>
            </li>
          </ul>
        </.section>
      </div>
    </div>
    """
  end

  @doc "How the PC runs in the browser and why that is safe: the window's tab and the public page."
  @spec dos_safety(map()) :: Phoenix.LiveView.Rendered.t()
  def dos_safety(assigns) do
    ~H"""
    <PcCatalog.safety prefix="dos">
      <.section icon={:icon_browser} title={dgettext("dos", "In a tab of its own")}>
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext("dos", "The PC opens in a new tab, so the chat stays fast while it runs.")}
        </p>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "dos",
            "The first time, it downloads a little over a megabyte to start. Each program downloads the first time you use it."
          )}
        </p>
      </.section>
      <.section icon={:icon_rules} title={dgettext("dos", "Free to use and share")}>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "dos",
            "FreeDOS, v86 and most programs here are free software; the classic games are shared at no charge with their owners' leave. Every license, and the source code where there is one, is linked below."
          )}
        </p>
      </.section>
    </PcCatalog.safety>
    """
  end

  defp first_steps_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="dos-page-first-steps">
      <.section icon={:icon_terminal} title={dgettext("dos", "The prompt")}>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "dos",
            "C:\\> means the PC is waiting for you, on drive C:. Type a command and press Enter."
          )}
        </p>
      </.section>
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <.section icon={:icon_dos_code} title={dgettext("dos", "Commands to start with")}>
          <table class="w-full text-xs leading-snug">
            <tbody>
              <tr :for={{command, what} <- first_commands()}>
                <td class="whitespace-nowrap py-retro-2 pr-retro-6 align-top">
                  <.keycap>{command}</.keycap>
                </td>
                <td class="py-retro-2 align-top">{what}</td>
              </tr>
            </tbody>
          </table>
        </.section>
        <div class="flex flex-col gap-retro-10">
          <.section icon={:icon_btn_keyboard} title={dgettext("dos", "The keyboard")}>
            <p class="mb-retro-6 text-sm leading-relaxed">
              {dgettext("dos", "The PC uses an American keyboard, whatever yours is.")}
            </p>
            <ul class="space-y-retro-2 text-xs">
              <li>
                <.keycap>\</.keycap>
                {dgettext("dos", "the key above Enter")}
              </li>
              <li>
                <.keycap>:</.keycap>
                {dgettext("dos", "Shift with the key right of L")}
              </li>
              <li>
                <.keycap>*</.keycap>
                {dgettext("dos", "Shift with 8")}
              </li>
            </ul>
          </.section>
          <.section icon={:icon_warning} title={dgettext("dos", "Leaving a program")}>
            <p class="text-sm leading-relaxed">
              {dgettext(
                "dos",
                "Each program has its own way out, and every sheet here says which. Most use Esc, Q, F10 or Alt+X. If one is stuck, press Restart in the PC's tab."
              )}
            </p>
          </.section>
        </div>
      </div>
      <PcCatalog.help_section topics={~w(ui-dos-prompt cmd-dos keyboard-shortcuts)} />
    </div>
    """
  end

  defp first_commands do
    [
      {"DIR", dgettext("dos", "List the files and folders here")},
      {"CD GAMES", dgettext("dos", "Go into a folder")},
      {"CD ..", dgettext("dos", "Go back up one folder")},
      {"CLS", dgettext("dos", "Clear the screen")},
      {"TYPE README.TXT", dgettext("dos", "Show a text file")},
      {"HELP", dgettext("dos", "FreeDOS's help about its commands")},
      {"GAMES", dgettext("dos", "The list of games")},
      {"MENU", dgettext("dos", "A menu of the programs")},
      {"GEM", dgettext("dos", "The OpenGEM desktop")}
    ]
  end
end
