defmodule RetroHexChatWeb.Components.UI.ProgramSheet do
  @moduledoc """
  The sheet of a program of the desktop (`RetroHexChatWeb.ProgramSheets`):
  what it is, with its picture; what else it does; its help — a tab each —
  and a footer with the way into the program. The chat opens it from the
  program's "?" (`ChatLive.Components.ProgramSheetWindow`) and the program's
  public page is it (`Site.Pages.ProgramPage`).

  Built from the PCs' sheet: the same head (`PcCatalog.intro_head/1`) and help
  (`PcCatalog.help_section/1`), the shared tabs and the landing screenshot.
  The tabs switch in the browser; every tab is in the first HTML.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Button
  import RetroHexChatWeb.Components.UI.ContextMenu, only: [context_menu_item: 1]
  import RetroHexChatWeb.Components.UI.Inset
  import RetroHexChatWeb.Components.UI.Landing.Screenshot
  import RetroHexChatWeb.Components.UI.Tabs

  alias RetroHexChatWeb.Components.UI.PcCatalog
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.ProgramSheets
  alias RetroHexChatWeb.PublicPages

  attr :program, :string, required: true, doc: "the program's desktop window id"

  @doc """
  A program's Help menu: About, which opens its sheet in the chat, and its
  help topic. Hex Paint's and ASCII Art's menu bars carry it.
  """
  @spec help_menu_items(map()) :: Phoenix.LiveView.Rendered.t()
  def help_menu_items(assigns) do
    assigns = assign(assigns, :sheet, ProgramSheets.get(assigns.program))

    ~H"""
    <.context_menu_item
      on_click={JS.push("open_program_sheet", value: %{program: @program})}
      testid={"#{@sheet.prefix}-menu-about"}
    >
      <:icon><Icons.icon_question class="h-[14px] w-[14px]" /></:icon>
      {dgettext("ui", "About %{program}", program: @sheet.name)}
    </.context_menu_item>
    <.context_menu_item
      on_click={JS.patch(PublicPages.help_topic_path(hd(@sheet.help)))}
      testid={"#{@sheet.prefix}-menu-help"}
    >
      <:icon><Icons.icon_notepad class="h-[14px] w-[14px]" /></:icon>
      {dgettext("ui", "Help Topics")}
    </.context_menu_item>
    """
  end

  attr :id, :string, required: true
  attr :sheet, :map, required: true, doc: "a `RetroHexChatWeb.ProgramSheets.sheet/0`"
  attr :open_path, :string, required: true, doc: "where Open leads a member"

  attr :sign_in_path, :string,
    default: nil,
    doc: "for a visitor: where Open leads instead — the sign-in window, naming the program"

  attr :heading, :string,
    default: "h2",
    doc: "the first tab's heading tag: `h1` where the sheet is the page"

  @spec program_sheet(map()) :: Phoenix.LiveView.Rendered.t()
  def program_sheet(assigns) do
    ~H"""
    <div class="flex min-h-0 flex-1 flex-col" data-testid={"#{@sheet.prefix}-sheet"}>
      <.tabs :let={builder} id={"#{@id}-tabs"} default="about" class="flex min-h-0 flex-1 flex-col">
        <.tabs_list wrap>
          <.tabs_trigger
            :for={{value, label, icon} <- sheet_tabs(@sheet)}
            builder={builder}
            value={value}
            data-testid={"#{@sheet.prefix}-tab-#{value}"}
          >
            <:icon>{apply(Icons, icon, [%{class: "h-4 w-4"}])}</:icon>
            {label}
          </.tabs_trigger>
        </.tabs_list>

        <div class="min-h-0 flex-1 overflow-y-auto p-retro-10">
          <.tabs_content builder={builder} value="about">
            <div class="flex flex-col gap-retro-10" data-testid={"#{@sheet.prefix}-about"}>
              <PcCatalog.intro_head
                icon={@sheet.icon}
                heading={@heading}
                heading_id={"#{@sheet.prefix}-heading"}
                title={@sheet.title}
              >
                {Enum.join(@sheet.paragraph, " ")}
              </PcCatalog.intro_head>
              <.inset tone="screen" class="p-1">
                <.screenshot
                  {@sheet.picture.shot}
                  alt={@sheet.picture.alt}
                  sizes="(min-width: 900px) 860px, 100vw"
                  main={@heading == "h1"}
                />
              </.inset>
            </div>
          </.tabs_content>
          <.tabs_content builder={builder} value={@sheet.pane.id}>
            <div class="flex flex-col gap-retro-10" data-testid={"#{@sheet.prefix}-pane"}>
              <p class="text-sm leading-relaxed">{Enum.join(@sheet.pane.paragraph, " ")}</p>
              <.inset tone="screen" class="p-1">
                <.screenshot
                  {@sheet.pane.picture.shot}
                  alt={@sheet.pane.picture.alt}
                  sizes="(min-width: 900px) 860px, 100vw"
                />
              </.inset>
            </div>
          </.tabs_content>
          <.tabs_content builder={builder} value="help">
            <PcCatalog.help_section topics={@sheet.help} />
          </.tabs_content>
        </div>
      </.tabs>

      <div class="dos-catalog__footer flex flex-wrap items-center gap-retro-8 p-retro-6">
        <.button
          patch={@sign_in_path || @open_path}
          class="font-bold"
          data-testid={"#{@sheet.prefix}-open"}
        >
          <:icon>{apply(Icons, @sheet.icon, [%{class: "h-4 w-4"}])}</:icon>
          {@sheet.open_label}
        </.button>
      </div>
    </div>
    """
  end

  defp sheet_tabs(sheet) do
    [
      {"about", sheet.name, sheet.icon},
      {sheet.pane.id, sheet.pane.label, sheet.pane.icon},
      {"help", dgettext("chat", "Help"), :icon_question}
    ]
  end
end
