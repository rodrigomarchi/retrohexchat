defmodule RetroHexChat.Chat.HelpTopics.UserInterface do
  @moduledoc false

  use Gettext, backend: RetroHexChat.Gettext

  @spec topics() :: [map()]
  def topics do
    [
      %{
        id: "ui-overview",
        title: dgettext("help", "User Interface Overview"),
        category: dgettext("help", "User Interface"),
        keywords: ["ui", "interface", "layout", "window", "mdi", "edit menu"],
        icon: :icon_laptop,
        description:
          dgettext(
            "help",
            "Overview of the RetroHexChat interface layout including panels, toolbar, and navigation."
          )
      },
      %{
        id: "ui-install-app",
        title: dgettext("help", "Install on Your Device"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "install",
          "pwa",
          dgettext("help", "home screen"),
          dgettext("help", "add to home screen"),
          "standalone",
          "icon"
        ],
        icon: :icon_laptop,
        description:
          dgettext(
            "help",
            "Give RetroHexChat its own icon and window from the browser, with no store and no download."
          )
      },
      %{
        id: "ui-connect-window",
        title: dgettext("help", "Connect Window"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "connect",
          "sign in",
          "login",
          "landing",
          "home page",
          "nickname",
          "trusted terminal",
          "auto-login"
        ],
        icon: :icon_connect,
        description:
          dgettext(
            "help",
            "Sign in from the Connect window, which opens over the chat at /connect — from Create an account, or from anything you try that needs one. It carries the whole flow: pick a nickname, register a new one or enter a password for a registered one, and choose whether to remember the terminal. A remembered terminal signs you in with a single click, and one set to auto-login takes you straight to the chat."
          ),
        see_also: ["ui-site-pages", "watching-without-account", "connecting"]
      },
      %{
        id: "ui-site-pages",
        title: dgettext("help", "The Site's Pages on the Desktop"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "home",
          "home page",
          "welcome",
          "desktop icon",
          "about this site",
          "navigate",
          "page",
          "address",
          "link",
          "share",
          dgettext("help", "home page"),
          dgettext("help", "about this site"),
          dgettext("help", "share a channel")
        ],
        icon: :icon_hex_stone,
        description:
          dgettext(
            "help",
            "Every page of the site opens on the same desktop as the chat, with an address of its own: a page as a window for each of its sections, the help and the Connect window as one window each. Open them from their desktop icons or Start ▸ Navigate; close a page's last window to go back to the chat. A channel's address is /c/ and its name, ready to share."
          ),
        see_also: ["ui-desktop", "ui-start-menu", "watching-without-account", "ui-connect-window"]
      },
      %{
        id: "ui-open-tab-confirm",
        title: dgettext("help", "Opening Something in a New Tab"),
        category: dgettext("help", "User Interface"),
        keywords: [
          dgettext("help", "new tab"),
          dgettext("help", "external link"),
          dgettext("help", "leaving the site"),
          dgettext("help", "open link")
        ],
        icon: :icon_btn_open,
        description:
          dgettext(
            "help",
            "What the question is for when a link is about to open a second tab, and how to skip it."
          ),
        see_also: ["feature-url-catcher", "feature-link-previews"]
      },
      %{
        id: "ui-pinned-window",
        title: dgettext("help", "Pinned Window"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "pinned",
          dgettext("help", "pinned messages"),
          dgettext("help", "channel rules"),
          dgettext("help", "kept messages")
        ],
        icon: :icon_btn_set_topic,
        description:
          dgettext(
            "help",
            "The lines a channel is keeping: the rules, a link, what was agreed."
          ),
        see_also: ["cmd-pin", "cmd-unpin"]
      },
      %{
        id: "ui-saved-window",
        title: dgettext("help", "Saved Messages Window"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "saved",
          dgettext("help", "saved messages"),
          dgettext("help", "save for later"),
          dgettext("help", "bookmarks")
        ],
        icon: :icon_btn_star,
        description:
          dgettext("help", "Everything you kept for later, newest first, and private to you."),
        see_also: ["feature-saved-messages"]
      },
      %{
        id: "ui-desktop",
        title: dgettext("help", "Desktop & Windows"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "desktop",
          "window",
          "taskbar",
          "start menu",
          "minimize",
          "maximize",
          "restore",
          "tray",
          "clock",
          "title",
          "title bar",
          "browser tab",
          "cascade",
          "tile",
          "help viewer",
          "search topics",
          "logon",
          "connect screen",
          "desktop folders",
          "app folders",
          "about this site",
          "launcher",
          "phone",
          "mobile"
        ],
        icon: :icon_win_maximize,
        description:
          dgettext(
            "help",
            "The chat runs on a Windows-style desktop: the chat itself is one pinned window " <>
              "(maximized by default) that you can restore, drag and resize, over a taskbar " <>
              "with a Start menu and a tray clock. Window layout persists across visits. " <>
              "The window, its taskbar button and the browser tab are all named after the " <>
              "conversation you are in. "
          ) <>
            dgettext(
              "help",
              "The chat, the solo arcade and this Help viewer share the same window " <>
                "manager. The Help viewer is laid out like the classic Windows Help: a toolbar " <>
                "(Back / Forward / Home), a navigator with Contents, Index and Search tabs, and " <>
                "a \"See Also\" list of related topics under each article."
            ) <>
            " " <>
            dgettext(
              "help",
              "The Connect screen is a logon-style desktop too: the connect dialog is a pinned " <>
                "window centered over the taskbar, with Help available from its Start menu."
            ) <>
            " " <>
            dgettext(
              "help",
              "On desktop viewports, app-folder icons on the wallpaper expose the main app " <>
                "groups while Windows and Navigate stay in the Start menu. In the chat they " <>
                "open Windows-style launcher windows with the same icons and actions; on " <>
                "public screens Language and Help stay available and the other desktop app " <>
                "folders explain that you need to connect before those desktop apps can run."
            ) <>
            " " <>
            dgettext(
              "help",
              "On a phone the desktop stacks: one window fills the screen at a time and the " <>
                "taskbar switches between them — the same strip of window buttons as on a " <>
                "desktop, the one on screen named and the rest as icons; an arrow at an edge " <>
                "says swipe for more. The conversations and user list keep no column of their " <>
                "own there: the first two buttons beside the tabs slide each one open over the " <>
                "chat, so every message and the message box run the full width of the screen. " <>
                "The Start menu opens one level at a time: tapping a group replaces the list " <>
                "with its entries, and the group's own row at the top takes you back."
            ) <>
            " " <>
            dgettext(
              "help",
              "The chat window's menu bar becomes a rail of icons under its title bar — one " <>
                "per menu, in the same order as on the desktop. Tapping one opens the menu " <>
                "already on that section; tapping another switches to it, and tapping the one " <>
                "already open closes the menu. The same swap happens on a wide screen when " <>
                "the window is dragged narrower than its menus need."
            ),
        see_also: ["ui-start-menu", "ui-overview", "keyboard-shortcuts"]
      },
      %{
        id: "ui-start-menu",
        title: dgettext("help", "The Start Menu"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "start menu",
          "start button",
          "grayed out",
          "disabled",
          "groups",
          "tools",
          "automation",
          "settings",
          "view",
          "language",
          "games",
          "arcade",
          "copy",
          "navigate",
          "windows",
          "admin",
          "disconnect"
        ],
        icon: :icon_hex_stone,
        description:
          dgettext(
            "help",
            "The Start button opens the same menu on every screen RetroHexChat has — the " <>
              "landing pages, the Connect screen, the chat, this Help viewer and the design " <>
              "system. What changes between them is which entries are live."
          ) <>
            " " <>
            dgettext(
              "help",
              "Entries you cannot use right now are grayed out rather than hidden. Opening " <>
                "Start ▸ Tools from the landing page shows Address Book, Notify List and the " <>
                "rest in gray: they are real parts of the app, waiting for you to connect. " <>
                "The menu is the same map wherever you are standing on it."
            ) <>
            " " <>
            dgettext(
              "help",
              "The entries are grouped one level deep, and the menu carries everything the " <>
                "app can do: anything a menu bar offers is offered here too. View acts on " <>
                "the window in front of you; Tools holds the address book, lists, channel " <>
                "windows and the display settings; Automation holds Perform, Auto-Join, " <>
                "aliases, custom menus and timers; " <>
                "Games holds Retro Games and the Arcade; Account holds identity and profile " <>
                "tools; Admin and System appear only inside the chat for admins; Windows " <>
                "reopens a window of the screen you are on; Navigate reaches the " <>
                "public pages, the documentation and the app; Language switches locale; " <>
                "Help holds the topics, the cheatsheet and About. Disconnect sits alone at " <>
                "the bottom."
            ) <>
            " " <>
            dgettext(
              "help",
              "On a desktop a group flies out beside the menu and hovering another group " <>
                "switches to it. On a phone the menu drills down instead: tapping a group " <>
                "replaces the list with its entries and the group's own row at the top takes " <>
                "you back."
            ),
        see_also: ["ui-desktop", "ui-overview", "keyboard-shortcuts", "feature-language-flags"]
      },
      %{
        id: "ui-conversations",
        title: dgettext("help", "Conversations"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "conversations",
          "sidebar",
          "navigation",
          "left pane",
          "channels",
          "popular",
          "games",
          "news",
          dgettext("help", "see more"),
          "auto-join",
          dgettext("help", "join on connect"),
          dgettext("help", "row menu")
        ],
        icon: :icon_tab_conversations,
        description:
          dgettext(
            "help",
            "Switch between every joined channel and private conversation, and watch unread pile up on the ones you are not reading. Clicking a row goes there, joining the channel first if you are not in it; everything else is on the row's menu, which the [...] button, a right-click and a held finger all open."
          ),
        see_also: ["ui-lists", "ui-tab-bar", "cmd-autojoin", "cmd-list"]
      },
      %{
        id: "ui-tab-bar",
        title: dgettext("help", "Tab Bar"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "tab",
          dgettext("help", "tab bar"),
          "switch",
          dgettext("help", "close tab"),
          dgettext("help", "one conversation at a time")
        ],
        icon: :icon_tab_channel,
        description:
          dgettext(
            "help",
            "Switch between Status, the conversation on screen and its Space. Everything else is switched from the sidebar."
          ),
        see_also: ["ui-conversations", "ui-status-tab", "keyboard-shortcuts"]
      },
      %{
        id: "ui-nicklist",
        title: dgettext("help", "User List"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "nicklist",
          dgettext("help", "user list"),
          dgettext("help", "nick list"),
          "users",
          dgettext("help", "conversations users")
        ],
        icon: :icon_tab_nicklist,
        description:
          dgettext(
            "help",
            "See and act on whoever is in the conversation on screen through the right-side " <>
              "user list — a channel's members grouped by role, or the two people in a " <>
              "private message."
          ),
        see_also: ["ui-lists", "private-messages", "ui-conversations", "feature-language-flags"]
      },
      %{
        id: "ui-topic-bar",
        title: dgettext("help", "Topic Bar"),
        category: dgettext("help", "User Interface"),
        keywords: [
          dgettext("help", "topic bar"),
          dgettext("help", "channel info"),
          dgettext("help", "modes display")
        ],
        icon: :icon_btn_set_topic,
        description:
          dgettext(
            "help",
            "View the channel topic and active modes in the bar above the messages, and open a long topic whole by clicking or tapping it."
          )
      },
      %{
        id: "ui-context-menu",
        title: dgettext("help", "Context Menu"),
        category: dgettext("help", "User Interface"),
        keywords: [
          dgettext("help", "context menu"),
          dgettext("help", "right click"),
          "right-click",
          "popup",
          "op",
          "deop",
          "voice",
          "devoice",
          dgettext("help", "channel mute"),
          dgettext("help", "unmute channel"),
          dgettext("help", "moderation")
        ],
        icon: :icon_dialog_custom_menus,
        description:
          dgettext(
            "help",
            "Access user actions and channel operations through right-click context menus."
          )
      },
      %{
        id: "ui-status-tab",
        title: dgettext("help", "Status Tab"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "status",
          dgettext("help", "status tab"),
          dgettext("help", "status window"),
          dgettext("help", "system messages"),
          "observability"
        ],
        icon: :icon_tab_status,
        description:
          dgettext(
            "help",
            "View server messages, connection events, and system notifications in the Status tab."
          )
      },
      %{
        id: "ui-lists",
        title: dgettext("help", "Long Lists & Loading More"),
        category: dgettext("help", "User Interface"),
        keywords: [
          dgettext("help", "load more"),
          dgettext("help", "infinite scroll"),
          dgettext("help", "scroll back"),
          dgettext("help", "end of list"),
          dgettext("help", "older messages"),
          "pagination",
          "scrollback"
        ],
        icon: :icon_btn_channel_list,
        description:
          dgettext(
            "help",
            "How long lists load a page at a time as you scroll, how to load the next page " <>
              "from the keyboard, and how to tell the end of a list from a list still loading."
          ),
        see_also: [
          "ui-desktop",
          "ui-nicklist",
          "ui-conversations",
          "ui-listings",
          "keyboard-shortcuts"
        ]
      },
      %{
        id: "ui-message-of-the-day",
        title: dgettext("help", "Message of the Day"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "motd",
          "message of the day",
          "show_motd",
          "Help menu",
          dgettext("help", "server message"),
          dgettext("help", "status tab")
        ],
        icon: :icon_notepad,
        description:
          dgettext(
            "help",
            "Open the current server Message of the Day from Help > Message of the Day."
          ),
        see_also: ["cmd-motd", "cmd-setmotd", "cmd-clearmotd", "feature-special-messages"]
      },
      %{
        id: "ui-toolbar",
        title: dgettext("help", "Toolbar"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "toolbar",
          "buttons",
          "icons",
          "tools",
          "menu",
          "edit",
          "notify",
          "bots",
          "timers",
          "keyboard",
          dgettext("help", "toolbar options")
        ],
        icon: :icon_group_tools,
        description:
          dgettext(
            "help",
            "Access common features through the menu bar and toolbar options."
          ) <>
            " " <>
            dgettext(
              "help",
              "A menu that drops down from a button opens on its first item with the Down arrow; the arrow keys, Home and End move between items, and Escape or tabbing away closes it."
            )
      },
      %{
        id: "ui-edit-menu",
        title: dgettext("help", "Edit Menu"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "edit",
          dgettext("help", "edit menu"),
          "clear",
          dgettext("help", "clear window"),
          "copy",
          "clipboard",
          "find",
          "search"
        ],
        icon: :icon_btn_edit,
        description:
          dgettext(
            "help",
            "Clear the current chat window, copy selected chat text, and open Find from the Edit menu."
          )
      },
      %{
        id: "ui-account-dialog",
        title: dgettext("help", "Account Windows"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "account",
          "identity",
          "profile",
          "presence",
          "away",
          "bio",
          "nickserv",
          "login",
          "identify",
          "drop",
          "unregister",
          "ghost",
          "nickname validation",
          "user modes",
          "wallops",
          dgettext("help", "status bar")
        ],
        icon: :icon_status_user,
        description:
          dgettext(
            "help",
            "Manage nickname registration, profile bio, away status, and user modes from the four Account windows."
          )
      },
      %{
        id: "ui-hex-paint",
        title: "Hex Paint",
        category: dgettext("help", "User Interface"),
        keywords: [
          "paint",
          "/paint",
          dgettext("help", "pixel art"),
          dgettext("help", "drawing"),
          dgettext("help", "Accessories"),
          "png"
        ],
        icon: :icon_paint,
        description:
          dgettext(
            "help",
            "Draw pixel art in the sixteen chat colours and post the picture to a channel."
          )
      },
      %{
        id: "ui-ascii-art",
        title: dgettext("help", "ASCII Art"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "ascii",
          "/ascii",
          dgettext("help", "text art"),
          dgettext("help", "banner"),
          dgettext("help", "mIRC colours"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_ascii_art,
        description:
          dgettext(
            "help",
            "Turn a word, a picture or a Hex Paint drawing into text art in mIRC colours and post it as one message."
          )
      },
      %{
        id: "ui-dos-prompt",
        title: dgettext("help", "DOS Prompt"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "dos",
          "/dos",
          "freedos",
          dgettext("help", "command prompt"),
          dgettext("help", "retro PC"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_dos,
        description:
          dgettext(
            "help",
            "A PC running FreeDOS in your browser: what DOS is, every program on it and how to use each one, and the PC itself in a tab of its own."
          )
      },
      %{
        id: "ui-reactos",
        title: "ReactOS",
        category: dgettext("help", "User Interface"),
        keywords: [
          "reactos",
          "/reactos",
          "windows",
          dgettext("help", "retro computer"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_reactos,
        description:
          dgettext(
            "help",
            "ReactOS, a free Windows-like system, in your browser: what it is, every program on it and how to open each one, and the system itself in a tab of its own."
          )
      },
      %{
        id: "ui-atarist",
        title: "Atari ST",
        category: dgettext("help", "User Interface"),
        keywords: [
          "atarist",
          "/atarist",
          "atari",
          "emutos",
          dgettext("help", "retro computer"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_atarist,
        description:
          dgettext(
            "help",
            "An Atari ST running the free EmuTOS in your browser: what it is, every game and demo on it and how to start each one, and the computer itself in a tab of its own."
          )
      },
      %{
        id: "ui-dsl",
        title: "Damn Small Linux",
        category: dgettext("help", "User Interface"),
        keywords: [
          "dsl",
          "/dsl",
          "linux",
          "damn small linux",
          dgettext("help", "retro computer"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_dsl,
        description:
          dgettext(
            "help",
            "Damn Small Linux, a whole Linux desktop in 50 MB, in your browser: what it is, every program on it and how to open each one, and the system itself in a tab of its own."
          )
      },
      %{
        id: "ui-pdp11",
        title: "PDP-11",
        category: dgettext("help", "User Interface"),
        keywords: [
          "pdp11",
          "/pdp11",
          "unix",
          "bsd",
          dgettext("help", "retro computer"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_pdp11,
        description:
          dgettext(
            "help",
            "A DEC PDP-11 running Unix V5 from 1974 or 2.11BSD in your browser: what it is, every game and tool on it and how to start each one, and the machine itself in a tab of its own."
          )
      },
      %{
        id: "ui-riscos",
        title: "RISC OS",
        category: dgettext("help", "User Interface"),
        keywords: [
          "riscos",
          "/riscos",
          "risc os",
          "acorn",
          dgettext("help", "retro computer"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_riscos,
        description:
          dgettext(
            "help",
            "RISC OS, the Acorn desktop of the 1990s, on an emulated Risc PC in your browser: what it is, every program on it and how to open each one, and the system itself in a tab of its own."
          )
      },
      %{
        id: "ui-kolibrios",
        title: "KolibriOS",
        category: dgettext("help", "User Interface"),
        keywords: [
          "kolibrios",
          "/kolibrios",
          "kolibri",
          dgettext("help", "floppy"),
          dgettext("help", "retro computer"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_kolibrios,
        description:
          dgettext(
            "help",
            "KolibriOS, a whole desktop system on one floppy, in your browser: what it is, every program on it and how to open each one, and the system itself in a tab of its own."
          )
      },
      %{
        id: "ui-hex-radio",
        title: "Hex Radio",
        category: dgettext("help", "User Interface"),
        keywords: [
          "radio",
          "/radio",
          dgettext("help", "music"),
          dgettext("help", "internet radio"),
          dgettext("help", "equalizer"),
          dgettext("help", "Accessories")
        ],
        icon: :icon_radio,
        description:
          dgettext(
            "help",
            "Listen to internet radio stations from around the world, with a spectrum and an equalizer."
          )
      },
      %{
        id: "ui-timers-dialog",
        title: dgettext("help", "Timers Dialog"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "timers",
          dgettext("help", "timers dialog"),
          "open_timers_dialog",
          dgettext("help", "Tools menu"),
          dgettext("help", "toolbar options"),
          "/timer",
          dgettext("help", "session-only")
        ],
        icon: :icon_btn_timers,
        description:
          dgettext(
            "help",
            "Add, edit, and stop session-only scheduled commands from Tools > Timers."
          )
      },
      %{
        id: "ui-bot-management",
        title: dgettext("help", "Bot Management Window"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "bot management",
          "open_bot_dialog",
          "bots",
          "bot dialog",
          "bot roster",
          "/bot",
          "automation",
          dgettext("help", "Tools menu"),
          dgettext("help", "bot language")
        ],
        icon: :icon_btn_bot_management,
        description:
          dgettext(
            "help",
            "Manage server bots from Tools > Bot Management, including status, capabilities, channels, custom commands, and events."
          )
      },
      %{
        id: "ui-system-windows",
        title: dgettext("help", "System Windows"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "system",
          "runtime",
          "processes",
          "memory",
          "metrics",
          "oban",
          "jobs",
          "queues",
          "rss health",
          "ets",
          "ports",
          "sockets",
          "allocators",
          "os data",
          "database stats",
          "app info",
          "live log",
          "monitor",
          "diagnostics",
          "beam",
          "vm"
        ],
        icon: :icon_server,
        description:
          dgettext(
            "help",
            "Thirteen admin-only windows that read the running server: its memory, processes, connections, database, Oban jobs and live metrics."
          ),
        see_also: ["ui-listings", "ui-lists", "keyboard-shortcuts"]
      },
      %{
        id: "ui-listings",
        title: dgettext("help", "Listings & Tables"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "table",
          "listing",
          "column",
          "resize",
          "sort",
          "hide column",
          "select row",
          "copy rows",
          "click row",
          dgettext("help", "table"),
          dgettext("help", "column"),
          dgettext("help", "resize"),
          dgettext("help", "sort"),
          dgettext("help", "click a row")
        ],
        icon: :icon_table_grid,
        description:
          dgettext(
            "help",
            "Every window that shows rows shares one table: resize its columns, choose which ones show, order by any of them, and copy what you select. Clicking a row does what the row is about — joins the channel, opens the entry for editing — and anything else that row can do is a button on the row itself."
          ),
        see_also: ["ui-lists", "ui-conversations", "keyboard-shortcuts"]
      },
      %{
        id: "empty-states",
        title: dgettext("help", "Empty States"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "empty",
          dgettext("help", "empty state"),
          "placeholder",
          dgettext("help", "no messages"),
          dgettext("help", "no users"),
          dgettext("help", "no channels"),
          dgettext("help", "no urls")
        ],
        icon: :icon_folder,
        description:
          dgettext(
            "help",
            "Helpful placeholders shown when lists are empty, guiding you on what to do next."
          )
      }
    ]
  end
end
