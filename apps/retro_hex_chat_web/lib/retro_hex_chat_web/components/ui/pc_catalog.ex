defmodule RetroHexChatWeb.Components.UI.PcCatalog do
  @moduledoc """
  The window of a desktop PC (the DOS Prompt, ReactOS, KolibriOS, RISC OS, the Atari ST, DSL, the PDP-11): the PC's own intro
  tabs, then a tab per category of programs — cards like the arcade's, each
  opening its sheet in place, with a way back — and a footer with the button
  that opens it, called by the machine's name (`open_label/0`), what it runs
  on, its licences and its source. The PC itself opens in a tab of its own.
  "PC" is the code's word for any of them; a reader sees each one's name.

  What differs per PC comes in: the intro tabs as slots, and a content
  module (`DosCatalog`, `ReactosCatalog`, `KolibriosCatalog`,
  `RiscosCatalog`, `AtaristCatalog`, `DslCatalog`, `Pdp11Catalog`) that names, draws and describes the
  categories and says how a program is opened. The window's events and test
  ids carry the PC's `prefix` (`dos_show`, `reactos-card-…`), which is also
  how the visitor gate knows which PC an event belongs to.

  A content module may open a category's tab on a picture and a sentence
  (`category_feature/1`). The same window is a PC's public page
  (`Site.Pages.ProgramPage`): there, for a visitor, Open the PC leads to the sign-in
  window in the same tab (`sign_in_path`) instead of the PC's own tab.

  The words every PC shares (Licenses, Back to…) live in the
  `dos` gettext domain, where the first PC put them.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Button
  import RetroHexChatWeb.Components.UI.Keycap
  import RetroHexChatWeb.Components.UI.Tabs

  alias RetroHexChat.Chat.HelpTopics
  alias RetroHexChatWeb.Components.UI.GameSheet
  alias RetroHexChatWeb.Components.UI.Landing.GameCards
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.PublicPages

  @doc "What a PC's content module tells the shared window."
  @callback category_icon(atom()) :: atom()
  @callback category_name(atom()) :: String.t()
  @callback category_blurb(atom()) :: String.t()
  @callback how_to_open() :: String.t()

  @doc "The words on the button that opens the machine's own tab: it is called by its name."
  @callback open_label() :: String.t()

  @typedoc "A picture at the top of a category's tab, with the sentence it illustrates."
  @type feature :: %{shot: map(), text: String.t(), alt: String.t()}

  @doc "The picture a category's tab opens on, when the PC has one for it."
  @callback category_feature(atom()) :: feature() | nil

  @optional_callbacks category_feature: 1

  attr :id, :string, required: true
  attr :prefix, :string, required: true, doc: "the PC's name in events and test ids"
  attr :content, :atom, required: true, doc: "the PC's content module (this module's callbacks)"
  attr :icon, :atom, required: true, doc: "the PC's icon"
  attr :powered_by, :string, required: true, doc: "what the PC runs, as its credit says"
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :selected, :map, default: nil, doc: "the program whose sheet is open"
  attr :tab, :string, required: true, doc: "the tab shown first"
  attr :target, :any, required: true, doc: "where the window's events go"
  attr :open_path, :string, required: true

  attr :sign_in_path, :string,
    default: nil,
    doc: "for a visitor: where Open the PC leads instead — the sign-in window, in this tab"

  attr :licences_url, :string, required: true
  attr :source_url, :string, required: true

  slot :intro, doc: "the PC's own tabs, before the categories" do
    attr :value, :string, required: true
    attr :label, :string, required: true
    attr :icon, :atom, required: true
  end

  @spec pc_catalog(map()) :: Phoenix.LiveView.Rendered.t()
  def pc_catalog(assigns) do
    ~H"""
    <div
      class="dos-catalog flex min-h-0 flex-1 flex-col"
      data-testid={"#{@prefix}-catalog"}
    >
      <.tabs :let={builder} id={"#{@id}-tabs"} default={@tab} class="flex min-h-0 flex-1 flex-col">
        <.tabs_list wrap>
          <.tabs_trigger
            :for={{value, label, icon} <- tab_list(@intro, @categories, @content)}
            builder={builder}
            value={value}
            phx-click={JS.push("#{@prefix}_tab", value: %{tab: value}, target: @target)}
            data-testid={"#{@prefix}-tab-#{value}"}
          >
            <:icon>{apply(Icons, icon, [%{class: "h-4 w-4"}])}</:icon>
            {label}
          </.tabs_trigger>
        </.tabs_list>

        <div class="min-h-0 flex-1 overflow-y-auto p-retro-10">
          <.tabs_content :for={intro <- @intro} builder={builder} value={intro.value}>
            {render_slot(intro)}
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
              sign_in_path={@sign_in_path}
              prefix={@prefix}
              content={@content}
              icon={@icon}
            />
            <.category_page
              :if={!(@selected && @selected.category == category)}
              category={category}
              programs={programs}
              target={@target}
              prefix={@prefix}
              content={@content}
            />
          </.tabs_content>
        </div>
      </.tabs>

      <div class="dos-catalog__footer flex flex-wrap items-center gap-retro-8 p-retro-6">
        <.open_pc_button
          open_path={@open_path}
          label={@content.open_label()}
          sign_in_path={@sign_in_path}
          target={@target}
          prefix={@prefix}
          icon={@icon}
        />
        <span class="grow"></span>
        <p
          class="dos-catalog__credits flex flex-wrap items-center gap-retro-8 text-xs"
          data-testid={"#{@prefix}-credits"}
        >
          <span class="inline-flex items-center gap-retro-4">
            {apply(Icons, @icon, [%{class: "h-4 w-4"}])}powered by {@powered_by}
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

  attr :prefix, :string, required: true
  attr :content, :atom, required: true
  attr :categories, :list, required: true, doc: "`[{category, [program]}]`, in order"
  attr :heading, :string, default: "h3", doc: "each category's heading tag"

  @doc """
  Everything on a PC as a list, category by category: each program's name,
  its line and the command that starts it. The help shows this;
  the window shows the same programs as cards with full sheets.
  """
  @spec pc_catalog_list(map()) :: Phoenix.LiveView.Rendered.t()
  def pc_catalog_list(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid={"#{@prefix}-catalog-list"}>
      <section
        :for={{category, programs} <- @categories}
        data-testid={"#{@prefix}-list-#{category}"}
      >
        <.dynamic tag={@heading} class="mb-retro-4 flex items-center gap-retro-6 text-sm font-bold">
          {apply(Icons, @content.category_icon(category), [%{class: "h-5 w-5 flex-shrink-0"}])}
          {@content.category_name(category)}
        </.dynamic>
        <p class="mb-retro-4 text-xs">{@content.category_blurb(category)}</p>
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

  defp tab_list(intro, categories, content) do
    Enum.map(intro, &{&1.value, &1.label, &1.icon}) ++
      for {category, _programs} <- categories,
          do:
            {Atom.to_string(category), content.category_name(category),
             content.category_icon(category)}
  end

  attr :open_path, :string, required: true
  attr :sign_in_path, :string, default: nil
  attr :target, :any, required: true
  attr :prefix, :string, required: true
  attr :icon, :atom, required: true
  attr :label, :string, required: true

  # A visitor is asked for an account in the sign-in window, here, rather
  # than sent to the PC's tab to be asked there.
  defp open_pc_button(%{sign_in_path: path} = assigns) when is_binary(path) do
    ~H"""
    <.button patch={@sign_in_path} class="font-bold" data-testid={"#{@prefix}-open-pc"}>
      <:icon>{apply(Icons, @icon, [%{class: "h-4 w-4"}])}</:icon>
      {@label}
    </.button>
    """
  end

  defp open_pc_button(assigns) do
    ~H"""
    <.button
      href={@open_path}
      target="_blank"
      rel="noopener"
      phx-click={"#{@prefix}_open_pc"}
      phx-target={@target}
      class="font-bold"
      data-testid={"#{@prefix}-open-pc"}
    >
      <:icon>{apply(Icons, @icon, [%{class: "h-4 w-4"}])}</:icon>
      {@label}
    </.button>
    """
  end

  attr :icon, :atom, required: true, doc: "the PC's icon"
  attr :title, :string, required: true, doc: "what the PC is, in one line"

  attr :heading, :string,
    required: true,
    doc: "the title's tag: `h1` where the window is the PC's page, `h2` in the chat"

  attr :heading_id, :string, required: true, doc: "the `h1`'s id, on the page only"
  slot :inner_block, required: true, doc: "what the PC is and what it does, in a paragraph"

  @doc """
  The head of a PC's first tab: its icon, what it is and a paragraph on what
  it does — the page's own words (`/dos`, `/reactos`), so the window and the
  page never say two things.
  """
  @spec intro_head(map()) :: Phoenix.LiveView.Rendered.t()
  def intro_head(assigns) do
    ~H"""
    <div class="flex flex-wrap items-start gap-retro-12">
      {apply(Icons, @icon, [%{class: "h-12 w-12 flex-shrink-0"}])}
      <div class="min-w-[12rem] flex-1">
        <.dynamic
          tag={@heading}
          id={@heading == "h1" && @heading_id}
          class="text-lg font-bold leading-tight"
        >
          {@title}
        </.dynamic>
        <p class="text-sm">{render_slot(@inner_block)}</p>
      </div>
    </div>
    """
  end

  attr :topics, :list, required: true, doc: "help topic ids, in the order they are listed"

  @doc """
  The help topics about a PC, as links in the reader's language: the window's
  own way to the help, and the page's links into it.
  """
  @spec help_section(map()) :: Phoenix.LiveView.Rendered.t()
  def help_section(assigns) do
    assigns =
      assign(assigns, :links, for(id <- assigns.topics, do: {id, HelpTopics.get_topic(id)}))

    ~H"""
    <.section icon={:icon_question} title={dgettext("chat", "Help")}>
      <ul class="space-y-retro-2 text-sm" data-testid="pc-help">
        <li :for={{id, topic} <- @links}>
          <.link patch={PublicPages.help_topic_path(id)} class="underline">{topic.title}</.link>
        </li>
      </ul>
    </.section>
    """
  end

  attr :icon, :atom, required: true
  attr :title, :string, required: true
  attr :class, :string, default: nil
  slot :inner_block, required: true

  @doc "A titled group of the window's intro tabs, with its icon in the legend."
  @spec section(map()) :: Phoenix.LiveView.Rendered.t()
  def section(assigns) do
    ~H"""
    <fieldset class={["retro-fieldset min-w-0 p-retro-8", @class]}>
      <legend class="inline-flex items-center gap-retro-4 px-retro-4 text-xs font-bold">
        {apply(Icons, @icon, [%{class: "h-4 w-4"}])}{@title}
      </legend>
      {render_slot(@inner_block)}
    </fieldset>
    """
  end

  attr :prefix, :string, required: true
  slot :emulator, doc: "what simulates the PC, when it is not v86"
  slot :inner_block, doc: "the PC's own sections: how it loads, what licenses it"

  @doc """
  How a PC runs in the browser and why that is safe — what every PC shares
  (the emulator, the sandbox) — followed by the PC's own sections.
  """
  @spec safety(map()) :: Phoenix.LiveView.Rendered.t()
  def safety(assigns) do
    ~H"""
    <div
      class="grid grid-cols-1 items-start gap-retro-10 md:grid-cols-2"
      data-testid={"#{@prefix}-page-safety"}
    >
      {render_slot(@emulator)}
      <.section
        :if={@emulator == []}
        icon={:icon_cpu}
        title={dgettext("dos", "A whole PC, simulated")}
      >
        <p class="mb-retro-6 text-sm leading-relaxed">
          {dgettext(
            "dos",
            "The PC is simulated by v86, an emulator: its processor, memory, screen, keyboard and drives exist only in your browser."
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
          <li>{dgettext("dos", "It cannot see your files, your other tabs or your network.")}</li>
          <li>{dgettext("dos", "It has no internet connection of its own.")}</li>
          <li>{dgettext("dos", "Close its tab and everything in it is gone.")}</li>
        </ul>
      </.section>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :category, :atom, required: true
  attr :programs, :list, required: true
  attr :target, :any, required: true
  attr :prefix, :string, required: true
  attr :content, :atom, required: true

  defp category_page(assigns) do
    assigns = assign(assigns, :feature, category_feature(assigns.content, assigns.category))

    ~H"""
    <div class="flex flex-col gap-retro-10" data-testid={"#{@prefix}-category-#{@category}"}>
      <div class="flex items-center gap-retro-10">
        {apply(Icons, @content.category_icon(@category), [%{class: "h-8 w-8 flex-shrink-0"}])}
        <div>
          <h2 class="text-base font-bold leading-tight">{@content.category_name(@category)}</h2>
          <p class="text-xs">{@content.category_blurb(@category)}</p>
        </div>
      </div>
      <div
        :if={@feature}
        class="grid grid-cols-1 items-center gap-retro-10 md:grid-cols-2"
        data-testid={"#{@prefix}-feature-#{@category}"}
      >
        <img
          src={@feature.shot.src}
          srcset={@feature.shot.srcset}
          sizes="(min-width: 900px) 420px, 100vw"
          width={@feature.shot.width}
          height={@feature.shot.height}
          alt={@feature.alt}
          loading="lazy"
          decoding="async"
          class="dos-catalog__screen"
        />
        <p class="text-sm leading-relaxed">{@feature.text}</p>
      </div>
      <div class="desktop-launcher-cards">
        <GameCards.game_card
          :for={program <- @programs}
          game={program}
          click={"#{@prefix}_show"}
          value={program.id}
          target={@target}
          testid={"#{@prefix}-card-#{program.id}"}
        />
      </div>
    </div>
    """
  end

  attr :program, :map, required: true
  attr :target, :any, required: true
  attr :open_path, :string, required: true
  attr :sign_in_path, :string, default: nil
  attr :prefix, :string, required: true
  attr :content, :atom, required: true
  attr :icon, :atom, required: true

  defp program_sheet(assigns) do
    ~H"""
    <div class="flex flex-col gap-retro-8" data-testid={"#{@prefix}-sheet-#{@program.id}"}>
      <div>
        <.button
          variant="outline"
          phx-click={"#{@prefix}_back"}
          phx-target={@target}
          phx-mounted={JS.focus()}
          data-testid={"#{@prefix}-back"}
        >
          <:icon><Icons.icon_chevron_left class="h-4 w-4" /></:icon>
          {dgettext("dos", "Back to %{category}", category: @content.category_name(@program.category))}
        </.button>
      </div>
      <GameSheet.game_sheet game={@program}>
        <:actions>
          <.open_pc_button
            open_path={@open_path}
            label={@content.open_label()}
            sign_in_path={@sign_in_path}
            target={@target}
            prefix={@prefix}
            icon={@icon}
          />
        </:actions>
        <:how>
          <p class="mb-retro-6 text-sm">{@content.how_to_open()}</p>
          <div class="flex flex-col items-start gap-retro-4" data-testid={"#{@prefix}-command"}>
            <.keycap :for={line <- @program.open.lines}>{line}</.keycap>
          </div>
          <p :if={@program.open.note} class="mt-retro-6 text-sm">{@program.open.note}</p>
          <div
            :if={@program[:variants] not in [nil, []]}
            class="mt-retro-6"
            data-testid={"#{@prefix}-variants"}
          >
            <p class="mb-retro-4 text-sm">{dgettext("dos", "The other games of the series:")}</p>
            <ul class="flex flex-col gap-retro-4 text-sm">
              <li :for={variant <- @program.variants} class="flex items-center gap-retro-6">
                <.keycap>{variant.command}</.keycap>
                <span>{variant.name}</span>
              </li>
            </ul>
          </div>
          <p
            class="mt-retro-6 flex items-center gap-retro-6 text-sm"
            data-testid={"#{@prefix}-quit"}
          >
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

  defp category_feature(content, category) do
    if function_exported?(content, :category_feature, 1),
      do: content.category_feature(category)
  end
end
