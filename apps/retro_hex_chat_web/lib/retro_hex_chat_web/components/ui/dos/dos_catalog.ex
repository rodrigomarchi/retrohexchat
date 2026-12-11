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

  import RetroHexChatWeb.Components.UI.Button
  import RetroHexChatWeb.Components.UI.Keycap
  import RetroHexChatWeb.Components.UI.Tabs

  alias RetroHexChatWeb.Components.UI.GameSheet
  alias RetroHexChatWeb.Components.UI.Landing.GameCards
  alias RetroHexChatWeb.Icons

  @category_icons %{
    action: :icon_dos_action,
    adventures: :icon_dos_adventures,
    puzzles: :icon_dos_puzzles,
    desktops: :icon_dos_desktops,
    editors: :icon_dos_editors,
    tools: :icon_dos_tools,
    programming: :icon_dos_code
  }

  @doc "The icon a category and its programs are drawn with."
  @spec category_icon(atom()) :: atom()
  def category_icon(category), do: Map.fetch!(@category_icons, category)

  @doc "A category's name, as its tab and heading read."
  @spec category_name(atom()) :: String.t()
  def category_name(:action), do: dpgettext("dos", "dos-category", "Action")
  def category_name(:adventures), do: dpgettext("dos", "dos-category", "Adventures")
  def category_name(:puzzles), do: dpgettext("dos", "dos-category", "Puzzles and Board Games")
  def category_name(:desktops), do: dpgettext("dos", "dos-category", "Desktops")
  def category_name(:editors), do: dpgettext("dos", "dos-category", "Editors")
  def category_name(:tools), do: dpgettext("dos", "dos-category", "Tools")
  def category_name(:programming), do: dpgettext("dos", "dos-category", "Programming")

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

  attr :id, :string, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :screen, :map, required: true, doc: "the PC's screen: src, width, height"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true
  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  @spec dos_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def dos_catalog(assigns) do
    ~H"""
    <div class="dos-catalog flex min-h-0 flex-1 flex-col" data-testid="dos-catalog">
      <.tabs :let={builder} id={"#{@id}-tabs"} default={@tab} class="flex min-h-0 flex-1 flex-col">
        <.tabs_list wrap>
          <.tabs_trigger
            :for={{value, label, icon} <- tab_list(@categories)}
            builder={builder}
            value={value}
            phx-click={JS.push("dos_tab", value: %{tab: value}, target: @target)}
            data-testid={"dos-tab-#{value}"}
          >
            <:icon>{apply(Icons, icon, [%{class: "h-4 w-4"}])}</:icon>
            {label}
          </.tabs_trigger>
        </.tabs_list>

        <div class="min-h-0 flex-1 overflow-y-auto p-retro-10">
          <.tabs_content builder={builder} value="freedos">
            <.freedos_page screen={@screen} />
          </.tabs_content>
          <.tabs_content builder={builder} value="safety">
            <.dos_safety />
          </.tabs_content>
          <.tabs_content builder={builder} value="first-steps">
            <.first_steps_page />
          </.tabs_content>
          <.tabs_content
            :for={{category, programs} <- @categories}
            builder={builder}
            value={Atom.to_string(category)}
          >
            <.program_sheet
              :if={@selected && @selected.category == category}
              program={@selected}
              target={@target}
              open_path={@open_path}
            />
            <.category_page
              :if={!(@selected && @selected.category == category)}
              category={category}
              programs={programs}
              target={@target}
            />
          </.tabs_content>
        </div>
      </.tabs>

      <div class="dos-catalog__footer flex flex-wrap items-center gap-retro-8 p-retro-6">
        <.open_pc_button open_path={@open_path} target={@target} />
        <span class="grow"></span>
        <p
          class="dos-catalog__credits flex flex-wrap items-center gap-retro-8 text-xs"
          data-testid="dos-credits"
        >
          <span class="inline-flex items-center gap-retro-4">
            <Icons.icon_dos class="h-4 w-4" />powered by FreeDOS
          </span>
          <a
            href={@licences_url}
            target="_blank"
            rel="noopener"
            class="inline-flex items-center gap-retro-4 underline"
          >
            <Icons.icon_rules class="h-4 w-4" />{dgettext("dos", "Licenses")}
          </a>
          <a
            href={@source_url}
            target="_blank"
            rel="noopener"
            class="inline-flex items-center gap-retro-4 underline"
          >
            <Icons.icon_dos_code class="h-4 w-4" />{dgettext("dos", "Source code")}
          </a>
        </p>
      </div>
    </div>
    """
  end

  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :heading, :string, default: "h3", doc: "each category's heading tag"

  @doc """
  Everything on the PC as a list, category by category: each program's name,
  its line and the command that starts it. The public page and the help show
  this; the window shows the same programs as cards with full sheets.
  """
  @spec dos_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def dos_catalog_list(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="dos-catalog-list">
      <section :for={{category, programs} <- @categories} data-testid={"dos-list-#{category}"}>
        <.dynamic tag={@heading} class="mb-retro-4 flex items-center gap-retro-6 text-sm font-bold">
          {apply(Icons, category_icon(category), [%{class: "h-5 w-5 flex-shrink-0"}])}
          {category_name(category)}
        </.dynamic>
        <p class="mb-retro-4 text-xs">{category_blurb(category)}</p>
        <ul class="space-y-retro-2 text-sm">
          <li :for={program <- programs} class="flex flex-wrap items-baseline gap-x-retro-6">
            <b>{program.name}</b>
            <span>— {program.tagline}</span>
            <.keycap>{program.command}</.keycap>
          </li>
        </ul>
      </section>
    </div>
    """
  end

  defp tab_list(categories) do
    [
      {"freedos", "FreeDOS", :icon_dos},
      {"safety", dgettext("dos", "How it works"), :icon_shield},
      {"first-steps", dpgettext("dos", "dos-tab", "First steps"), :icon_lightbulb}
    ] ++
      for {category, _programs} <- categories,
          do: {Atom.to_string(category), category_name(category), category_icon(category)}
  end

  attr :open_path, :string, required: true
  attr :target, :any, required: true
  attr :label, :string, default: nil

  defp open_pc_button(assigns) do
    ~H"""
    <.button
      href={@open_path}
      target="_blank"
      rel="noopener"
      phx-click="dos_open_pc"
      phx-target={@target}
      class="font-bold"
      data-testid="dos-open-pc"
    >
      <:icon><Icons.icon_dos class="h-4 w-4" /></:icon>
      {@label || dgettext("dos", "Open the PC")}
    </.button>
    """
  end

  attr :icon, :atom, required: true
  attr :title, :string, required: true
  attr :class, :string, default: nil
  slot :inner_block, required: true

  defp section(assigns) do
    ~H"""
    <fieldset class={["retro-fieldset min-w-0 p-retro-8", @class]}>
      <legend class="inline-flex items-center gap-retro-4 px-retro-4 text-xs font-bold">
        {apply(Icons, @icon, [%{class: "h-4 w-4"}])}{@title}
      </legend>
      {render_slot(@inner_block)}
    </fieldset>
    """
  end

  attr :screen, :map, required: true

  defp freedos_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid="dos-page-freedos">
      <div class="flex flex-wrap items-center gap-retro-12">
        <Icons.icon_dos class="h-12 w-12 flex-shrink-0" />
        <div class="min-w-[12rem] flex-1">
          <h2 class="text-lg font-bold leading-tight">
            {dgettext("dos", "A real DOS PC, in your browser")}
          </h2>
          <p class="text-sm">
            {dgettext(
              "dos",
              "FreeDOS 1.4, with games, desktops, editors, tools and programming languages."
            )}
          </p>
        </div>
      </div>
      <div class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2">
        <img
          src={@screen.src}
          width={@screen.width}
          height={@screen.height}
          alt={dgettext("dos", "The PC at the C:\\> prompt, under its banner")}
          class="dos-catalog__screen"
          data-testid="dos-sheet-screen"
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
    <div
      class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2"
      data-testid="dos-page-safety"
    >
      <.section icon={:icon_cpu} title={dgettext("dos", "A whole PC, simulated")}>
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext(
            "dos",
            "The PC is simulated by v86, an emulator: its processor, memory, screen, keyboard and hard disk exist only in your browser."
          )}
        </p>
        <p class="text-sm leading-relaxed">
          {dgettext(
            "dos",
            "v86 is built as WebAssembly, the fast code every modern browser runs. Nothing is installed on your computer."
          )}
        </p>
      </.section>
      <.section icon={:icon_shield} title={dgettext("dos", "Why it is safe")}>
        <ul class="list-disc space-y-retro-4 pl-retro-16 text-sm leading-relaxed">
          <li>{dgettext("dos", "It runs inside the browser's sandbox, like any web page.")}</li>
          <li>{dgettext("dos", "The PC cannot see your files, your other tabs or your network.")}</li>
          <li>{dgettext("dos", "It has no internet connection of its own.")}</li>
          <li>{dgettext("dos", "Close its tab and everything in it is gone.")}</li>
        </ul>
      </.section>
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
    </div>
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

  attr :category, :atom, required: true
  attr :programs, :list, required: true
  attr :target, :any, required: true

  defp category_page(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid={"dos-category-#{@category}"}>
      <div class="flex items-center gap-retro-10">
        {apply(Icons, category_icon(@category), [%{class: "h-8 w-8 flex-shrink-0"}])}
        <div>
          <h2 class="text-base font-bold leading-tight">{category_name(@category)}</h2>
          <p class="text-xs">{category_blurb(@category)}</p>
        </div>
      </div>
      <div class="desktop-launcher-cards">
        <GameCards.game_card
          :for={program <- @programs}
          game={program}
          click="dos_show"
          value={program.id}
          target={@target}
          testid={"dos-card-#{program.id}"}
        />
      </div>
    </div>
    """
  end

  attr :program, :map, required: true
  attr :target, :any, required: true
  attr :open_path, :string, required: true

  defp program_sheet(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-8" data-testid={"dos-sheet-#{@program.id}"}>
      <div>
        <.button variant="outline" phx-click="dos_back" phx-target={@target} data-testid="dos-back">
          <:icon><Icons.icon_chevron_left class="h-4 w-4" /></:icon>
          {dgettext("dos", "Back to %{category}", category: category_name(@program.category))}
        </.button>
      </div>
      <GameSheet.game_sheet game={@program}>
        <:actions>
          <.open_pc_button open_path={@open_path} target={@target} />
        </:actions>
        <:how>
          <p class="mb-retro-6 text-sm">{dgettext("dos", "Open the PC, then type at C:\\>:")}</p>
          <div class="flex flex-col items-start gap-retro-4" data-testid="dos-command">
            <.keycap :for={line <- @program.open.lines}>{line}</.keycap>
          </div>
          <p :if={@program.open.note} class="mt-retro-6 text-sm">{@program.open.note}</p>
          <div
            :if={@program[:variants] not in [nil, []]}
            class="mt-retro-6"
            data-testid="dos-variants"
          >
            <p class="mb-retro-4 text-sm">{dgettext("dos", "The other games of the series:")}</p>
            <ul class="flex flex-col gap-retro-4 text-sm">
              <li :for={variant <- @program.variants} class="flex items-center gap-retro-6">
                <.keycap>{variant.command}</.keycap>
                <span>{variant.name}</span>
              </li>
            </ul>
          </div>
          <p class="mt-retro-6 flex items-center gap-retro-6 text-sm" data-testid="dos-quit">
            <Icons.icon_warning class="h-4 w-4 flex-shrink-0" />
            <span :if={@program.quit.key}>
              {dgettext("dos", "To leave it:")}
              <.keycap>{@program.quit.key}</.keycap>
              {@program.quit.action}
            </span>
            <span :if={!@program.quit.key}>{@program.quit.action}</span>
          </p>
        </:how>
      </GameSheet.game_sheet>
    </div>
    """
  end
end
