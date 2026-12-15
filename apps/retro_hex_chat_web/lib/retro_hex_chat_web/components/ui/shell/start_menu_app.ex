defmodule RetroHexChatWeb.Components.UI.StartMenuApp do
  @moduledoc """
  The Start menu — the same one on every screen the app has.

  Landing, Connect, Chat, Help and the showcase all render this component and get
  the same user-facing list of entries. What changes between them is which
  entries are live: a visitor on the landing page can open Start ▸ Tools and read
  "Address Book", "Notify List", "Ignore List" grayed out, because those are real
  parts of the app they have not connected to yet. The exception is privileged
  server operation: Admin and System are visible only inside the chat for admins.

  `screen` is the only capability input a caller needs; the table below it is the
  single place that decides what each screen can reach, which is what makes the
  symmetry testable rather than a convention four call sites have to remember.

  ## Structure

  The desktop menu cannot scroll — `overflow` would make it a clipping context
  and swallow the flyouts, which escape to the right — so the root list has to
  fit on screen at any height. Root rows are groups:

      View ▸ Tools ▸ Automation ▸ P2P ▸ Games ▸ Account ▸ [Admin ▸ System ▸]
      Windows ▸ Navigate ▸ Language ▸
      Help ▸
      Disconnect

  A group may hold groups of its own — Games ▸ Arcade ▸ First-Person Shooters ▸
  is the one that does, because a catalogue of games is folders of folders on
  the desktop too. The `WindowManagerHook` keeps a group's ancestors open when
  it opens one, flying each level out beside the last on a desktop and
  drilling one level at a time on a phone. Depth is not a way to make room,
  though: Language is a root group, and Settings was folded back into Tools,
  because a row a reader must hunt for under another is a row they do not
  find.

  This menu is a superset of every non-privileged menu bar the app renders — the
  chat's `MenuBarApp`, the help viewer's `HelpMenuBar` and the landing shell's
  own strip. An item that exists in any of them exists here, on every screen,
  gray where it has nothing to act on. Admin/System are scoped to chat admins
  instead of being advertised on public or non-admin desktops.

  Pure presentation: primitives and semantic event names only (no `Session`, no
  domain calls), like `MenuBarApp`.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Desktop

  alias RetroHexChatWeb.ChatLive.WindowRegistry
  alias RetroHexChatWeb.Components.UI.AppGroups
  alias RetroHexChatWeb.Components.UI.DesktopLaunchers
  alias RetroHexChatWeb.Components.UI.LanguageMenu
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.PublicPages
  alias RetroHexChatWeb.ShowcaseCatalog

  @screens [:chat, :showcase]

  # The screens that switch locale through the app's redirect endpoint rather
  # than through a localized public URL.

  attr :id, :string, default: "start-menu"

  attr :screen, :atom,
    required: true,
    values: @screens,
    doc: "which desktop this menu sits on — decides what is reachable"

  attr :is_admin, :boolean, default: false

  attr :windows, :list,
    default: [],
    doc: "%{id, label, icon_fn} windows of THIS desktop, listed under Windows"

  attr :current_path, :string,
    default: nil,
    doc: "path the public locale links rewrite — public screens only"

  attr :language_return_to, :string,
    default: nil,
    doc: "where the app's locale redirect lands; defaults to this screen's own path"

  attr :on_action, :any, default: "toolbar_action"

  attr :help_open, :boolean,
    default: false,
    doc: "the help viewer's window is open, so its tabs and history are live"

  attr :full, :boolean,
    default: true,
    doc: "false leaves the chat's groups empty (still in place) until the chat is live"

  @spec start_menu_app(map()) :: Phoenix.LiveView.Rendered.t()
  def start_menu_app(assigns) do
    assigns =
      assigns
      |> assign(:chat?, assigns.screen == :chat)
      |> assign(:admin?, assigns.screen == :chat and assigns.is_admin)
      |> assign(:help?, assigns.help_open)
      |> assign(:nav_pages, nav_pages())
      |> assign(:locales, LanguageMenu.shell_locale_links(assigns))
      |> assign(:catalogues, DesktopLaunchers.catalogues())

    ~H"""
    <div class="relative">
      <.start_button label={dgettext("ui", "Start")}>
        <:icon><Icons.icon_hex_stone class="h-4 w-4" /></:icon>
      </.start_button>
      <.start_menu id={@id}>
        <%!-- The groups that act on a live chat keep their place in the menu
              from the first paint, so nothing moves under the reader when the
              chat starts; their entries arrive with it (`full`). --%>
        <%!-- ── What the window in front of you is showing ─────────── --%>
        <%!-- The chat's Edit and View menus plus the help viewer's own View,
            which are the same question asked of two different documents. The
            group is live on both screens, so it is muted only where neither
            half has anything to act on. --%>
        <.start_menu_submenu
          label={dgettext("ui", "View")}
          muted={!@chat? and !@help?}
          key="view"
          testid="start-menu-view-submenu"
        >
          <:icon><Icons.icon_channels class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <.app_item
              action="toggle_conversations"
              on_action={@on_action}
              label={dgettext("ui", "Toggle Conversations")}
              icon_fn={:icon_btn_toggle_conversations}
              disabled={!@chat?}
            />
            <.app_item
              action="toggle_nicklist"
              on_action={@on_action}
              label={dgettext("ui", "Toggle Nicklist")}
              icon_fn={:icon_btn_toggle_nicklist}
              disabled={!@chat?}
            />
            <.app_item
              action="toggle_strip_formatting"
              on_action={@on_action}
              label={dgettext("chat", "Strip Formatting")}
              icon_fn={:icon_fmt_color}
              disabled={!@chat?}
            />
            <.app_item
              action="toggle_show_avatars"
              on_action={@on_action}
              label={dgettext("chat", "Character Portraits")}
              icon_fn={:icon_tab_nicklist}
              disabled={!@chat?}
            />
            <.start_menu_separator />
            <.app_item
              action="clear_window"
              on_action={@on_action}
              label={dgettext("ui", "Clear Window")}
              icon_fn={:icon_btn_remove}
              disabled={!@chat?}
            />
            <.copy_item disabled={!@chat?} />
            <.app_item
              action="toggle_search"
              on_action={@on_action}
              label={dgettext("ui", "Find")}
              icon_fn={:icon_btn_find}
              disabled={!@chat?}
            />
            <.start_menu_separator />
            <%!-- The help viewer's three tabs. They travel together: split across
              two groups they would read as three unrelated entries rather
              than as one control with three positions. --%>
            <.app_item
              action="help_nav_tab"
              on_action="help_nav_tab"
              label={dgettext("help", "Contents")}
              icon_fn={:icon_notepad}
              disabled={!@help?}
              phx-target="#help-viewer"
              phx-value-tab="contents"
              testid="start-menu-item-help-contents"
            />
            <.app_item
              action="help_nav_tab"
              on_action="help_nav_tab"
              label={dgettext("help", "Index")}
              icon_fn={:icon_btn_channel_list}
              disabled={!@help?}
              phx-target="#help-viewer"
              phx-value-tab="index"
              testid="start-menu-item-help-index"
            />
            <.app_item
              action="help_nav_tab"
              on_action="help_nav_tab"
              label={dgettext("help", "Search")}
              icon_fn={:icon_btn_search}
              disabled={!@help?}
              phx-target="#help-viewer"
              phx-value-tab="search"
              testid="start-menu-item-help-search"
            />
          <% end %>
        </.start_menu_submenu>

        <%!-- ── The app's own windows, by what they are for ────────── --%>
        <.start_menu_submenu
          label={dgettext("ui", "Tools")}
          muted={!@chat?}
          key="tools"
          testid="start-menu-tools-submenu"
        >
          <:icon><Icons.icon_group_tools class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <.group_item
              :for={item <- AppGroups.items(:tools)}
              item={item}
              on_action={@on_action}
              disabled={!@chat?}
            />
          <% end %>
        </.start_menu_submenu>

        <.start_menu_submenu
          label={dgettext("ui", "Accessories")}
          muted={!@chat?}
          key="accessories"
          testid="start-menu-accessories-submenu"
        >
          <:icon><Icons.icon_paint class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <.group_item
              :for={item <- AppGroups.items(:accessories)}
              item={item}
              on_action={@on_action}
              disabled={!@chat?}
            />
          <% end %>
        </.start_menu_submenu>

        <.start_menu_submenu
          label={dgettext("ui", "Automation")}
          muted={!@chat?}
          key="automation"
          testid="start-menu-automation-submenu"
        >
          <:icon><Icons.icon_dialog_perform class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <.group_item
              :for={item <- AppGroups.items(:automation)}
              item={item}
              on_action={@on_action}
              disabled={!@chat?}
            />
          <% end %>
        </.start_menu_submenu>

        <.start_menu_submenu
          label={dgettext("ui", "Games")}
          muted={!@chat?}
          key="games"
          testid="start-menu-games-submenu"
        >
          <:icon><Icons.icon_game_arcade class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <%!-- The two catalogues, as the desktop's folders: a category per
              submenu, its games inside. --%>
            <.start_menu_folder
              :for={folder <- @catalogues}
              folder={folder}
              on_action={@on_action}
              disabled={!@chat?}
            />
          <% end %>
        </.start_menu_submenu>

        <%!-- Account is action-driven, never `data-window-open`: opening these
            has server-side work attached (identity sync, bio seeding). --%>
        <.start_menu_submenu
          label={dgettext("ui", "Account")}
          muted={!@chat?}
          key="account"
          testid="start-menu-account-submenu"
        >
          <:icon><Icons.icon_status_user class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <.group_item
              :for={item <- AppGroups.items(:account)}
              item={item}
              on_action={@on_action}
              disabled={!@chat?}
            />
          <% end %>
        </.start_menu_submenu>

        <.start_menu_submenu
          :if={@admin?}
          label={dgettext("ui", "Admin")}
          key="admin"
          testid="start-menu-admin-submenu"
        >
          <:icon><Icons.icon_shield class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <.app_item
              :for={{action, label, icon_fn} <- WindowRegistry.menu_entries(:admin)}
              action={action}
              on_action={@on_action}
              label={label}
              icon_fn={icon_fn}
            />
          <% end %>
        </.start_menu_submenu>

        <%!-- Kept apart from Admin: these windows only read the node, while
            everything under Admin acts on the server. --%>
        <.start_menu_submenu
          :if={@admin?}
          label={dgettext("ui", "System")}
          key="system"
          testid="start-menu-system-submenu"
        >
          <:icon><Icons.icon_server class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <.app_item
              :for={{action, label, icon_fn} <- WindowRegistry.menu_entries(:system)}
              action={action}
              on_action={@on_action}
              label={label}
              icon_fn={icon_fn}
            />
          <% end %>
        </.start_menu_submenu>

        <.start_menu_separator />

        <%!-- The one group whose contents are meant to differ: these are the
            windows of the desktop you are standing on. Closing a window takes
            its taskbar button with it, the way classic desktops do, and this is how it
            comes back. --%>
        <.start_menu_submenu
          label={dgettext("ui", "Windows")}
          muted={@windows == []}
          key="windows"
          testid="start-menu-windows-submenu"
        >
          <:icon><Icons.icon_group_view class="h-4 w-4" /></:icon>
          <%= if @full do %>
            <.window_item
              :for={window <- @windows}
              window={window.id}
              label={window.label}
              icon_fn={window.icon_fn}
            />
            <.start_menu_item
              :if={@windows == []}
              label={dgettext("ui", "No windows")}
              disabled
              data-testid="start-menu-item-no-windows"
            >
              <:icon><Icons.icon_group_view class="h-4 w-4" /></:icon>
            </.start_menu_item>
          <% end %>
        </.start_menu_submenu>

        <%!-- Real links, so this group navigates and indexes with JavaScript
              off. On the desktop a page's link is a patch — every page is an
              address of the one desktop; from the showcase, a page load. --%>
        <.start_menu_submenu
          label={dgettext("ui", "Navigate")}
          key="navigate"
          testid="start-menu-navigate-submenu"
        >
          <:icon><Icons.icon_btn_next class="h-4 w-4" /></:icon>
          <%!-- The help viewer's history, read by `HelpNavHook` client-side.
                Nothing else on the app keeps a history of its own — the browser
                owns it everywhere the desktop is not a document reader. --%>
          <.help_nav_item
            direction="back"
            label={dgettext("help", "Back")}
            icon_fn={:icon_btn_prev}
            disabled={!@help?}
          />
          <.help_nav_item
            direction="forward"
            label={dgettext("help", "Forward")}
            icon_fn={:icon_btn_next}
            disabled={!@help?}
          />
          <.start_menu_separator />
          <.link_item
            :for={page <- @nav_pages}
            href={page.path}
            patch={@chat?}
            label={page.label}
            icon_fn={page.icon_fn}
            testid={"start-menu-item-page-#{page.id}"}
          />
          <.start_menu_separator />
          <.link_item
            href={PublicPages.localized_path("/chat/help")}
            patch={@chat?}
            label={dgettext("landing", "Documentation")}
            icon_fn={:icon_notepad}
            testid="start-menu-item-documentation"
          />
          <.link_item
            href={ShowcaseCatalog.root()}
            label={dgettext("showcase", "Design System")}
            icon_fn={:icon_palette}
            disabled={@screen == :showcase}
            testid="start-menu-item-design-system"
          />
          <.start_menu_separator />
          <%!-- The way from the showcase to the desktop; on the desktop itself
                there is nowhere to open, so it goes inert. --%>
          <.link_item
            href={PublicPages.localized_path("/")}
            label={dgettext("landing", "Open the app")}
            icon_fn={:icon_connect}
            disabled={@chat?}
            class="font-bold"
            testid="start-menu-item-open-the-app"
          />
          <%!-- On the desktop the chat is a window: bringing it forward hands
                it the address. From the showcase it is a page away. --%>
          <.window_item
            :if={@chat?}
            window="chat"
            label={dgettext("help", "Back to chat")}
            icon_fn={:icon_chat}
            testid="start-menu-item-back-to-chat"
          />
          <.link_item
            :if={!@chat?}
            href={PublicPages.localized_path("/")}
            label={dgettext("help", "Back to chat")}
            icon_fn={:icon_chat}
            testid="start-menu-item-back-to-chat"
          />
        </.start_menu_submenu>

        <%!-- Every locale as a real link, exactly as the menu bars render it —
              `LanguageMenu` computes the hrefs for both, so a switch cannot mean
              one thing in the bar and another here. A root group because the
              window manager allows no group inside a group. --%>
        <.start_menu_submenu
          label={dgettext("ui", "Language")}
          key="language"
          testid="start-menu-language-submenu"
        >
          <:icon><Icons.icon_globe class="h-4 w-4" /></:icon>
          <.start_menu_item
            :for={locale <- @locales}
            href={locale.href}
            label={locale.label}
            hreflang={locale.bcp47}
            data-locale={locale.code}
            data-testid={"start-menu-item-language-#{locale.code}"}
          >
            <:icon><Icons.flag_icon locale={locale.code} class="h-4 w-4" /></:icon>
          </.start_menu_item>
        </.start_menu_submenu>

        <.start_menu_separator />

        <.start_menu_submenu
          label={dgettext("ui", "Help")}
          key="help"
          testid="start-menu-help-submenu"
        >
          <:icon><Icons.icon_group_help class="h-4 w-4" /></:icon>
          <.help_topics_item screen={@screen} />
          <.window_item
            window="cheatsheet"
            label={dgettext("ui", "Shortcut Cheatsheet")}
            icon_fn={:icon_dialog_cheatsheet}
            disabled={!@chat?}
          />
          <.app_item
            action="show_motd"
            on_action={@on_action}
            label={dgettext("ui", "Message of the Day")}
            icon_fn={:icon_notepad}
            disabled={!@chat?}
          />
          <%!-- The landing shell's Help menu is where these two lived. They are
                the only entries in the menu that leave the app entirely, so
                they stay together and behind the separator. --%>
          <.start_menu_separator />
          <.link_item
            href="https://github.com/rodrigomarchi/retrohexchat"
            label="GitHub"
            icon_fn={:icon_code}
            target="_blank"
            rel="noopener"
            testid="start-menu-item-github"
          />
          <.link_item
            href="https://github.com/rodrigomarchi/retrohexchat/blob/main/LICENSE"
            label={dgettext("landing", "License (MIT)")}
            icon_fn={:icon_legal}
            target="_blank"
            rel="noopener"
            testid="start-menu-item-license"
          />
          <.start_menu_separator />
          <.about_item screen={@screen} />
        </.start_menu_submenu>

        <.start_menu_separator />

        <%!-- Classic desktops put Shut Down last, alone, under a rule. This is that row. --%>
        <.app_item
          action="disconnect"
          on_action={@on_action}
          label={dgettext("ui", "Disconnect")}
          icon_fn={:icon_btn_disconnect}
          disabled={!@chat? or !@full}
        />
      </.start_menu>
    </div>
    """
  end

  # ── Private helpers ─────────────────────────────────

  # A desktop folder as a group of the menu (`DesktopLaunchers.folder/6`):
  # first the row that opens the folder's own window, then its items, any of
  # which may be a folder in turn — a submenu inside this one. Every group
  # whose desktop folder holds folders gets its menu this way, at any depth.
  attr :folder, :map, required: true, doc: "a desktop folder: label, icon_fn, window_id, items"
  attr :on_action, :any, required: true
  attr :disabled, :boolean, required: true, doc: "this screen has no desktop for the folder"

  defp start_menu_folder(assigns) do
    assigns = assign(assigns, :key, DesktopLaunchers.folder_key(assigns.folder))

    ~H"""
    <.start_menu_submenu
      label={@folder.label}
      key={@folder.window_id}
      muted={@disabled}
      testid={"start-menu-folder-#{@key}"}
    >
      <:icon>{apply(Icons, @folder.icon_fn, [%{class: "h-4 w-4"}])}</:icon>
      <.window_item
        window={@folder.window_id}
        label={dgettext("ui", "Open %{folder}", folder: @folder.label)}
        icon_fn={@folder.icon_fn}
        disabled={@disabled}
        testid={"start-menu-item-open-#{@key}"}
      />
      <.start_menu_separator />
      <.group_item
        :for={item <- @folder.items}
        item={item}
        on_action={@on_action}
        disabled={@disabled}
      />
    </.start_menu_submenu>
    """
  end

  # The public pages, from the one list every menu reads, linked in the
  # reader's language — the same entries on every screen, like the rest of
  # this menu.
  defp nav_pages do
    Enum.map(PublicPages.all(), fn page ->
      %{
        id: page.page |> Atom.to_string() |> String.replace("_", "-"),
        path: PublicPages.localized_path(page.path),
        label: page.label,
        icon_fn: page.icon
      }
    end)
  end

  # Help Topics is the same entry everywhere: the desktop answers the bare
  # `help_topics` event by opening the help's window; the showcase links to the
  # page it lives on.
  attr :screen, :atom, required: true

  defp help_topics_item(%{screen: :chat} = assigns) do
    ~H"""
    <.app_item
      action="help_topics"
      on_action="help_topics"
      label={dgettext("ui", "Help Topics")}
      icon_fn={:icon_btn_help_topics}
      testid="start-menu-item-help_topics"
    />
    """
  end

  defp help_topics_item(assigns) do
    ~H"""
    <.link_item
      href={PublicPages.localized_path("/chat/help")}
      label={dgettext("ui", "Help Topics")}
      icon_fn={:icon_btn_help_topics}
      testid="start-menu-item-help_topics"
    />
    """
  end

  # About is the site's About window, which every screen of the desktop carries
  # once the chat is live (`Site.Documents.carries_about?/2`).
  attr :screen, :atom, required: true

  defp about_item(assigns) do
    ~H"""
    <.start_menu_item
      data-window-open="site-about"
      label={dgettext("ui", "About RetroHexChat")}
      data-testid="start-menu-item-show_about"
    >
      <:icon><Icons.icon_dialog_about class="h-4 w-4" /></:icon>
    </.start_menu_item>
    """
  end

  # One entry of a group, in whichever shape a desktop folder holds it
  # (`DesktopLaunchers`), so a group of the menu and the folder on the desk
  # can be the same list. `disabled` is the screen's: it has nothing for the
  # group's entries to act on.
  attr :item, :map, required: true
  attr :on_action, :any, required: true
  attr :disabled, :boolean, required: true

  defp group_item(%{item: %{kind: :folder}} = assigns) do
    ~H"""
    <.start_menu_folder folder={@item.folder} on_action={@on_action} disabled={@disabled} />
    """
  end

  defp group_item(%{item: %{kind: :window}} = assigns) do
    ~H"""
    <.window_item
      window={@item.window}
      label={@item.label}
      icon_fn={@item.icon_fn}
      disabled={@disabled or @item[:disabled] == true}
    />
    """
  end

  defp group_item(%{item: %{kind: :action}} = assigns) do
    ~H"""
    <.app_item
      action={@item.action}
      on_action={@on_action}
      label={@item.label}
      icon_fn={@item.icon_fn}
      disabled={@disabled or @item[:disabled] == true}
    />
    """
  end

  # A place on the desktop, followed as a patch there and loaded from anywhere
  # else; a game's row is named after its game.
  defp group_item(%{item: %{kind: kind}} = assigns) when kind in [:card, :patch] do
    ~H"""
    <.link_item
      href={@item.path}
      patch={!@disabled}
      label={@item.label}
      icon_fn={@item.icon_fn}
      testid={group_item_testid(@item)}
    />
    """
  end

  defp group_item(%{item: %{kind: :link}} = assigns) do
    ~H"""
    <.link_item
      href={@item.href}
      label={@item.label}
      icon_fn={@item.icon_fn}
      disabled={@item.disabled}
      target={@item.target}
      rel={@item.rel}
      testid={"start-menu-" <> @item.testid}
    />
    """
  end

  defp group_item(%{item: %{kind: :copy}} = assigns) do
    ~H"""
    <.copy_item disabled={@disabled or @item.disabled} />
    """
  end

  defp group_item(%{item: %{kind: :separator}} = assigns) do
    ~H"""
    <.start_menu_separator />
    """
  end

  defp group_item_testid(%{kind: :card, game: game}), do: "start-menu-item-game-#{game.id}"
  defp group_item_testid(%{testid: testid}), do: "start-menu-" <> testid

  # Opens/focuses a desktop window client-side (no server round trip). A disabled
  # row drops the attribute as well as the click: the hook reads the DOM, and a
  # dead entry should not look like a live one to it.
  attr :icon_fn, :atom, required: true
  attr :label, :string, required: true
  attr :window, :string, required: true, doc: "target window id"
  attr :disabled, :boolean, default: false
  attr :testid, :string, default: nil

  defp window_item(assigns) do
    ~H"""
    <.start_menu_item
      data-window-open={!@disabled && @window}
      label={@label}
      disabled={@disabled}
      data-testid={@testid || "start-menu-item-#{@window}"}
    >
      <:icon>{apply(Icons, @icon_fn, [%{class: "h-4 w-4"}])}</:icon>
    </.start_menu_item>
    """
  end

  attr :icon_fn, :atom, required: true
  attr :label, :string, required: true
  attr :action, :string, required: true
  attr :on_action, :any, default: nil
  attr :disabled, :boolean, default: false
  attr :testid, :string, default: nil
  attr :rest, :global

  defp app_item(assigns) do
    ~H"""
    <.start_menu_item
      phx-click={!@disabled && @on_action}
      phx-value-action={!@disabled && @action}
      label={@label}
      disabled={@disabled}
      data-testid={@testid || "start-menu-item-#{@action}"}
      {@rest}
    >
      <:icon>{apply(Icons, @icon_fn, [%{class: "h-4 w-4"}])}</:icon>
    </.start_menu_item>
    """
  end

  attr :icon_fn, :atom, required: true
  attr :label, :string, required: true
  attr :href, :string, required: true
  attr :disabled, :boolean, default: false
  attr :testid, :string, required: true
  attr :class, :any, default: nil

  attr :patch, :boolean,
    default: false,
    doc: "an address of the one desktop: followed as a LiveView patch, never a page load"

  attr :rest, :global, include: ~w(target rel)

  defp link_item(assigns) do
    ~H"""
    <.start_menu_item
      href={@href}
      label={@label}
      disabled={@disabled}
      class={@class}
      data-testid={@testid}
      data-phx-link={@patch && "patch"}
      data-phx-link-state={@patch && "push"}
      {@rest}
    >
      <:icon>{apply(Icons, @icon_fn, [%{class: "h-4 w-4"}])}</:icon>
    </.start_menu_item>
    """
  end

  # Steps the help viewer's own history. `HelpNavHook` reads the attribute off
  # the DOM, so a dead row drops it rather than looking live to the hook.
  attr :icon_fn, :atom, required: true
  attr :label, :string, required: true
  attr :direction, :string, required: true, values: ["back", "forward"]
  attr :disabled, :boolean, default: false

  defp help_nav_item(assigns) do
    ~H"""
    <.start_menu_item
      data-help-nav={!@disabled && @direction}
      label={@label}
      disabled={@disabled}
      data-testid={"start-menu-item-help-#{@direction}"}
    >
      <:icon>{apply(Icons, @icon_fn, [%{class: "h-4 w-4"}])}</:icon>
    </.start_menu_item>
    """
  end

  # Copies the current chat-log selection. The only row in the menu whose live
  # state is not a property of the screen but of the document: it is enabled
  # while something is selected, and `copy_selection.js` — shared with the menu
  # bar — flips `data-copy-disabled` on it as the selection changes. The gate
  # here is the coarse one, and says only whether a chat log exists at all.
  attr :disabled, :boolean, default: false

  defp copy_item(assigns) do
    ~H"""
    <.start_menu_item
      label={dgettext("ui", "Copy")}
      disabled={@disabled}
      data-menubar-copy-selection="true"
      data-copy-disabled="true"
      aria-disabled="true"
      data-testid="start-menu-item-copy_selection"
    >
      <:icon><Icons.icon_copy class="h-4 w-4" /></:icon>
    </.start_menu_item>
    """
  end
end
