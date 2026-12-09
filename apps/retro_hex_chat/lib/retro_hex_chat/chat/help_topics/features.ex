defmodule RetroHexChat.Chat.HelpTopics.Features do
  @moduledoc false

  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Chat.TimeFormatter
  alias RetroHexChat.Services.NickExpiry

  @spec topics() :: [map()]
  def topics do
    [
      %{
        id: "feature-identity-presence",
        title: dgettext("help", "Identity & Presence"),
        category: dgettext("help", "Users & Identity"),
        keywords: [
          "identity",
          "account",
          "presence",
          "nick",
          "nickname",
          "nickserv",
          "away",
          "bio",
          "umode",
          "wallops",
          "profile",
          "drop",
          "unregister",
          "ghost"
        ],
        icon: :icon_status_user,
        description:
          dgettext(
            "help",
            "Register or identify your nickname, change your nick, set a bio, toggle away status, and manage personal user modes."
          )
      },
      %{
        id: "feature-user-lookup",
        title: dgettext("help", "User Lookup"),
        category: dgettext("help", "Users & Identity"),
        keywords: [
          dgettext("help", "user lookup"),
          "whois",
          "whowas",
          dgettext("help", "last seen"),
          dgettext("help", "result card"),
          dgettext("help", "context menu"),
          dgettext("help", "Tools menu")
        ],
        icon: :icon_btn_search,
        description:
          dgettext(
            "help",
            "Look up current or recent user information from a dialog, nickname context menus, or slash commands."
          ),
        see_also: ["cmd-whois", "cmd-whowas", "feature-context-menus", "keyboard-shortcuts"]
      },
      %{
        id: "feature-server-broadcasts",
        title: dgettext("help", "Server Broadcasts"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "server broadcasts",
          "broadcast",
          "wallops",
          "announce",
          "announcement",
          "admin console",
          "broadcast tab",
          "+w",
          "umode"
        ],
        icon: :icon_megaphone,
        description:
          dgettext(
            "help",
            "Send wallops messages to users with +w enabled or urgent announcements to every connected user."
          ),
        see_also: ["feature-admin-console", "cmd-wallops", "cmd-announce", "cmd-umode"]
      },
      %{
        id: "feature-notify-list",
        title: dgettext("help", "Notify List (Buddy List)"),
        category: dgettext("help", "Contacts & Notify"),
        keywords: [
          "notify",
          "buddy",
          dgettext("help", "friend list"),
          "online",
          "offline",
          "track",
          dgettext("help", "status bar")
        ],
        icon: :icon_tab_notify,
        description:
          dgettext(
            "help",
            "Track when specific users connect or disconnect with the notify list."
          )
      },
      %{
        id: "feature-address-book",
        title: dgettext("help", "Address Book"),
        category: dgettext("help", "Contacts & Notify"),
        keywords: [
          dgettext("help", "address book"),
          "contacts",
          dgettext("help", "contact notes")
        ],
        icon: :icon_dialog_address_book,
        description: dgettext("help", "Keep a list of contacts with notes about each person."),
        see_also: ["feature-nick-colors", "feature-ignore-list", "feature-notify-list"]
      },
      %{
        id: "feature-character-portraits",
        title: dgettext("help", "Character Portraits"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "avatar",
          "portrait",
          dgettext("help", "character portrait"),
          dgettext("help", "avatar in chat"),
          dgettext("help", "hide portraits")
        ],
        icon: :icon_tab_nicklist,
        description:
          dgettext(
            "help",
            "In the chat, the face of your character is shown beside your name. It can be switched off."
          ),
        see_also: ["feature-choose-character", "feature-nick-colors", "feature-language-flags"]
      },
      %{
        id: "feature-language-flags",
        title: dgettext("help", "Language Flags"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "flag",
          "locale",
          "language",
          dgettext("help", "language flag"),
          dgettext("help", "change my flag"),
          "cs language",
          dgettext("help", "channel language"),
          "bot language",
          dgettext("help", "bot language")
        ],
        icon: :icon_globe,
        description:
          dgettext(
            "help",
            "The flag in front of a nickname is the language that person uses the chat in. " <>
              "Yours is the language you pick under Start ▸ Language."
          ),
        see_also: [
          "feature-character-portraits",
          "ui-start-menu",
          "ui-nicklist",
          "cmd-cs",
          "chanserv-ui",
          "bot-command",
          "channel-categories"
        ]
      },
      %{
        id: "feature-nick-colors",
        title: dgettext("help", "Nick Colors"),
        category: dgettext("help", "Contacts & Notify"),
        keywords: [
          dgettext("help", "nick colors"),
          dgettext("help", "color override"),
          "palette",
          "colour"
        ],
        icon: :icon_dialog_nick_colors,
        description:
          dgettext("help", "Assign a fixed color to a nickname, overriding the automatic one."),
        see_also: ["feature-address-book"]
      },
      %{
        id: "feature-highlight-words",
        title: dgettext("help", "Highlight Words"),
        category: dgettext("help", "Contacts & Notify"),
        keywords: ["highlight", "mention", "alert", "notification", "flash"],
        icon: :icon_dialog_highlight,
        description:
          dgettext(
            "help",
            "Configure words that trigger visual and audio alerts when mentioned in chat."
          )
      },
      %{
        id: "feature-url-catcher",
        title: dgettext("help", "URL Catcher"),
        category: dgettext("help", "Chat Display"),
        keywords: ["url", "link", "catcher", "preview", "web"],
        icon: :icon_dialog_url,
        description:
          dgettext(
            "help",
            "View and manage URLs shared across all channels with standards-based link previews."
          ),
        see_also: ["feature-link-previews"]
      },
      %{
        id: "feature-link-previews",
        title: dgettext("help", "Link Previews"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "url",
          "link",
          "preview",
          "card",
          "markdown",
          "image",
          "description",
          "open graph",
          "schema.org",
          "oembed",
          "rss"
        ],
        icon: :icon_dialog_url,
        description:
          dgettext(
            "help",
            "A link pasted in a conversation gets a card under the message — source, headline, byline, image and summary. RSS cards use the same renderer, enriched with feed metadata when the publisher page is thin."
          ),
        see_also: ["feature-url-catcher", "bot-rss"]
      },
      %{
        id: "feature-message-attachments",
        title: dgettext("help", "Message Attachments"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          dgettext("help", "attachments"),
          dgettext("help", "files"),
          dgettext("help", "upload"),
          dgettext("help", "download"),
          dgettext("help", "signed URL"),
          dgettext("help", "video"),
          dgettext("help", "player")
        ],
        icon: :icon_file_send,
        description:
          dgettext(
            "help",
            "Attach uploaded files to channel and private messages, play their sound and video in the message, and download them through authorized links."
          ),
        see_also: ["feature-voice-messages", "ui-hex-radio"]
      },
      %{
        id: "feature-voice-messages",
        title: dgettext("help", "Voice Messages"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          dgettext("help", "voice"),
          dgettext("help", "recording"),
          dgettext("help", "microphone"),
          dgettext("help", "audio"),
          dgettext("help", "record")
        ],
        icon: :icon_microphone,
        description:
          dgettext(
            "help",
            "Record up to a minute of audio with the microphone button beside the message input. It is sent at once as a separate message, plays inline and shows its length."
          ),
        see_also: ["feature-message-attachments"]
      },
      %{
        id: "feature-ignore-list",
        title: dgettext("help", "Ignore List"),
        category: dgettext("help", "Contacts & Notify"),
        keywords: ["ignore", "block", "silence", "mute", "filter", "hide", "unignore"],
        icon: :icon_dialog_ignore,
        description:
          dgettext(
            "help",
            "Manage your ignore list to hide messages and actions from specific users."
          )
      },
      %{
        id: "feature-channel-central",
        title: dgettext("help", "Channel Central"),
        category: dgettext("help", "Channel Settings"),
        keywords: [
          dgettext("help", "channel central"),
          dgettext("help", "channel info"),
          dgettext("help", "channel settings"),
          "modes",
          "bans",
          dgettext("help", "ban exceptions"),
          dgettext("help", "invite exceptions"),
          "chanserv",
          "registration tab",
          "access lists",
          dgettext("help", "access lists tab"),
          "tabs"
        ],
        icon: :icon_dialog_channel_central,
        description:
          dgettext(
            "help",
            "View and manage channel settings, bans, exceptions, and modes in one dialog."
          ),
        see_also: ["chanserv-ui", "chanserv", "chanserv-register", "chanserv-access"]
      },
      %{
        id: "feature-ban-exceptions",
        title: dgettext("help", "Ban Exceptions (+e)"),
        category: dgettext("help", "Channel Settings"),
        keywords: [
          dgettext("help", "ban exception"),
          dgettext("help", "ban exempt"),
          "exception",
          "exempt",
          dgettext("help", "bypass ban"),
          "+e"
        ],
        icon: :icon_tab_exceptions,
        description:
          dgettext(
            "help",
            "Allow specific users to bypass channel bans using ban exception masks."
          )
      },
      %{
        id: "feature-invite-exceptions",
        title: dgettext("help", "Invite Exceptions (+I)"),
        category: dgettext("help", "Channel Settings"),
        keywords: [
          dgettext("help", "invite exception"),
          dgettext("help", "invite exempt"),
          dgettext("help", "invite bypass"),
          "+I",
          dgettext("help", "invite-only bypass")
        ],
        icon: :icon_tab_exceptions,
        description:
          dgettext(
            "help",
            "Allow specific users to join invite-only channels without an explicit invitation."
          )
      },
      %{
        id: "feature-channel-invite-link",
        title: dgettext("help", "Channel Invite Link"),
        category: dgettext("help", "Channel Settings"),
        keywords: [
          dgettext("help", "invite link"),
          dgettext("help", "share channel"),
          "link",
          "share",
          "slug",
          dgettext("help", "revoke link")
        ],
        icon: :icon_btn_link,
        description:
          dgettext(
            "help",
            "Copy a public address for a channel that shows what the room is and who invited you."
          )
      },
      %{
        id: "feature-channel-invites",
        title: dgettext("help", "Channel Invites"),
        category: dgettext("help", "Channel Settings"),
        keywords: [
          "invite",
          dgettext("help", "channel invite"),
          dgettext("help", "invite dialog"),
          dgettext("help", "invite to channel"),
          dgettext("help", "send invite"),
          dgettext("help", "auto-join on invite"),
          dgettext("help", "invite expiration"),
          "invite-only",
          "knock",
          dgettext("help", "invite link")
        ],
        icon: :icon_dialog_invite,
        description:
          dgettext(
            "help",
            "Send, receive, and manage channel invitations with optional auto-join on invite."
          )
      },
      %{
        id: "feature-search",
        title: dgettext("help", "Search"),
        category: dgettext("help", "Channel Settings"),
        keywords: [
          "search",
          "find",
          "ctrl+shift+f",
          dgettext("help", "Edit menu"),
          dgettext("help", "text search"),
          "highlight",
          "regex",
          dgettext("help", "case sensitive"),
          dgettext("help", "history search")
        ],
        icon: :icon_btn_search,
        description:
          dgettext(
            "help",
            "Find text in the current channel using search with regex and case-sensitive options."
          )
      },
      %{
        id: "feature-perform",
        title: dgettext("help", "Perform / Auto-Commands"),
        category: dgettext("help", "Automation"),
        keywords: [
          "perform",
          "auto-commands",
          dgettext("help", "auto commands"),
          dgettext("help", "on connect"),
          dgettext("help", "perform list"),
          dgettext("help", "perform window"),
          dgettext("help", "auto execute")
        ],
        icon: :icon_dialog_perform,
        description:
          dgettext(
            "help",
            "Configure the commands that run automatically when you connect."
          ),
        see_also: ["cmd-perform", "feature-auto-join-channels", "feature-auto-reconnect"]
      },
      %{
        id: "feature-auto-reconnect",
        title: dgettext("help", "Auto-Reconnect"),
        category: dgettext("help", "Connection"),
        keywords: [
          "reconnect",
          "auto-reconnect",
          dgettext("help", "auto reconnect"),
          "disconnect",
          dgettext("help", "connection lost"),
          "retry",
          "backoff"
        ],
        icon: :icon_retry,
        description:
          dgettext(
            "help",
            "Automatically reconnect to the server when the connection is lost with exponential backoff."
          )
      },
      %{
        id: "feature-notices",
        title: dgettext("help", "Notices"),
        category: dgettext("help", "Notifications & Sounds"),
        keywords: [
          "notice",
          "send notice",
          "context menu",
          "notification",
          "announce",
          dgettext("help", "lightweight message")
        ],
        icon: :icon_megaphone,
        description:
          dgettext(
            "help",
            "Lightweight messages used for server announcements and automated responses."
          )
      },
      %{
        id: "feature-flood-protection",
        title: dgettext("help", "Flood Protection"),
        category: dgettext("help", "Notifications & Sounds"),
        keywords: [
          "flood",
          "spam",
          "duplicate",
          "auto-ignore",
          "protection",
          "anti-spam",
          dgettext("help", "rate limit")
        ],
        icon: :icon_dialog_flood,
        description:
          dgettext(
            "help",
            "Protect against message flooding with rate limiting and automatic ignore rules."
          )
      },
      %{
        id: "feature-desktop-notifications",
        title: dgettext("help", "Desktop Notifications"),
        category: dgettext("help", "Notifications & Sounds"),
        keywords: [
          dgettext("help", "desktop notification"),
          "notification",
          "notify",
          "permission",
          "blocked",
          dgettext("help", "background tab")
        ],
        icon: :icon_megaphone,
        description:
          dgettext(
            "help",
            "Raise a system notification for a conversation you are not looking at, per event."
          )
      },
      %{
        id: "feature-closed-app-notifications",
        title: dgettext("help", "Notifications With the Chat Closed"),
        category: dgettext("help", "Notifications & Sounds"),
        keywords: [
          "push",
          dgettext("help", "web push"),
          dgettext("help", "closed tab"),
          dgettext("help", "per device"),
          "offline",
          "vapid"
        ],
        icon: :icon_megaphone,
        description:
          dgettext(
            "help",
            "Be told about a private message or a mention after every tab is closed, on this device only."
          )
      },
      %{
        id: "feature-sounds",
        title: dgettext("help", "Sounds"),
        category: dgettext("help", "Notifications & Sounds"),
        keywords: [
          "sounds",
          "sound",
          "audio",
          "beep",
          "ding",
          "alert",
          "chime",
          dgettext("help", "notification sound"),
          dgettext("help", "desktop notification")
        ],
        icon: :icon_dialog_sound,
        description:
          dgettext(
            "help",
            "Configure sound notifications for events like mentions, private messages, and joins."
          )
      },
      %{
        id: "feature-mute",
        title: dgettext("help", "Mute"),
        category: dgettext("help", "Notifications & Sounds"),
        keywords: ["mute", "unmute", "silence", dgettext("help", "sound off"), "quiet"],
        icon: :icon_mute,
        description:
          dgettext("help", "Mute all sounds globally or per-channel to silence notifications.")
      },
      %{
        id: "feature-typing-indicator",
        title: dgettext("help", "Typing Indicator"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          "typing",
          "indicator",
          dgettext("help", "is typing"),
          dgettext("help", "pm typing")
        ],
        icon: :icon_chat,
        description:
          dgettext("help", "See when someone is typing a message in a private conversation.")
      },
      %{
        id: "feature-aliases",
        title: dgettext("help", "Aliases"),
        category: dgettext("help", "Automation"),
        keywords: [
          "alias",
          "aliases",
          "shortcut",
          "macro",
          "expansion",
          "scripting",
          dgettext("help", "timers dialog")
        ],
        icon: :icon_dialog_alias,
        description:
          dgettext(
            "help",
            "Create custom command shortcuts that expand into one or more commands with variable support."
          )
      },
      %{
        id: "feature-timers",
        title: dgettext("help", "Timers"),
        category: dgettext("help", "Automation"),
        keywords: [
          "timer",
          "timers",
          "schedule",
          "delay",
          "repeat",
          "interval",
          dgettext("help", "timers dialog"),
          "open_timers_dialog",
          dgettext("help", "tools menu"),
          dgettext("help", "toolbar options"),
          dgettext("help", "session-only")
        ],
        icon: :icon_btn_timers,
        description:
          dgettext(
            "help",
            "Schedule commands to execute after a delay or repeat at regular intervals."
          )
      },
      %{
        id: "feature-custom-menus",
        title: dgettext("help", "Custom Menus"),
        category: dgettext("help", "Automation"),
        keywords: [
          dgettext("help", "custom menu"),
          "popup",
          dgettext("help", "context menu"),
          "right-click",
          dgettext("help", "nicklist menu"),
          dgettext("help", "channel menu"),
          dgettext("help", "chat menu")
        ],
        icon: :icon_dialog_custom_menus,
        description:
          dgettext(
            "help",
            "Add custom items to right-click context menus for quick access to commands."
          )
      },
      %{
        id: "feature-display-settings",
        title: dgettext("help", "Display Settings"),
        category: dgettext("help", "Settings & Preferences"),
        keywords: [
          "display",
          "toolbar",
          "conversations",
          "switchbar",
          dgettext("help", "status bar"),
          dgettext("help", "compact mode"),
          dgettext("help", "line shading")
        ],
        icon: :icon_tab_display,
        description:
          dgettext(
            "help",
            "Customize which interface elements are visible and toggle compact display mode."
          )
      },
      %{
        id: "feature-key-bindings",
        title: dgettext("help", "Key Bindings"),
        category: dgettext("help", "Settings & Preferences"),
        keywords: [
          dgettext("help", "key bindings"),
          "keybindings",
          dgettext("help", "keyboard shortcuts"),
          dgettext("help", "customize shortcuts"),
          "rebind",
          "shortcut"
        ],
        icon: :icon_dialog_cheatsheet,
        description:
          dgettext("help", "Customize keyboard shortcuts by rebinding keys to different actions.")
      },
      %{
        id: "feature-autorespond",
        title: dgettext("help", "Auto-Respond"),
        category: dgettext("help", "Automation"),
        keywords: [
          "auto-respond",
          "autorespond",
          dgettext("help", "auto greet"),
          "trigger",
          "event",
          "timers",
          dgettext("help", "join greet"),
          "welcome"
        ],
        icon: :icon_dialog_auto_respond,
        description:
          dgettext(
            "help",
            "Configure automatic responses triggered by events like user joins or keyword matches."
          )
      },
      %{
        id: "feature-interactive-elements",
        title: dgettext("help", "Interactive Chat Elements"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "interactive",
          "clickable",
          "hover",
          "tooltip",
          dgettext("help", "hover card"),
          dgettext("help", "channel click"),
          dgettext("help", "nick click"),
          dgettext("help", "url hover"),
          dgettext("help", "link preview")
        ],
        icon: :icon_community,
        description:
          dgettext(
            "help",
            "Clickable nicknames, channels, and URLs, with hover cards and a preview card under any message carrying a link."
          ),
        see_also: ["feature-session-cards", "feature-message-layout"]
      },
      %{
        id: "feature-session-cards",
        title: dgettext("help", "Cards in the Conversation"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "p2p",
          "lobby",
          "arcade",
          "invite",
          "session",
          "card",
          "revoked",
          dgettext("help", "session card"),
          dgettext("help", "game link"),
          dgettext("help", "p2p request")
        ],
        icon: :icon_p2p,
        description:
          dgettext(
            "help",
            "A room somebody opened — a channel, a conference, a space, a P2P session, " <>
              "a match — appears in the conversation as a card that reads the room as you " <>
              "scroll past it. Live, it says who is inside and offers Join, which opens a " <>
              "tab of its own, and Copy link. Ended, it loses the way in and becomes the " <>
              "record: when it stopped, how long it ran and how many were in it. It " <>
              "offers nothing further, because you are reading it in the chat and that is " <>
              "where any way on would have led — the one exception is a match, which " <>
              "still offers the game, since a game is somewhere else. A match somebody " <>
              "already took says so rather than reading as broken, and a revoked link " <>
              "stays as a card that explains itself instead of leaving a bare address " <>
              "behind."
          ),
        see_also: [
          "feature-interactive-elements",
          "feature-message-layout",
          "feature-share-revoke"
        ]
      },
      %{
        id: "feature-message-layout",
        title: dgettext("help", "Message Layout"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "nick",
          "layout",
          "timestamp",
          "readability",
          "date",
          dgettext("help", "message format"),
          dgettext("help", "continuous paper")
        ],
        icon: :icon_tab_nicklist,
        description:
          dgettext(
            "help",
            "The conversation is printed like continuous printer paper: lines in a row from one person share one name and one stripe, and a perforation with the date marks where a new day starts."
          ),
        see_also: ["feature-session-cards"]
      },
      %{
        id: "feature-copy",
        title: dgettext("help", "Right-Click Copy"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "copy",
          "clipboard",
          "right-click",
          dgettext("help", "context menu"),
          "select",
          "text"
        ],
        icon: :icon_copy,
        description:
          dgettext(
            "help",
            "Copy message text to the clipboard using the right-click context menu."
          )
      },
      %{
        id: "feature-paste-dialog",
        title: dgettext("help", "Multi-Line Paste Dialog"),
        category: dgettext("help", "Chat Input"),
        keywords: ["paste", "multiline", "flood", "confirmation", "send"],
        icon: :icon_dialog_paste,
        description:
          dgettext(
            "help",
            "Review and confirm multi-line pastes before sending to prevent accidental flooding."
          )
      },
      %{
        id: "feature-char-counter",
        title: dgettext("help", "Character Counter"),
        category: dgettext("help", "Chat Input"),
        keywords: ["character", "counter", "limit", "length", "input"],
        icon: :icon_notepad,
        description:
          dgettext(
            "help",
            "See how many characters remain before reaching the message length limit."
          )
      },
      %{
        id: "feature-quit-message",
        title: dgettext("help", "Quit Messages"),
        category: dgettext("help", "Users & Identity"),
        keywords: ["quit", "disconnect", "message", "goodbye", "leaving"],
        icon: :icon_close,
        description:
          dgettext(
            "help",
            "Customize the message displayed to others when you disconnect from the server."
          )
      },
      %{
        id: "feature-away-reply",
        title: dgettext("help", "Away Auto-Reply"),
        category: dgettext("help", "Users & Identity"),
        keywords: ["away", "auto-reply", "automatic", "reply", "pm", "message"],
        icon: :icon_clock,
        description:
          dgettext("help", "Automatically reply to private messages when you are marked as away.")
      },
      %{
        id: "feature-where-you-left-off",
        title: dgettext("help", "Where You Left Off"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          dgettext("help", "new messages"),
          dgettext("help", "unread line"),
          dgettext("help", "first unread"),
          "divider",
          "marker"
        ],
        icon: :icon_btn_down,
        description:
          dgettext(
            "help",
            "A rule across the conversation showing where you stopped reading, and a button that jumps to it."
          )
      },
      %{
        id: "feature-mentions",
        title: dgettext("help", "Mentions"),
        category: dgettext("help", "Notifications & Sounds"),
        keywords: [
          "mention",
          "mentions",
          dgettext("help", "named you"),
          dgettext("help", "mention badge"),
          dgettext("help", "highlight word")
        ],
        icon: :icon_megaphone,
        description:
          dgettext(
            "help",
            "Count and list the messages that wrote your nickname, and jump back to any of them."
          )
      },
      %{
        id: "feature-reactions",
        title: dgettext("help", "Reacting to a Message"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          dgettext("help", "reaction"),
          "react",
          "emoji",
          dgettext("help", "thumbs up"),
          dgettext("help", "long press")
        ],
        icon: :icon_heart,
        description:
          dgettext(
            "help",
            "Answer a message with one click, without writing anything and without notifying anyone."
          )
      },
      %{
        id: "feature-saved-messages",
        title: dgettext("help", "Saving a Message"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          "save",
          "saved",
          "bookmark",
          dgettext("help", "save for later"),
          dgettext("help", "saved messages"),
          dgettext("help", "keep a message")
        ],
        icon: :icon_btn_star,
        description:
          dgettext(
            "help",
            "Keep a message where you can find it after it has scrolled away, privately."
          ),
        see_also: ["ui-saved-window", "feature-search"]
      },
      %{
        id: "feature-server-emoji",
        title: dgettext("help", "Server Emoji"),
        category: dgettext("help", "Chat Input"),
        keywords: [
          "emoji",
          "custom",
          dgettext("help", "server emoji"),
          dgettext("help", "custom emoji"),
          dgettext("help", "emoji name")
        ],
        icon: :icon_fmt_emoji,
        description:
          dgettext(
            "help",
            "Pictures this server answers to by name, written between two colons and added by administrators."
          ),
        see_also: ["feature-emoji", "feature-reactions"]
      },
      %{
        id: "feature-emoji",
        title: dgettext("help", "Emoji Picker"),
        category: dgettext("help", "Chat Input"),
        keywords: ["emoji", "smiley", "picker", "unicode", "emoticon"],
        icon: :icon_heart,
        description:
          dgettext("help", "Browse and insert emoji into your messages using the emoji picker.")
      },
      %{
        id: "feature-autocomplete",
        title: dgettext("help", "Autocomplete"),
        category: dgettext("help", "Chat Input"),
        keywords: [
          "autocomplete",
          "auto-complete",
          dgettext("help", "tab complete"),
          dgettext("help", "command palette"),
          dgettext("help", "fuzzy search"),
          dgettext("help", "nick completion"),
          dgettext("help", "channel completion")
        ],
        icon: :icon_btn_search,
        description:
          dgettext(
            "help",
            "Tab-complete nicknames, commands, channels, and emoji with fuzzy matching."
          )
      },
      %{
        id: "feature-command-syntax-tooltip",
        title: dgettext("help", "Command Syntax Tooltip"),
        category: dgettext("help", "Chat Input"),
        keywords: [
          "syntax",
          "tooltip",
          dgettext("help", "command help"),
          "parameter",
          "hint",
          "inline help",
          "mode helper"
        ],
        icon: :icon_code,
        description:
          dgettext("help", "See command syntax and parameter hints as you type slash commands.")
      },
      %{
        id: "feature-smart-input",
        title: dgettext("help", "Smart Input"),
        category: dgettext("help", "Chat Input"),
        keywords: [
          dgettext("help", "smart input"),
          "textarea",
          "multiline",
          "placeholder",
          "expand",
          dgettext("help", "input box")
        ],
        icon: :icon_terminal,
        description:
          dgettext(
            "help",
            "Auto-expanding input box with multi-line support and contextual placeholders."
          )
      },
      %{
        id: "feature-cheatsheet",
        title: dgettext("help", "Shortcut Cheatsheet"),
        category: dgettext("help", "User Interface"),
        keywords: [
          "cheatsheet",
          dgettext("help", "cheat sheet"),
          dgettext("help", "shortcut list"),
          dgettext("help", "keyboard reference"),
          dgettext("help", "quick reference")
        ],
        icon: :icon_dialog_cheatsheet,
        description:
          dgettext(
            "help",
            "Quick reference overlay showing all keyboard shortcuts, opened with Ctrl+Shift+/."
          )
      },
      %{
        id: "feature-context-menus",
        title: dgettext("help", "Context Menus"),
        category: dgettext("help", "Settings & Preferences"),
        keywords: [
          dgettext("help", "context menu"),
          "right-click",
          dgettext("help", "right click"),
          "popup menu",
          dgettext("help", "nick menu"),
          dgettext("help", "url menu"),
          dgettext("help", "channel menu"),
          "message menu",
          dgettext("help", "conversations menu"),
          dgettext("help", "mute channel"),
          dgettext("help", "last seen"),
          "whowas",
          dgettext("help", "user lookup"),
          "deop",
          "devoice",
          dgettext("help", "channel mute"),
          dgettext("help", "moderation")
        ],
        icon: :icon_dialog_custom_menus,
        description:
          dgettext(
            "help",
            "Right-click context menus for nicknames, messages, URLs, channels, and conversations."
          )
      },
      %{
        id: "feature-enhanced-history",
        title: dgettext("help", "Enhanced History"),
        category: dgettext("help", "Chat Input"),
        keywords: [
          "history",
          "ctrl+up",
          "ctrl+down",
          "ctrl+r",
          dgettext("help", "reverse search"),
          "draft",
          "persistence",
          dgettext("help", "account history")
        ],
        icon: :icon_backup,
        description:
          dgettext(
            "help",
            "Navigate command history with Ctrl+Up/Down and search with Ctrl+R. Drafts persist per channel."
          )
      },
      %{
        id: "feature-contextual-tips",
        title: dgettext("help", "Contextual Tips"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "tips",
          "contextual",
          "toast",
          "hint",
          dgettext("help", "progressive disclosure")
        ],
        icon: :icon_lightbulb,
        description:
          dgettext(
            "help",
            "Helpful tips that appear contextually to guide you through features as you use them."
          )
      },
      %{
        id: "feature-unread-indicators",
        title: dgettext("help", "Unread Indicators"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "unread",
          "badge",
          "indicator",
          "conversations",
          "count",
          "mention",
          "highlight",
          "muted",
          "disconnected"
        ],
        icon: :icon_document_alert,
        description:
          dgettext(
            "help",
            "Unread message badges on tabs and conversations showing message and mention counts."
          )
      },
      %{
        id: "feature-kick-notifications",
        title: dgettext("help", "Kick Notifications"),
        category: dgettext("help", "Chat Display"),
        keywords: ["kick", "kicked", "expelled", "dialog", "notification"],
        icon: :icon_dialog_kick,
        description:
          dgettext(
            "help",
            "Dialog notification when you are kicked from a channel with the reason and rejoin option."
          )
      },
      %{
        id: "feature-copy-feedback",
        title: dgettext("help", "Copy Feedback"),
        category: dgettext("help", "Chat Display"),
        keywords: [
          "copy",
          "clipboard",
          "toast",
          "copied",
          "settings",
          "saved"
        ],
        icon: :icon_copy,
        description:
          dgettext(
            "help",
            "Visual toast confirmation when text or settings are copied to the clipboard."
          )
      },
      %{
        id: "feature-status-bar",
        title: dgettext("help", "Status Bar"),
        category: dgettext("help", "User Interface"),
        keywords: [
          dgettext("help", "status bar"),
          "lag",
          "clock",
          "connection",
          "mute",
          "notify",
          "buddy",
          dgettext("help", "channel info")
        ],
        icon: :icon_tab_status,
        description:
          dgettext(
            "help",
            "Bar showing your live session: active call or P2P session, online buddies, lag indicator, clock, and mute state. Who you are and what you are reading are named in the chat window's title bar."
          )
      },
      %{
        id: "feature-lag-indicator",
        title: dgettext("help", "Lag Indicator"),
        category: dgettext("help", "Connection"),
        keywords: [
          "lag",
          "latency",
          "ping",
          "pong",
          "network",
          "delay",
          "timeout"
        ],
        icon: :icon_status_signal,
        description:
          dgettext(
            "help",
            "Real-time latency indicator in the status bar showing network delay to the server."
          )
      },
      %{
        id: "feature-connection-states",
        title: dgettext("help", "Connection States"),
        category: dgettext("help", "Connection"),
        keywords: [
          "connection",
          "connected",
          "disconnected",
          "reconnecting",
          "connecting",
          "banner",
          "overlay"
        ],
        icon: :icon_websocket,
        description:
          dgettext(
            "help",
            "Visual indicators for connection status including banners, overlays, and status bar changes."
          )
      },
      %{
        id: "feature-channel-events",
        title: dgettext("help", "Channel Events"),
        category: dgettext("help", "Channel Settings"),
        keywords: [
          "event",
          "events",
          dgettext("help", "schedule"),
          dgettext("help", "calendar"),
          dgettext("help", "meet up"),
          dgettext("help", "going")
        ],
        icon: :icon_clock,
        description:
          dgettext(
            "help",
            "Agree to do something at a time, say whether you are coming, and be reminded before it starts."
          ),
        see_also: ["cmd-event", "feature-closed-app-notifications"]
      },
      %{
        id: "feature-threads",
        title: dgettext("help", "Threads"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          "thread",
          "threads",
          "replies",
          dgettext("help", "reply count"),
          dgettext("help", "open thread"),
          dgettext("help", "read replies together")
        ],
        icon: :icon_chat,
        description:
          dgettext(
            "help",
            "Read every reply to a message together, without taking any of them out of the room."
          ),
        see_also: ["feature-message-reply", "feature-saved-messages"]
      },
      %{
        id: "feature-message-reply",
        title: dgettext("help", "Message Reply"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          "reply",
          "quote",
          "respond",
          "responder",
          dgettext("help", "reply to"),
          dgettext("help", "quote message")
        ],
        icon: :icon_chat,
        description:
          dgettext(
            "help",
            "Reply to specific messages with quoted context for threaded conversations."
          ),
        see_also: ["feature-threads", "feature-message-edit"]
      },
      %{
        id: "feature-message-edit",
        title: dgettext("help", "Message Edit"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          "edit",
          "edited",
          "modify",
          "correct",
          "typo",
          dgettext("help", "fix message")
        ],
        icon: :icon_btn_edit,
        description:
          dgettext("help", "Edit your recently sent messages to fix typos or update content.")
      },
      %{
        id: "feature-message-delete",
        title: dgettext("help", "Message Delete"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          "delete",
          "remove",
          dgettext("help", "message removed"),
          dgettext("help", "soft delete")
        ],
        icon: :icon_dialog_delete,
        description:
          dgettext(
            "help",
            "Delete your own messages with a soft-delete that shows a removal notice."
          )
      },
      %{
        id: "feature-audio-call",
        title: dgettext("help", "Audio Call"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "audio",
          "call",
          "voice",
          "mute",
          "p2p"
        ],
        icon: :icon_microphone,
        description:
          dgettext(
            "help",
            "Make peer-to-peer audio calls with mute controls and quality indicators."
          )
      },
      %{
        id: "feature-video-call",
        title: dgettext("help", "Video Call"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "video",
          "call",
          "camera",
          "pip",
          "picture-in-picture",
          "p2p"
        ],
        icon: :icon_camera,
        description:
          dgettext(
            "help",
            "Make video calls with camera controls, picture-in-picture, and quality settings. " <>
              "See also: P2P Session."
          ) <>
            " " <>
            dgettext(
              "help",
              "The call controls — microphone, camera, screen share, reactions, Devices and the Leave button — are in a dark bar at the bottom of the video. The bar fades shortly after the pointer leaves the video and comes back when you point at it. Devices chooses the microphone, camera and speaker. The End P2P session button at the top right closes the whole session, not only the call."
            ) <>
            " " <>
            dgettext(
              "help",
              "In a mini window the bar keeps the microphone, camera, screen share, statistics, expand and Leave, and your own camera steps aside to leave the picture to the other person."
            )
      },
      %{
        id: "feature-channel-conference",
        title: dgettext("help", "Channel Conference"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "conference",
          "group call",
          "channel call",
          "sfu",
          "pre-join",
          "devices",
          "receive-only",
          "recovery",
          "reactions",
          "screen share",
          "moderation",
          "statistics",
          "raise hand",
          "requests to speak",
          "compact"
        ],
        icon: :icon_conference,
        description:
          dgettext(
            "help",
            "Join a channel-scoped audio/video conference. Group Call in the channel toolbar opens the room and posts a card in the channel carrying its address; everyone goes in through that card, including whoever opened it. If a conference is already running, Group Call starts no second one — it writes that room's card again at the bottom of the channel, so the door is where you are reading instead of somewhere up the scrollback. Press it twice in a row and you get one card, because the second press has nothing to bring down. Following the address opens the antechamber in a browser tab of its own: a camera preview, the microphone/camera/speaker pickers, and who is already inside. Join call puts you in; Cancel closes it, and whichever way you leave the antechamber it remembers how you left the microphone and camera set for next time. Inside there are layout controls, participant moderation and live statistics. Moderation follows channel permissions: half-operators and above can moderate lower-ranked participants."
          ) <>
            " " <>
            dgettext(
              "help",
              "Moderators find the room-wide actions in the Moderation menu at the top right of the conference: lock the room, mute everyone ranked below you, turn off their cameras, and end the call for everyone."
            ) <>
            " " <>
            dgettext(
              "help",
              "In the channel, the Group Call button says when a room is in progress, full or locked, and the ⓘ beside it shows who is inside. In People, each participant's ⋯ menu can focus or pin them; moderators can also mute them, turn off their camera, stop their screen share, or remove them from the conference and ban them from the channel."
            ) <>
            " " <>
            dgettext(
              "help",
              "Opening a conference or joining one takes a registered nickname, identified with NickServ, that is a member of the channel."
            ) <>
            " " <>
            dgettext(
              "help",
              "Muted and want to say something? Raise your hand: moderators see it under Requests to speak in People, and allowing you to speak turns your microphone back on."
            ) <>
            " " <>
            dgettext(
              "help",
              "Everyone in the call sees a hand on your picture until you lower it or are allowed to speak."
            ) <>
            " " <>
            dgettext(
              "help",
              "The compact button shrinks the conference to a small window that keeps the microphone, camera, expand and Leave, so the call stays with you while you look at something else."
            ),
        see_also: [
          "feature-conference-tab",
          "feature-conference-share",
          "feature-media-devices",
          "feature-call-quality",
          "ui-conversations"
        ]
      },
      %{
        id: "feature-conference-tab",
        title: dgettext("help", "Conference in Its Own Tab"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "conference",
          "tab",
          "window",
          "browser",
          "close",
          "reconnect",
          "rejoin",
          "push to talk",
          "shortcuts"
        ],
        icon: :icon_conference,
        description:
          dgettext(
            "help",
            "A conference always runs in a browser tab of its own, so the call gets the whole window and the chat stays the chat. While it is over there the chat says so along the bottom of its window — a readout and not a door, because the card in the conversation is the way in, and there is no Leave beside it either: you leave a call from the screen that is in it. Ctrl+Shift with the arrow keys works inside that tab: Up for the microphone, Left for the camera, Right for the layout, Down to move the focus; Ctrl+Shift+Q leaves. Closing the tab is not leaving either: the room keeps you for the reconnection window, and reopening the address puts you straight back in. Only Leave, which asks first, actually ends your part in the call — and being removed from the channel ends it for you."
          ) <>
            " " <>
            dgettext(
              "help",
              "The call controls — microphone, camera, screen share, raised hand, reactions and the Leave button — are in a dark bar at the bottom of the video. The bar fades shortly after the pointer leaves the video, and it comes back when you point at the video or press Tab. On a touch screen it is always visible. In the automatic layout, when there is exactly one other video in the call, it fills the stage and your own camera moves to a corner. When you are alone, your camera fills the stage until someone joins."
            ) <>
            " " <>
            dgettext(
              "help",
              "Push-to-talk: while your microphone is off, hold Ctrl+Shift+Z to talk, and it goes quiet again as soon as you let go."
            ) <>
            " " <>
            dgettext(
              "help",
              "If the tab loses the server, the status at the top says Reconnecting to the server… and the call controls wait until it is back."
            ),
        see_also: ["feature-channel-conference", "feature-conference-share"]
      },
      %{
        id: "feature-conference-share",
        title: dgettext("help", "Sharing a Conference Link"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "share",
          "link",
          "invite",
          "url",
          "conference",
          "call",
          "paste",
          "card",
          "copy link"
        ],
        icon: :icon_btn_link,
        description:
          dgettext(
            "help",
            "Opening a conference already posts its card in the channel, and Share — in the antechamber before you join, and in the conference bar afterwards — opens a small window with that same address to paste anywhere else, next to Copy and Revoke. Opening it again shows the link you already have rather than minting a second one. Pasted into a conversation it draws a card instead of a bare address, and that card is the room as it is now: it counts who is inside and changes on its own as people come and go, with Join to go in and Copy link to pass it on. When the room finishes — or you revoke the link — the card stays and becomes the record of what happened: how long the conference ran and how many different people were in it, with the next thing you can still do instead of a button that no longer works. A P2P session says how long it lasted; a space and a solo game say neither, because a place has no beginning to measure from. The link carries which room it is and never permission to be in it: whoever follows it still has to be registered and a member of the channel, so a link is an invitation to a room you can already reach, not a way around the channel's door. Only a registered nickname can mint one."
          ),
        see_also: [
          "feature-channel-conference",
          "feature-conference-tab",
          "feature-share-revoke"
        ]
      },
      %{
        id: "feature-share-revoke",
        title: dgettext("help", "Undoing a Link You Shared"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "revoke",
          "undo",
          "unshare",
          "stop",
          "link",
          "share",
          "cancel"
        ],
        icon: :icon_close,
        description:
          dgettext(
            "help",
            "Revoke, beside the address in the Share link window, stops the link working. The room is untouched: whoever is already inside stays inside, and anyone who can reach it another way still can. Only the address dies. Asking to share the same room again hands you a new one, so a link you pasted in the wrong place is fixable rather than permanent. Share gives you one address per room rather than a fresh one per press, which is what makes revoking it a whole answer instead of closing one of several. Your own links are yours to revoke, and a channel operator can also revoke a link that leads into their channel."
          ),
        see_also: [
          "feature-conference-share",
          "feature-space-share",
          "feature-p2p-starting-room"
        ]
      },
      %{
        id: "feature-media-devices",
        title: dgettext("help", "Media Devices"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "device",
          "microphone",
          "camera",
          "speaker",
          "fallback"
        ],
        icon: :icon_devices,
        description:
          dgettext(
            "help",
            "Select and switch between microphones, cameras, and speakers during calls."
          )
      },
      %{
        id: "feature-call-quality",
        title: dgettext("help", "Call Quality"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "quality",
          "indicator",
          "bars"
        ],
        icon: :icon_quality_high,
        description:
          dgettext(
            "help",
            "Monitor call quality with real-time quality indicators. See also: Network Statistics."
          )
      },
      %{
        id: "feature-universal-lobby",
        title: dgettext("help", "P2P Session"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "lobby",
          "p2p lobby",
          "p2p",
          "everything",
          "concurrent",
          "call",
          "file",
          "game",
          "console",
          "tab"
        ],
        icon: :icon_p2p,
        description:
          dgettext(
            "help",
            "The P2P Session is the connection behind /p2p — one direct link between two " <>
              "people that hosts a call, file transfers and games all at the same time. " <>
              "It lives at an address of its own, and the console on that page operates " <>
              "every part of it: Call, Files, Games and Stats, all over the one " <>
              "connection. Ending any one activity never drops the others — Leave call " <>
              "stops the media and leaves the session standing, End P2P session ends " <>
              "the whole thing and asks first, and closing the tab gives you about " <>
              "half a minute to come back before the session closes itself. " <>
              "See also: P2P Sessions in Chat."
          )
      },
      %{
        id: "feature-p2p-in-chat",
        title: dgettext("help", "P2P Sessions in Chat"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "p2p",
          "session",
          "private message",
          "invite",
          "card",
          "decline",
          "tab",
          "call",
          "file",
          "game",
          "statistics",
          "status bar",
          "privacy"
        ],
        icon: :icon_p2p,
        description:
          dgettext(
            "help",
            "/p2p <nick>, or the P2P Session button in a private message, sends the " <>
              "request line into that conversation straight away. The line carries a card " <>
              "with the session's own address, and that card is the way in for both of " <>
              "you — the person who asked uses the same door as the person who was asked. " <>
              "Following it opens the session in a browser tab of its own, so the chat you " <>
              "were reading stays exactly where it is. The invited person can refuse " <>
              "instead: Decline sits beside the card and ends the invitation without " <>
              "entering anything. Asking again for a session you already have with that " <>
              "person is not a second session and not a refusal: the same card comes back " <>
              "to the bottom of the conversation, unless it is already the line there. " <>
              "You can have a session with more than one person at " <>
              "once, each in a tab of its own. The conversation IS the private message: " <>
              "session events (connected, file received, game results, who ended it) are " <>
              "saved into the PM history as P2P lines, and the PM tab shows a small P2P " <>
              "icon while the session is live. Once you have the session open somewhere, " <>
              "the chat's status bar says so and takes you back to that tab rather than " <>
              "opening a second one. " <>
              "See also: P2P Starting Room, P2P Session in Its Own Tab, Video Call, File " <>
              "Transfer, Private Messages."
          ) <>
            " " <>
            dgettext(
              "help",
              "The button says where the session stands — P2P Session · Pending, · Connecting or · Connected — and the ⓘ beside it opens a summary of the session, with Start, or Decline for an invitation you received."
            )
      },
      %{
        id: "feature-p2p-starting-room",
        title: dgettext("help", "P2P Starting Room"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "p2p",
          "starting room",
          "ready",
          "start",
          "host",
          "waiting",
          "devices",
          "microphone",
          "camera",
          "speaker",
          "preview",
          "privacy",
          "relay"
        ],
        icon: :icon_p2p,
        description:
          dgettext(
            "help",
            "Every P2P session opens in a starting room before anything is negotiated. It " <>
              "shows both of you and what each is still doing, a camera preview, and the " <>
              "microphone, camera and speaker you will use — plus Route and privacy, where " <>
              "you can force the connection through the relay. Press Ready when your " <>
              "devices are chosen. The person who sent the invite is the host and is the " <>
              "only one with Start, which stays disabled until both of you are ready: the " <>
              "connection is always offered by whoever invited, and the line under the " <>
              "roster says exactly who is being waited for. If the host cancels before " <>
              "starting, the session ends and any link to it stops working."
          ),
        see_also: ["feature-p2p-in-chat", "feature-p2p-tab"]
      },
      %{
        id: "feature-p2p-tab",
        title: dgettext("help", "P2P Session in Its Own Tab"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "p2p",
          "tab",
          "window",
          "browser",
          "share",
          "link",
          "another window",
          "moved"
        ],
        icon: :icon_p2p,
        description:
          dgettext(
            "help",
            "A P2P session always runs in a browser tab of its own — the chat has no " <>
              "window for one. The card in the private message is the door; following it " <>
              "gives the session the whole window and leaves the chat where it was. Share " <>
              "there mints a link you can paste anywhere; only the two people in the " <>
              "session can actually enter it. A session can only be live in one window at " <>
              "a time — opening it somewhere else moves it there, and the window that lost " <>
              "it says so and offers Bring it back here, which is why the chat offers a " <>
              "way to the tab you already have instead of a second one. Closing the tab is " <>
              "not ending the session; only End P2P session, which asks first, is final."
          ) <>
            " " <>
            dgettext(
              "help",
              "When a session ends, its tab says why and offers Back to chat, which brings " <>
                "you back to the chat where your private conversation is."
            ),
        see_also: ["feature-p2p-in-chat", "feature-p2p-starting-room"]
      },
      %{
        id: "feature-connection-diagram",
        title: dgettext("help", "Connection Diagram"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "connection",
          "diagram",
          "p2p",
          "webrtc",
          "status",
          "animation",
          "whois",
          "peer",
          "info",
          "browser"
        ],
        icon: :icon_p2p,
        description:
          dgettext(
            "help",
            "Animated visual diagram showing the bilateral P2P link with real-time status and peer info."
          )
      },
      %{
        id: "feature-network-stats",
        title: dgettext("help", "Network Statistics"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "network",
          "stats",
          "statistics",
          "telemetry",
          "latency",
          "rtt",
          "ping",
          "jitter",
          "packet loss",
          "bitrate",
          "bandwidth",
          "fps",
          "mos",
          "health",
          "webrtc"
        ],
        icon: :icon_status_signal,
        description:
          dgettext(
            "help",
            "The Stats section of a P2P session shows live connection health (a MOS score), latency, jitter, packet loss and capacity for the whole session, and, per tab, the call's audio and video, the game and the file transfer. See also: Call Quality, Connection Diagram."
          )
      },
      %{
        id: "feature-file-transfer",
        title: dgettext("help", "File Transfer"),
        category: dgettext("help", "P2P & Calls"),
        keywords: [
          "file",
          "transfer",
          "drag",
          "drop",
          "hash",
          "queue",
          "p2p"
        ],
        icon: :icon_file_send,
        description:
          dgettext(
            "help",
            "Send files directly to other users via peer-to-peer with drag-and-drop support. " <>
              "Picking a second file while one is still going queues it: the panel says so, " <>
              "and it starts on its own when the current transfer finishes. " <>
              "See also: P2P Session."
          )
      },
      %{
        id: "feature-privacy-settings",
        title: dgettext("help", "Privacy Settings"),
        category: dgettext("help", "Settings & Preferences"),
        keywords: [
          "privacy",
          "turn",
          "relay",
          "ip",
          "hide",
          "private mode",
          "privacy relay",
          "telemetry",
          "monitoring",
          "performance",
          "errors",
          "rum"
        ],
        icon: :icon_privacy,
        description:
          dgettext(
            "help",
            "Turn on the Privacy relay in a P2P session's starting room to hide your IP address from the other person."
          )
      },
      %{
        id: "feature-pm-persistence",
        title: dgettext("help", "PM Persistence"),
        category: dgettext("help", "Chat & Messaging"),
        keywords: [
          "pm",
          "private message",
          "persistence",
          "restore",
          "conversation",
          "reconnect",
          "auto-open",
          "recency"
        ],
        icon: :icon_p2p,
        description:
          dgettext(
            "help",
            "Private message conversations are restored automatically on reconnect, ordered by recency."
          )
      },
      %{
        id: "feature-auto-join-channels",
        title: dgettext("help", "Auto-Join Channels"),
        category: dgettext("help", "Channel Settings"),
        keywords: [
          "auto-join",
          "autojoin",
          "remember",
          "channel",
          "persistence",
          "rejoin",
          "reconnect",
          dgettext("help", "auto-join window"),
          dgettext("help", "channel key")
        ],
        icon: :icon_dialog_autojoin,
        description:
          dgettext(
            "help",
            "Channels are automatically remembered and rejoined when you reconnect."
          ),
        see_also: ["cmd-autojoin", "feature-perform", "cmd-join", "cmd-part"]
      },
      %{
        id: "feature-sessions",
        title: dgettext("help", "Signing In On Several Screens"),
        category: dgettext("help", "Users & Identity"),
        keywords: [
          "session",
          dgettext("help", "several screens"),
          dgettext("help", "multiple tabs"),
          dgettext("help", "another window"),
          dgettext("help", "phone and desktop"),
          "disconnect",
          "expired",
          dgettext("help", "end other sessions")
        ],
        icon: :icon_devices,
        description:
          dgettext(
            "help",
            "Use the same nickname on a desktop and a phone at once, and end the screens you are finished with."
          )
      },
      %{
        id: "feature-nick-expiry",
        title: dgettext("help", "Nick Expiration"),
        category: dgettext("help", "Users & Identity"),
        keywords: [
          dgettext("help", "nick expiry"),
          "expiration",
          "inactive",
          "purge",
          "window",
          "automatic",
          "freed",
          "released"
        ],
        icon: :icon_clock,
        description:
          dgettext(
            "help",
            "Registered nicknames expire after %{window} of inactivity and become available again.",
            window: TimeFormatter.days(NickExpiry.configured_expiration_days())
          )
      },
      %{
        id: "feature-admin-server-settings",
        title: dgettext("help", "Admin Server Settings"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "server settings",
          "configuration",
          dgettext("help", "server name"),
          "registration",
          "whowas",
          "max channels",
          "welcome message"
        ],
        icon: :icon_server,
        description:
          dgettext(
            "help",
            "Edit the server's name, description, welcome message, channel limit and registration policy."
          ),
        see_also: ["feature-admin-console", "cmd-admin-server"]
      },
      %{
        id: "feature-admin-audit-log",
        title: dgettext("help", "Admin Audit Log"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "audit log",
          "history",
          "who did what",
          "log"
        ],
        icon: :icon_notepad,
        description:
          dgettext(
            "help",
            "Read the administrative history, filtered by row count and by the admin who acted."
          ),
        see_also: ["feature-admin-console", "cmd-admin-log"]
      },
      %{
        id: "feature-admin-motd",
        title: dgettext("help", "Admin MOTD"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "motd",
          "message of the day",
          "setmotd",
          "clearmotd",
          "welcome"
        ],
        icon: :icon_notepad,
        description: dgettext("help", "Set, replace or clear the server's message of the day."),
        see_also: [
          "feature-admin-console",
          "cmd-motd",
          "cmd-setmotd",
          "cmd-clearmotd",
          "ui-message-of-the-day"
        ]
      },
      %{
        id: "feature-admin-turn",
        title: dgettext("help", "Admin TURN"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "turn",
          "relay",
          "webrtc",
          "allocations",
          "stats"
        ],
        icon: :icon_websocket,
        description: dgettext("help", "Read TURN relay statistics and active allocations."),
        see_also: ["feature-admin-console", "cmd-admin-turn", "feature-network-stats"]
      },
      %{
        id: "feature-admin-broadcast",
        title: dgettext("help", "Admin Broadcast"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "broadcast",
          "wallops",
          "announce",
          "announcement",
          "server message"
        ],
        icon: :icon_megaphone,
        description:
          dgettext("help", "Send a wallops to +w users or an announcement to everyone connected."),
        see_also: [
          "feature-admin-console",
          "feature-server-broadcasts",
          "cmd-wallops",
          "cmd-announce"
        ]
      },
      %{
        id: "feature-admin-danger-zone",
        title: dgettext("help", "Admin Danger Zone"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "danger zone",
          "nuke",
          "factory reset",
          "wipe",
          "reset server"
        ],
        icon: :icon_warning,
        description:
          dgettext(
            "help",
            "Preview and execute a full server wipe, guarded by typing the server name."
          ),
        see_also: ["feature-admin-console", "cmd-admin-nuke"]
      },
      %{
        id: "feature-admin-channels",
        title: dgettext("help", "Admin Channels"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "channels",
          dgettext("help", "channel delete"),
          dgettext("help", "channel purge"),
          "create",
          dgettext("help", "chanserv admin"),
          "access list",
          "transfer",
          "drop",
          "banlist"
        ],
        icon: :icon_channels,
        description:
          dgettext(
            "help",
            "Inspect, create, delete and purge channels, and administer their ChanServ registration."
          ),
        see_also: [
          "feature-admin-console",
          "feature-admin-users",
          "cmd-admin-channel",
          "cmd-admin-cs"
        ]
      },
      %{
        id: "feature-admin-users",
        title: dgettext("help", "Admin Users"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "users",
          dgettext("help", "user moderation"),
          dgettext("help", "user roles"),
          "ban",
          "unban",
          "kick",
          "mute",
          "unmute",
          "rename",
          dgettext("help", "nickserv admin"),
          "resetpass",
          "drop"
        ],
        icon: :icon_community,
        description:
          dgettext(
            "help",
            "Moderate users, manage accounts and roles, and run NickServ admin actions."
          ),
        see_also: [
          "feature-admin-console",
          "cmd-admin-user",
          "cmd-admin-ns",
          "channel-permissions"
        ]
      },
      %{
        id: "feature-admin-console",
        title: dgettext("help", "Admin Console"),
        category: dgettext("help", "Admin & Server"),
        keywords: [
          "admin",
          "console",
          "batch",
          "script",
          "commands",
          "bulk",
          "configure",
          "setup"
        ],
        icon: :icon_terminal,
        description:
          dgettext(
            "help",
            "Server administration is split into focused windows: users, channels, settings, the audit log, the MOTD, TURN, broadcasts and the danger zone. They are all in the Admin group of the Start menu. The Console runs those same commands as a script, one command per line, and every command starts with a slash."
          ),
        see_also: [
          "cmd-admin",
          "cmd-admin-server",
          "cmd-admin-user",
          "cmd-admin-channel",
          "cmd-admin-log",
          "cmd-admin-turn",
          "cmd-admin-nuke",
          "cmd-setmotd",
          "cmd-clearmotd",
          "feature-server-broadcasts",
          "ui-message-of-the-day"
        ]
      },
      %{
        id: "feature-game-match-link",
        title: dgettext("help", "Playing a Game with Somebody"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          dgettext("help", "match link"),
          dgettext("help", "play with someone"),
          "multiplayer",
          "match",
          "link",
          "invite",
          "share",
          "seat",
          "lobby"
        ],
        icon: :icon_protocol_p2p,
        description:
          dgettext(
            "help",
            "Open a game and choose Play with someone: it creates a match room and puts you in it as host. Share, inside the room, mints a link you can paste into any conversation. Whoever follows it takes the empty seat, and when you both press Ready the host's Start begins the game the link named — there is nothing to accept, because following the link was the agreement. You need a registered, identified nickname to create one, and so does whoever joins."
          ),
        see_also: ["feature-retro-games", "feature-game-match-full", "feature-p2p-starting-room"]
      },
      %{
        id: "feature-game-channels",
        title: dgettext("help", "Game Channels"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          dgettext("help", "game channel"),
          dgettext("help", "find a partner"),
          "#hex-pong",
          "#retro-games",
          "game_announce",
          "!ranking",
          "!challenge",
          "lfg",
          "challenge",
          "channel",
          "community"
        ],
        icon: :icon_chat,
        description:
          dgettext(
            "help",
            "Every Retro Game has a channel named after it, like %{channel}. The channel %{feed} carries the results of every game. A bot in each of these channels announces the public matches. An admin chooses that bot with %{command}. The strip under the topic names the game: the name opens the page of the game over the chat. %{play} opens the game. Find a partner puts a card with one open seat in the channel. A last link opens a match being played now, to watch. Anybody can read a game channel. Playing, offering a seat and talking need a registered, identified nickname.",
            channel: "#hex-pong",
            feed: "#retro-games",
            command: "/bot set <bot> game_announce on",
            play: dpgettext("games", "game", "Play")
          ),
        see_also: [
          "feature-game-scores",
          "feature-game-watch",
          "cmd-lfg",
          "cmd-challenge",
          "feature-game-match-link",
          "feature-arcade-channels"
        ]
      },
      %{
        id: "feature-game-scores",
        title: dgettext("help", "Scores and Rankings"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          dgettext("help", "score"),
          dgettext("help", "ranking"),
          dgettext("help", "personal best"),
          dgettext("help", "rematch"),
          "leaderboard",
          "record",
          "result",
          "wins"
        ],
        icon: :icon_star,
        description:
          dgettext(
            "help",
            "Every match a registered, identified player finishes is written down. That covers matches against the computer and matches between two people in a P2P session. The result of a match between two people also appears as a card in your private conversation. The game's channel announces matches between people, personal bests and wins on hard; a game ended with End is not announced. The other matches count toward the daily summary. A versus game ranks wins, and a score game ranks your best score. A match somebody left counts for nothing. Rematch, on the result, offers the same game again."
          ),
        see_also: ["feature-game-channels", "feature-retro-games", "cmd-challenge"]
      },
      %{
        id: "feature-game-watch",
        title: dgettext("help", "Watching a Match"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          dgettext("help", "watch"),
          dgettext("help", "spectator"),
          "watch",
          "spectate",
          "live",
          "match",
          "visitor"
        ],
        icon: :icon_watching,
        description:
          dgettext(
            "help",
            "Anybody can watch a match whose seat was offered to everybody. When somebody takes the seat, the card shows a Watch button. You do not need an account to watch, and watching only shows the game."
          ) <>
            " " <>
            dgettext("help", "You can also find a live match in the channel of its game.") <>
            " " <>
            dgettext(
              "help",
              "In the list of users, right-click a person who is playing to watch the match."
            ) <>
            " " <>
            dgettext("help", "Players can see how many people are watching their match."),
        see_also: ["feature-game-channels", "feature-game-match-link", "cmd-lfg"]
      },
      %{
        id: "feature-game-match-full",
        title: dgettext("help", "Why a Match Link Stopped Working"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          dgettext("help", "match full"),
          dgettext("help", "seat taken"),
          "full",
          "expired",
          "link",
          "match",
          "already"
        ],
        icon: :icon_ban,
        description:
          dgettext(
            "help",
            "A match link has exactly one seat, so it stops working the moment somebody takes it — the card then says the match is full rather than that the link expired. An unclaimed link also expires on its own after about fifteen minutes, which is what keeps an address you pasted somewhere from being a way in for the rest of the day. Cancel, in the room, kills it immediately, and either way you make a new one from the game."
          ),
        see_also: ["feature-game-match-link", "feature-retro-games"]
      },
      %{
        id: "feature-retro-games",
        title: dgettext("help", "Retro Games"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          dgettext("help", "retro games"),
          "single player",
          "solo",
          "ai",
          "/play",
          dgettext("help", "own tab"),
          dgettext("help", "share a game"),
          "hex pong",
          "pong",
          "light trails",
          "pixel tanks",
          "tank",
          "maze",
          "star duel",
          "gravity well",
          "debris field",
          "space",
          "block breakers",
          "breakout",
          "hex warlords",
          "warlords",
          "castle",
          "fireball",
          "hex raid",
          "river raid",
          "fuel",
          "mine",
          "hex boxing",
          "boxing",
          "punch",
          "hex outlaw",
          "outlaw",
          "western",
          "hex tennis",
          "tennis",
          "serve",
          "hex invaders",
          "invaders",
          "aliens",
          "hex enduro",
          "enduro",
          "racing",
          "turbo",
          "hex skiing",
          "skiing",
          "slalom",
          "avalanche",
          "hex frost",
          "frostbite",
          "igloo",
          "blizzard",
          "hex hockey",
          "hockey",
          "puck"
        ],
        icon: :icon_game_pong,
        description:
          dgettext(
            "help",
            "Retro Games are games in the browser, against the computer or with other people."
          ) <>
            " " <>
            dgettext(
              "help",
              "The Retro Games desktop icon opens a folder with a folder per category, and Start ▸ Games ▸ Retro Games lists the same categories with their games."
            ) <>
            " " <>
            dgettext(
              "help",
              "Each game opens its page over the chat. Against the computer opens the game in a browser tab of its own."
            ),
        see_also: [
          "feature-hex-pong",
          "feature-light-trails",
          "feature-pixel-tanks",
          "feature-star-duel",
          "feature-gravity-well",
          "feature-debris-field",
          "feature-block-breakers",
          "feature-hex-warlords",
          "feature-hex-raid",
          "feature-hex-boxing",
          "feature-hex-outlaw",
          "feature-hex-tennis",
          "feature-hex-invaders",
          "feature-hex-enduro",
          "feature-hex-skiing",
          "feature-hex-frost",
          "feature-hex-hockey",
          "feature-hex-jungle",
          "feature-hex-solitaire",
          "feature-hex-freecell",
          "feature-hex-spider",
          "feature-hex-mines",
          "feature-hex-sudoku",
          "feature-hex-blocks",
          "feature-arcade"
        ]
      },
      %{
        id: "feature-hex-pong",
        title: dgettext("help", "Hex Pong"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: ["hex pong", "pong", "paddle", "ball", "game", "cyberpunk", "neon"],
        icon: :icon_game_pong,
        description:
          dgettext(
            "help",
            "Cyberpunk Pong with neon visuals, CRT effects, and synth audio. First to 11 (win by 2). Use Arrow keys or W/S."
          )
      },
      %{
        id: "feature-light-trails",
        title: dgettext("help", "Light Trails"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [dgettext("help", "light trails"), "tron", "trails", "grid", "arena", "game"],
        icon: :icon_game_trails,
        description:
          dgettext(
            "help",
            "Race across a grid leaving a glowing trail. Hit a trail or wall and you lose."
          )
      },
      %{
        id: "feature-pixel-tanks",
        title: dgettext("help", "Pixel Tanks"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "pixel tanks"),
          "tank",
          "combat",
          "maze",
          "ricochet",
          "game",
          "shooter",
          "missile"
        ],
        icon: :icon_game_tanks,
        description:
          dgettext(
            "help",
            "Top-down tank combat in a maze arena. Rotate your tank, drive forward, and fire "
          ) <>
            dgettext(
              "help",
              "missiles to hit your opponent. One missile at a time — miss and you're vulnerable. "
            ) <>
            dgettext(
              "help",
              "2-minute rounds, best of 3. Missiles bounce off the first wall they hit. "
            ) <>
            dgettext(
              "help",
              "Controls: Arrow keys (Left/Right rotate, Up forward) or A/D/W, Space or Shift to fire."
            ) <>
            " " <>
            dgettext(
              "help",
              "It is also available in Retro Games solo mode against an AI tank."
            )
      },
      %{
        id: "feature-star-duel",
        title: dgettext("help", "Star Duel"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "star duel"),
          "space",
          "spaceship",
          "dogfight",
          "game",
          "newtonian",
          "warp",
          "hyperspace"
        ],
        icon: :icon_game_space,
        description:
          dgettext(
            "help",
            "Newtonian space combat in open vacuum. Thrust, rotate, and fire missiles. "
          ) <>
            dgettext(
              "help",
              "Wraparound edges, hyperspace warp with 20% death chance. First to 7 wins. "
            ) <>
            dgettext(
              "help",
              "Controls: Arrow keys or WASD to thrust/rotate, Space to fire, Down/S to warp."
            ),
        see_also: ["feature-gravity-well", "feature-debris-field"]
      },
      %{
        id: "feature-gravity-well",
        title: dgettext("help", "Gravity Well"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "gravity well"),
          "gravity",
          "orbital",
          "star",
          "slingshot",
          "game",
          "space"
        ],
        icon: :icon_game_gravity,
        description:
          dgettext(
            "help",
            "Orbital combat around a central gravity star. Ships are pulled toward the star — "
          ) <>
            dgettext(
              "help",
              "use gravity slingshots for speed, but fly too close and you die. Same controls "
            ) <>
            dgettext("help", "as Star Duel. First to 7 wins."),
        see_also: ["feature-star-duel", "feature-debris-field"]
      },
      %{
        id: "feature-debris-field",
        title: dgettext("help", "Debris Field"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "debris field"),
          "debris",
          "asteroids",
          "obstacles",
          "wreckage",
          "game",
          "space"
        ],
        icon: :icon_game_debris,
        description:
          dgettext(
            "help",
            "Space combat through floating asteroid obstacles. Asteroids block missiles and "
          ) <>
            dgettext(
              "help",
              "kill ships on contact. Use debris for cover or it destroys you. Same controls "
            ) <>
            dgettext("help", "as Star Duel. First to 7 wins."),
        see_also: ["feature-star-duel", "feature-gravity-well"]
      },
      %{
        id: "feature-block-breakers",
        title: dgettext("help", "Block Breakers"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "block breakers"),
          "breakout",
          "cooperative",
          "coop",
          "blocks",
          "paddle",
          "game",
          "lives",
          "cyberpunk"
        ],
        icon: :icon_game_breakout,
        description:
          dgettext(
            "help",
            "Cooperative Breakout with cyberpunk visuals. P1 controls the bottom paddle, P2 the top. "
          ) <>
            dgettext(
              "help",
              "3 shared lives, 50 neon blocks (5 rows), ball speeds up. Arrow keys or A/D to move."
            )
      },
      %{
        id: "feature-hex-warlords",
        title: dgettext("help", "Hex Warlords"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          "hex warlords",
          "warlords",
          "castle",
          "fireball",
          "shield",
          "catch",
          "versus",
          "game",
          "bricks",
          "king"
        ],
        icon: :icon_game_warlords,
        description:
          dgettext(
            "help",
            "Versus Breakout battle — each player defends a brick castle with a king inside. "
          ) <>
            dgettext(
              "help",
              "Deflect or catch the fireball with your shield to smash your opponent's walls. "
            ) <>
            dgettext("help", "Hold Space to catch, release to aim. The first king hit loses. ") <>
            dgettext(
              "help",
              "Controls: Arrow keys (Up/Down) to move shield, Space to catch/release fireball."
            ),
        see_also: ["feature-block-breakers"]
      },
      %{
        id: "feature-hex-raid",
        title: dgettext("help", "Hex Raid"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex raid"),
          dgettext("help", "river raid"),
          "river",
          "raid",
          "plane",
          "jet",
          "fuel",
          "mine",
          "bridge",
          "scroll",
          "game"
        ],
        icon: :icon_game_raid,
        description:
          dgettext(
            "help",
            "River Raid reimagined for two — race through a scrolling toxic canal, "
          ) <>
            dgettext(
              "help",
              "destroy enemies for points, steal fuel, and drop mines into your rival's path. "
            ) <>
            dgettext(
              "help",
              "The river narrows the farther you fly; the match ends when a jet loses its last life, and the top score wins. "
            ) <>
            dgettext(
              "help",
              "Controls: Arrow keys to move/speed, Space to fire, Shift to drop mine."
            ),
        see_also: [
          "feature-hex-raid-pacifist",
          "feature-hex-raid-blitz"
        ]
      },
      %{
        id: "feature-hex-raid-pacifist",
        title: dgettext("help", "Hex Raid: Pacifist"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex raid"),
          "pacifist",
          dgettext("help", "river raid"),
          dgettext("help", "no mines"),
          "pure",
          "skill",
          "game"
        ],
        icon: :icon_game_raid,
        description:
          dgettext("help", "River Raid without sabotage — no mines allowed. ") <>
            dgettext(
              "help",
              "Pure competition for points, fuel, and survival. "
            ) <>
            dgettext("help", "Controls: Arrow keys to move/speed, Space to fire."),
        see_also: ["feature-hex-raid", "feature-hex-raid-blitz"]
      },
      %{
        id: "feature-hex-raid-blitz",
        title: dgettext("help", "Hex Raid: Blitz"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex raid"),
          "blitz",
          dgettext("help", "river raid"),
          "fast",
          "quick",
          "intense",
          "game"
        ],
        icon: :icon_game_raid,
        description:
          dgettext("help", "Intense River Raid action — the river starts narrow, ") <>
            dgettext("help", "fuel is scarce, mines recharge faster. Quick and chaotic. ") <>
            dgettext(
              "help",
              "Controls: Arrow keys to move/speed, Space to fire, Shift to drop mine."
            ),
        see_also: ["feature-hex-raid", "feature-hex-raid-pacifist"]
      },
      %{
        id: "feature-hex-boxing",
        title: dgettext("help", "Hex Boxing"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex boxing"),
          "boxing",
          "fight",
          "punch",
          "fists",
          "ko",
          "knockout",
          "ring",
          "game"
        ],
        icon: :icon_game_boxing,
        description:
          dgettext("help", "Top-down boxing in a cyberpunk ring — close punches score 3 points, ") <>
            dgettext(
              "help",
              "medium 2, far 1. First to 100 is KO! Best of 3 rounds, 2 minutes each. "
            ) <>
            dgettext("help", "Controls: Arrow keys or WASD to move, Space or Shift to punch."),
        see_also: ["feature-retro-games", "feature-universal-lobby"]
      },
      %{
        id: "feature-hex-outlaw",
        title: dgettext("help", "Hex Outlaw"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex outlaw"),
          "outlaw",
          "western",
          "duel",
          "gunslinger",
          "cowboy",
          "shooter",
          dgettext("help", "quick draw"),
          "cactus",
          "game"
        ],
        icon: :icon_game_outlaw,
        description:
          dgettext("help", "Western duel — two gunslingers face off across a cactus obstacle. ") <>
            dgettext(
              "help",
              "Dodge visible bullets and shoot your opponent. First to 10, best of 3 rounds. "
            ) <>
            dgettext("help", "Controls: Arrow keys or WASD to move, Space or Shift to fire."),
        see_also: [
          "feature-hex-outlaw-ricochet",
          "feature-hex-outlaw-stagecoach",
          "feature-hex-outlaw-nml"
        ]
      },
      %{
        id: "feature-hex-outlaw-ricochet",
        title: dgettext("help", "Hex Outlaw: Ricochet"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex outlaw"),
          "ricochet",
          "bounce",
          "western",
          "duel",
          "angle",
          "game"
        ],
        icon: :icon_game_outlaw,
        description:
          dgettext(
            "help",
            "Western duel with bouncing bullets — fire at angles to bypass the wall. "
          ) <>
            dgettext(
              "help",
              "Bullets ricochet once off ceiling/floor. Aim up or down with arrow keys. "
            ) <>
            dgettext("help", "First to 10, best of 3 rounds. ") <>
            dgettext("help", "Controls: Arrow keys or WASD to move/aim, Space or Shift to fire."),
        see_also: [
          "feature-hex-outlaw",
          "feature-hex-outlaw-stagecoach",
          "feature-hex-outlaw-nml"
        ]
      },
      %{
        id: "feature-hex-outlaw-stagecoach",
        title: dgettext("help", "Hex Outlaw: Stagecoach"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex outlaw"),
          "stagecoach",
          "moving",
          "western",
          "duel",
          "obstacle",
          "game"
        ],
        icon: :icon_game_outlaw,
        description:
          dgettext("help", "Western duel with a stagecoach rolling across the arena. ") <>
            dgettext(
              "help",
              "Time your shots around the moving obstacle. First to 10, best of 3 rounds. "
            ) <>
            dgettext("help", "Controls: Arrow keys or WASD to move, Space or Shift to fire."),
        see_also: [
          "feature-hex-outlaw",
          "feature-hex-outlaw-ricochet",
          "feature-hex-outlaw-nml"
        ]
      },
      %{
        id: "feature-hex-outlaw-nml",
        title: dgettext("help", "Hex Outlaw: No Man's Land"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex outlaw"),
          dgettext("help", "no man's land"),
          "open",
          "western",
          "duel",
          "free",
          "game"
        ],
        icon: :icon_game_outlaw,
        description:
          dgettext("help", "Western duel in open field — no obstacle, full horizontal movement. ") <>
            dgettext(
              "help",
              "Dodge freely in your half of the arena. First to 10, best of 3 rounds. "
            ) <>
            dgettext("help", "Controls: Arrow keys or WASD to move, Space or Shift to fire."),
        see_also: [
          "feature-hex-outlaw",
          "feature-hex-outlaw-ricochet",
          "feature-hex-outlaw-stagecoach"
        ]
      },
      %{
        id: "feature-hex-invaders",
        title: dgettext("help", "Hex Invaders"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex invaders"),
          dgettext("help", "space invaders"),
          "invaders",
          "alien",
          "aliens",
          "cannon",
          "shield",
          "ufo",
          "drop",
          "combo",
          "wave",
          "game"
        ],
        icon: :icon_game_invaders,
        description:
          dgettext(
            "help",
            "Split-screen Space Invaders — aliens you destroy fall on your opponent as reinforcements. "
          ) <>
            dgettext(
              "help",
              "Combos send extra drops. UFO kills send armored aliens. 10 waves of escalating chaos. "
            ) <>
            dgettext("help", "Controls: Arrow keys or A/D to move, Space to fire."),
        see_also: [
          "feature-hex-invaders-coop",
          "feature-hex-invaders-blitz"
        ]
      },
      %{
        id: "feature-hex-invaders-coop",
        title: dgettext("help", "Hex Invaders: Co-op"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex invaders"),
          "coop",
          "co-op",
          "cooperative",
          dgettext("help", "space invaders"),
          "shared",
          "game"
        ],
        icon: :icon_game_invaders,
        description:
          dgettext(
            "help",
            "Classic co-op Space Invaders — two cannons fighting the same alien waves on a shared screen. "
          ) <>
            dgettext("help", "No alien drop mechanic. Survive together or fall together. ") <>
            dgettext("help", "Controls: Arrow keys or A/D to move, Space to fire."),
        see_also: [
          "feature-hex-invaders",
          "feature-hex-invaders-blitz"
        ]
      },
      %{
        id: "feature-hex-invaders-blitz",
        title: dgettext("help", "Hex Invaders: Blitz"),
        category: dgettext("help", "P2P Games: Action"),
        keywords: [
          dgettext("help", "hex invaders"),
          "blitz",
          "fast",
          "quick",
          "intense",
          dgettext("help", "space invaders"),
          "game"
        ],
        icon: :icon_game_invaders,
        description:
          dgettext(
            "help",
            "Blitz Space Invaders — instant alien drops, easier combo thresholds, "
          ) <>
            dgettext("help", "5 waves of pure chaos from the start. ") <>
            dgettext("help", "Controls: Arrow keys or A/D to move, Space to fire."),
        see_also: [
          "feature-hex-invaders",
          "feature-hex-invaders-coop"
        ]
      },
      %{
        id: "feature-hex-enduro",
        title: dgettext("help", "Hex Enduro"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex enduro"),
          "enduro",
          "racing",
          "road",
          "pseudo-3d",
          "overtake",
          "fuel",
          "weather",
          "game"
        ],
        icon: :icon_game_enduro,
        description:
          dgettext("help", "Pseudo-3D racing duel through day, snow, fog, and night. ") <>
            dgettext(
              "help",
              "Both players race on the same road — overtake AI cars and your opponent for points. "
            ) <>
            dgettext(
              "help",
              "Manage fuel, use turbo boosts, and draft in slipstreams. "
            ) <>
            dgettext(
              "help",
              "Pass each day's target for a bonus. Three days — the highest total score wins. "
            ) <>
            dgettext(
              "help",
              "Controls: Arrow keys (←/→ lane, ↑ accel, ↓ brake), Space or Shift for turbo."
            ),
        see_also: [
          "feature-hex-enduro-night",
          "feature-hex-enduro-sprint"
        ]
      },
      %{
        id: "feature-hex-enduro-night",
        title: dgettext("help", "Hex Enduro: Night Race"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex enduro"),
          "night",
          "dark",
          "headlights",
          "racing",
          "game"
        ],
        icon: :icon_game_enduro,
        description:
          dgettext("help", "3-minute race in permanent darkness. ") <>
            dgettext(
              "help",
              "Headlights-only visibility — pure reflexes. The highest score wins. "
            ) <>
            dgettext(
              "help",
              "Controls: Arrow keys (←/→ lane, ↑ accel, ↓ brake), Space or Shift for turbo."
            ),
        see_also: [
          "feature-hex-enduro",
          "feature-hex-enduro-sprint"
        ]
      },
      %{
        id: "feature-hex-enduro-sprint",
        title: dgettext("help", "Hex Enduro: Sprint"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex enduro"),
          "sprint",
          "fast",
          "quick",
          "daylight",
          "racing",
          "game"
        ],
        icon: :icon_game_enduro,
        description:
          dgettext("help", "Daylight sprint — no weather changes, no fuel drain, just speed. ") <>
            dgettext("help", "90 seconds to score maximum overtakes. ") <>
            dgettext(
              "help",
              "Controls: Arrow keys (←/→ lane, ↑ accel, ↓ brake), Space or Shift for turbo."
            ),
        see_also: [
          "feature-hex-enduro",
          "feature-hex-enduro-night"
        ]
      },
      %{
        id: "feature-hex-tennis",
        title: dgettext("help", "Hex Tennis"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex tennis"),
          "tennis",
          "serve",
          "rally",
          "deuce",
          "tiebreak",
          "court",
          "game"
        ],
        icon: :icon_game_tennis,
        description:
          dgettext(
            "help",
            "Top-down tennis duel — automatic hitting where shot angle depends on contact position. "
          ) <>
            dgettext("help", "Full set with deuce, advantage, and tiebreak at 6-6. ") <>
            dgettext("help", "Controls: Arrow keys or WASD to move, Space or Shift to serve."),
        see_also: [
          "feature-hex-tennis-quick",
          "feature-hex-tennis-sudden"
        ]
      },
      %{
        id: "feature-hex-tennis-quick",
        title: dgettext("help", "Hex Tennis: Quick Match"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex tennis"),
          "tennis",
          "quick",
          "fast",
          "short",
          "game"
        ],
        icon: :icon_game_tennis,
        description:
          dgettext("help", "Quick tennis match — first to 3 games wins. ") <>
            dgettext("help", "Same gameplay, shorter format. No tiebreak needed. ") <>
            dgettext("help", "Controls: Arrow keys or WASD to move, Space or Shift to serve."),
        see_also: [
          "feature-hex-tennis",
          "feature-hex-tennis-sudden"
        ]
      },
      %{
        id: "feature-hex-tennis-sudden",
        title: dgettext("help", "Hex Tennis: Sudden Death"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex tennis"),
          "tennis",
          dgettext("help", "sudden death"),
          dgettext("help", "one point"),
          "pressure",
          "game"
        ],
        icon: :icon_game_tennis,
        description:
          dgettext("help", "Every point wins a game — no 15-30-40, no deuce. ") <>
            dgettext("help", "First to 6 games takes the set. Pure pressure. ") <>
            dgettext("help", "Controls: Arrow keys or WASD to move, Space or Shift to serve."),
        see_also: [
          "feature-hex-tennis",
          "feature-hex-tennis-quick"
        ]
      },
      %{
        id: "feature-hex-skiing",
        title: dgettext("help", "Hex Skiing"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex skiing"),
          "skiing",
          "alpine",
          "avalanche",
          "slalom",
          "downhill",
          "snow",
          "game"
        ],
        icon: :icon_game_skiing,
        description:
          dgettext(
            "help",
            "Top-down alpine descent through toxic wastelands — dodge mutant trees and irradiated rocks, "
          ) <>
            dgettext(
              "help",
              "clear slalom gates for time bonuses, and outrun the radioactive avalanche. "
            ) <>
            dgettext("help", "Best of 3 runs with rising difficulty. ") <>
            dgettext("help", "Controls: Arrow keys (←/→) or A/D to steer."),
        see_also: [
          "feature-hex-skiing-escape",
          "feature-hex-skiing-clean"
        ]
      },
      %{
        id: "feature-hex-skiing-escape",
        title: dgettext("help", "Hex Skiing: Escape"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex skiing"),
          "skiing",
          "escape",
          "avalanche",
          "survival",
          "infinite",
          "game"
        ],
        icon: :icon_game_skiing,
        description:
          dgettext("help", "Infinite descent — the avalanche never stops accelerating. ") <>
            dgettext("help", "Last skier standing wins. Pure survival mode. ") <>
            dgettext("help", "Controls: Arrow keys (←/→) or A/D to steer."),
        see_also: [
          "feature-hex-skiing",
          "feature-hex-skiing-clean"
        ]
      },
      %{
        id: "feature-hex-skiing-clean",
        title: dgettext("help", "Hex Skiing: Clean Run"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex skiing"),
          "skiing",
          "clean",
          "pure",
          dgettext("help", "no avalanche"),
          dgettext("help", "time trial"),
          "game"
        ],
        icon: :icon_game_skiing,
        description:
          dgettext("help", "No avalanche, no items — just trees, rocks, and slalom gates. ") <>
            dgettext("help", "Fastest time down the mountain wins. The purist mode. ") <>
            dgettext("help", "Controls: Arrow keys (←/→) or A/D to steer."),
        see_also: [
          "feature-hex-skiing",
          "feature-hex-skiing-escape"
        ]
      },
      %{
        id: "feature-hex-frost",
        title: dgettext("help", "Hex Frost"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex frost"),
          "frostbite",
          "igloo",
          "ice",
          "arctic",
          "block",
          "steal",
          "construction",
          "game"
        ],
        icon: :icon_game_frost,
        description:
          dgettext(
            "help",
            "Arctic construction race — jump on floating ice blocks to build your igloo while "
          ) <>
            dgettext(
              "help",
              "stealing your opponent's blocks. Blocks have 3 states: white (neutral), your color, "
            ) <>
            dgettext(
              "help",
              "or opponent's color. Stepping on opponent's block steals it (2-piece swing!). "
            ) <>
            dgettext(
              "help",
              "Dodge polar bears, crabs, geese, and clams. Best of 5 rounds with progressive difficulty. "
            ) <>
            dgettext(
              "help",
              "Temperature timer adds urgency. Controls: Arrow keys or WASD to move, Up/Down to jump between rows."
            ),
        see_also: [
          "feature-hex-frost-blizzard",
          "feature-hex-frost-peaceful"
        ]
      },
      %{
        id: "feature-hex-frost-blizzard",
        title: dgettext("help", "Hex Frost: Blizzard"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex frost"),
          "frostbite",
          "blizzard",
          "endurance",
          "long",
          "game"
        ],
        icon: :icon_game_frost,
        description:
          dgettext(
            "help",
            "1 long epic round — igloo needs 25 pieces, 5 lives, all enemies from the start, "
          ) <>
            dgettext(
              "help",
              "temperature starts at 60° and drops slowly. Arctic endurance mode. "
            ) <>
            dgettext(
              "help",
              "Controls: Arrow keys or WASD to move, Up/Down to jump between rows."
            ),
        see_also: [
          "feature-hex-frost",
          "feature-hex-frost-peaceful"
        ]
      },
      %{
        id: "feature-hex-frost-peaceful",
        title: dgettext("help", "Hex Frost: Peaceful"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          dgettext("help", "hex frost"),
          "frostbite",
          "peaceful",
          dgettext("help", "no steal"),
          "pure",
          "race",
          "game"
        ],
        icon: :icon_game_frost,
        description:
          dgettext(
            "help",
            "Pure construction race — no block stealing allowed. Stepping on opponent's blocks "
          ) <>
            dgettext("help", "has no effect. First to complete the igloo wins. Fair and square. ") <>
            dgettext(
              "help",
              "Controls: Arrow keys or WASD to move, Up/Down to jump between rows."
            ),
        see_also: [
          "feature-hex-frost",
          "feature-hex-frost-blizzard"
        ]
      },
      %{
        id: "feature-hex-hockey",
        title: dgettext("help", "Hex Hockey"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          "hex hockey",
          dgettext("help", "ice hockey"),
          "hockey",
          "puck",
          "goalie",
          "goal",
          "tackle",
          "shoot",
          "rink",
          "arena",
          "neon",
          "game"
        ],
        icon: :icon_game_hockey,
        description:
          dgettext(
            "help",
            "Top-down ice hockey in a cyberpunk neon arena. Control your field player while "
          ) <>
            dgettext(
              "help",
              "an AI goalie defends your net. Capture the puck, shoot with Space, or tackle "
            ) <>
            dgettext(
              "help",
              "to steal (60% chance, fail = stun). 3 periods of 2 minutes. Tied? Sudden death. "
            ) <>
            dgettext(
              "help",
              "Controls: Arrow keys or WASD to move, Space or Shift to shoot/tackle."
            ),
        see_also: [
          "feature-hex-hockey-blitz",
          "feature-hex-hockey-showdown"
        ]
      },
      %{
        id: "feature-hex-hockey-blitz",
        title: dgettext("help", "Hex Hockey: Blitz"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          "hex hockey",
          "hockey",
          "blitz",
          "fast",
          "puck",
          "game"
        ],
        icon: :icon_game_hockey,
        description:
          dgettext(
            "help",
            "One intense period of 3 minutes. Puck moves 25% faster, tackles succeed 80% of the time. "
          ) <>
            dgettext("help", "Pure intensity from start to finish. ") <>
            dgettext(
              "help",
              "Controls: Arrow keys or WASD to move, Space or Shift to shoot/tackle."
            ),
        see_also: [
          "feature-hex-hockey",
          "feature-hex-hockey-showdown"
        ]
      },
      %{
        id: "feature-hex-hockey-showdown",
        title: dgettext("help", "Hex Hockey: Showdown"),
        category: dgettext("help", "P2P Games: Sports"),
        keywords: [
          "hex hockey",
          "hockey",
          "showdown",
          dgettext("help", "first to five"),
          "puck",
          "game"
        ],
        icon: :icon_game_hockey,
        description:
          dgettext(
            "help",
            "No timer — first to 5 goals wins. The puck speeds up after every goal scored, "
          ) <>
            dgettext("help", "building pressure as the match intensifies. ") <>
            dgettext(
              "help",
              "Controls: Arrow keys or WASD to move, Space or Shift to shoot/tackle."
            ),
        see_also: [
          "feature-hex-hockey",
          "feature-hex-hockey-blitz"
        ]
      },
      %{
        id: "feature-hex-jungle",
        title: dgettext("help", "Hex Jungle"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          "hex jungle",
          dgettext("help", "jungle"),
          dgettext("help", "treasures"),
          dgettext("help", "vines"),
          "pitfall",
          "explorer",
          "game"
        ],
        icon: :icon_game_jungle,
        description:
          dgettext(
            "help",
            "A game for one player: cross 255 screens of jungle and the tunnels below, and find 32 treasures in twenty minutes. Arrow keys or WASD to move and climb, the space bar to jump."
          ),
        see_also: ["feature-retro-games"]
      },
      %{
        id: "feature-hex-solitaire",
        title: dgettext("help", "Hex Solitaire"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          "hex solitaire",
          "klondike",
          "solitaire",
          dgettext("help", "solitaire"),
          dgettext("help", "card game"),
          dgettext("help", "cards"),
          "game"
        ],
        icon: :icon_game_solitaire,
        description:
          dgettext(
            "help",
            "Klondike solitaire for one player. Put every card on its pile, from the ace to the king."
          ),
        see_also: ["feature-retro-games"]
      },
      %{
        id: "feature-hex-freecell",
        title: dgettext("help", "Hex FreeCell"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          "hex freecell",
          "freecell",
          "free cell",
          "solitaire",
          dgettext("help", "solitaire"),
          dgettext("help", "card game"),
          dgettext("help", "cards"),
          "game"
        ],
        icon: :icon_game_freecell,
        description:
          dgettext(
            "help",
            "FreeCell for one player: all the cards face up, and four free cells. Put every card on its pile, from the ace to the king."
          ),
        see_also: ["feature-hex-solitaire", "feature-retro-games"]
      },
      %{
        id: "feature-hex-spider",
        title: dgettext("help", "Hex Spider"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          "hex spider",
          "spider",
          "spider solitaire",
          "solitaire",
          dgettext("help", "solitaire"),
          dgettext("help", "card game"),
          dgettext("help", "cards"),
          "game"
        ],
        icon: :icon_game_spider,
        description:
          dgettext(
            "help",
            "Spider for one player, with two decks in ten columns: one suit, two or four. Build each suit from the king down to the ace."
          ),
        see_also: ["feature-hex-solitaire", "feature-hex-freecell", "feature-retro-games"]
      },
      %{
        id: "feature-hex-mines",
        title: dgettext("help", "Hex Mines"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          "hex mines",
          "minesweeper",
          "mines",
          dgettext("help", "minesweeper"),
          dgettext("help", "puzzle"),
          "game"
        ],
        icon: :icon_game_mines,
        description:
          dgettext(
            "help",
            "Minesweeper for one player, in three levels. Open every square without a mine; plant flags on the mines you find."
          ),
        see_also: ["feature-retro-games"]
      },
      %{
        id: "feature-hex-sudoku",
        title: dgettext("help", "Hex Sudoku"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          "hex sudoku",
          "sudoku",
          dgettext("help", "Sudoku"),
          dgettext("help", "puzzle"),
          "game"
        ],
        icon: :icon_game_sudoku,
        description:
          dgettext(
            "help",
            "Sudoku for one player, in three levels. Fill the grid so every row, column and box holds the digits 1 to 9 once."
          ),
        see_also: ["feature-hex-mines", "feature-retro-games"]
      },
      %{
        id: "feature-hex-blocks",
        title: dgettext("help", "Hex Blocks"),
        category: dgettext("help", "Retro Games"),
        keywords: [
          "hex blocks",
          "blocks",
          dgettext("help", "falling blocks"),
          dgettext("help", "puzzle"),
          "game"
        ],
        icon: :icon_game_blocks,
        description:
          dgettext(
            "help",
            "Blocks made of hexagons fall into a well, for one player. Fill a zigzag row to clear it. Play the Marathon, or the Sprint of 40 rows."
          ),
        see_also: ["feature-hex-sudoku", "feature-retro-games"]
      },
      # ── Solo Arcade ──────────────────────────────────
      %{
        id: "feature-arcade",
        title: dgettext("help", "Arcade"),
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "arcade",
          "singleplayer",
          dgettext("help", "single player"),
          "solo",
          "doom",
          "quake",
          "wolfenstein",
          "wolf3d",
          "freedoom",
          "freedm",
          dgettext("help", "chex quest"),
          "hacx",
          "rekkr",
          "librequake",
          "half-life",
          "halflife",
          "uplink",
          "xash3d",
          "valve",
          "scummvm",
          dgettext("help", "point and click"),
          "adventure",
          dgettext("help", "beneath a steel sky"),
          "wasm",
          "webassembly",
          "fps",
          "retro",
          "classic",
          dgettext("help", "phone"),
          dgettext("help", "touch")
        ],
        icon: :icon_game_arcade,
        description:
          dgettext(
            "help",
            "Classic action games and adventures in your browser via WebAssembly, in a folder per kind of game as in the catalogue on the site."
          ) <>
            " " <>
            dgettext(
              "help",
              "Open the Arcade from its desktop icon or from Start ▸ Games ▸ Arcade, and anyone can look through its folders. To play, you must be registered and identified."
            ) <>
            " " <>
            dgettext(
              "help",
              "Choose a game to see its screenshot, keyboard controls and tips. Press %{play} to open it in a browser tab of its own.",
              play: dgettext("help", "Play now")
            ) <>
            " " <>
            dgettext(
              "help",
              "On a phone, an on-screen pad under the game walks, turns and presses its keys."
            ),
        see_also: [
          "feature-arcade-channels",
          "feature-arcade-doom",
          "feature-arcade-quake",
          "feature-arcade-quake2",
          "feature-arcade-wolfenstein",
          "feature-arcade-halflife",
          "feature-arcade-scummvm",
          "feature-arcade-doom-shareware",
          "feature-arcade-scummvm-bass",
          "feature-arcade-quake-shareware",
          "feature-arcade-wolfenstein-3d",
          "feature-arcade-halflife-uplink"
        ]
      },
      %{
        id: "feature-arcade-channels",
        title: dgettext("help", "Arcade Channels"),
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "arcade",
          "#arcade",
          "#doom-shareware",
          dgettext("help", "game channel"),
          "game_announce",
          "channel",
          "community"
        ],
        icon: :icon_chat,
        description:
          dgettext(
            "help",
            "Every arcade game has a channel with its name, like %{channel}. When somebody starts the game, a bot says it there and in %{feed}.",
            channel: "#doom-shareware",
            feed: "#arcade"
          ) <>
            " " <>
            dgettext(
              "help",
              "The strip under the topic opens the game. The page of the game shows who played it."
            ),
        see_also: ["feature-arcade", "feature-game-channels"]
      },
      %{
        id: "feature-arcade-doom",
        title: "DOOM (Arcade)",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "doom",
          "freedoom",
          "freedm",
          dgettext("help", "chex quest"),
          "chex",
          "hacx",
          "rekkr",
          "viking",
          "cyberpunk",
          "fps",
          "shareware",
          dgettext("help", "knee deep"),
          "phobos",
          "wasm",
          dgettext("help", "id software")
        ],
        icon: :icon_game_doom,
        description:
          dgettext(
            "help",
            "Play 7 DOOM-engine games in your browser — DOOM shareware, Freedoom Phase 1 & 2, "
          ) <>
            dgettext(
              "help",
              "FreeDM, Chex Quest, HacX, and REKKR. Powered by Dwasm (PrBoom+ → WebAssembly)."
            ),
        see_also: [
          "feature-arcade",
          "feature-arcade-doom-shareware",
          "feature-arcade-freedoom1",
          "feature-arcade-freedoom2",
          "feature-arcade-freedm",
          "feature-arcade-chex-quest",
          "feature-arcade-hacx",
          "feature-arcade-rekkr",
          "feature-arcade-quake",
          "feature-arcade-scummvm"
        ]
      },
      %{
        id: "feature-arcade-quake",
        title: "Quake (Arcade)",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "quake",
          "librequake",
          "qwasm",
          "fteqw",
          "fps",
          "shareware",
          dgettext("help", "dimension of the doomed"),
          "wasm",
          dgettext("help", "id software"),
          "lovecraft"
        ],
        icon: :icon_game_quake,
        description:
          dgettext(
            "help",
            "Play 2 Quake-engine games in your browser — Quake shareware and LibreQuake (open-source). "
          ) <>
            dgettext("help", "Powered by") <>
            " Qwasm (WinQuake/GLQuake → WebAssembly) " <>
            dgettext("help", "and") <> " FTEQW (LibreQuake).",
        see_also: [
          "feature-arcade",
          "feature-arcade-quake-shareware",
          "feature-arcade-librequake",
          "feature-arcade-doom",
          "feature-arcade-scummvm"
        ]
      },
      %{
        id: "feature-arcade-wolfenstein",
        title: "Wolfenstein 3D (Arcade)",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "wolfenstein",
          "wolf3d",
          dgettext("help", "wolf 3d"),
          "fps",
          "shareware",
          "castle",
          "wasm",
          dgettext("help", "id software"),
          "1992",
          "ecwolf"
        ],
        icon: :icon_game_wolfenstein,
        description:
          dgettext(
            "help",
            "Play Wolfenstein 3D Episode 1 (shareware) in your browser — 10 levels of the "
          ) <>
            dgettext("help", "classic that launched the FPS genre. ") <>
            dgettext("help", "Powered by") <>
            " ECWolf-JS (ECWolf → WebAssembly).",
        see_also: [
          "feature-arcade",
          "feature-arcade-wolfenstein-3d",
          "feature-arcade-doom",
          "feature-arcade-quake",
          "feature-arcade-scummvm"
        ]
      },
      %{
        id: "feature-arcade-halflife",
        title: "Half-Life (Arcade)",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "half-life",
          "halflife",
          "uplink",
          "demo",
          "fps",
          "valve",
          "goldsource",
          "xash3d",
          dgettext("help", "black mesa"),
          "wasm",
          "1998"
        ],
        icon: :icon_game_halflife,
        description:
          dgettext(
            "help",
            "Play Half-Life: Uplink in your browser — the official 1999 demo with 3 unique levels "
          ) <>
            dgettext("help", "not found in the full game. ") <>
            dgettext(
              "help",
              "Powered by Xash3D-FWGS (GoldSource reimplementation → WebAssembly)."
            ),
        see_also: [
          "feature-arcade",
          "feature-arcade-halflife-uplink",
          "feature-arcade-doom",
          "feature-arcade-quake",
          "feature-arcade-scummvm"
        ]
      },
      %{
        id: "feature-arcade-quake2",
        title: "Quake II (Arcade)",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          dgettext("help", "quake 2"),
          dgettext("help", "quake ii"),
          "quake2",
          "strogg",
          "fps",
          "shareware",
          "demo",
          "wasm",
          dgettext("help", "id software"),
          "yamagi",
          "qwasm2",
          "1997"
        ],
        icon: :icon_game_quake2,
        description:
          dgettext(
            "help",
            "Play the Quake II demo in your browser — Unit 1 of the singleplayer campaign. "
          ) <>
            dgettext("help", "Powered by") <>
            " Qwasm2 (Yamagi Quake II → WebAssembly).",
        see_also: [
          "feature-arcade",
          "feature-arcade-quake2-shareware",
          "feature-arcade-quake",
          "feature-arcade-doom",
          "feature-arcade-scummvm"
        ]
      },
      # ── ScummVM (Point & Click Adventures) ──────────
      %{
        id: "feature-arcade-scummvm",
        title: dgettext("help", "ScummVM Adventures (Arcade)"),
        category: dgettext("help", "Arcade: Adventures"),
        keywords: [
          "scummvm",
          dgettext("help", "point and click"),
          dgettext("help", "point & click"),
          "adventure",
          dgettext("help", "beneath a steel sky"),
          "bass",
          dgettext("help", "revolution software"),
          "cyberpunk",
          "1994",
          "drascula",
          "vampire",
          "1996",
          "dreamweb",
          dgettext("help", "creative reality"),
          "top-down",
          dgettext("help", "flight of the amazon queen"),
          "fotaq",
          dgettext("help", "joe king"),
          "amazon",
          "1995",
          dgettext("help", "lure of the temptress"),
          "lure",
          "turnvale",
          "selena",
          dgettext("help", "virtual theatre"),
          "1992",
          "soltys",
          dgettext("help", "lk avalon"),
          "polish",
          "puzzle",
          "freeware",
          "wasm"
        ],
        icon: :icon_game_bass,
        description:
          dgettext("help", "Play classic point & click adventures in your browser — ") <>
            "Beneath a Steel Sky (1994), " <>
            "Drascula (1996), Dreamweb (1994), Flight of the Amazon Queen (1995), " <>
            "Lure of the Temptress (1992), " <>
            dgettext("help", "and") <>
            " Soltys (1995). " <>
            dgettext("help", "Powered by ScummVM (official Emscripten backend → WebAssembly)."),
        see_also: [
          "feature-arcade",
          "feature-arcade-scummvm-bass",
          "feature-arcade-scummvm-drascula",
          "feature-arcade-scummvm-dreamweb",
          "feature-arcade-scummvm-fotaq",
          "feature-arcade-scummvm-lure",
          "feature-arcade-scummvm-soltys",
          "feature-arcade-doom",
          "feature-arcade-quake"
        ]
      },
      # ── Solo Arcade: Individual DOOM Engine Games ──────────
      %{
        id: "feature-arcade-doom-shareware",
        title: "DOOM: Knee-Deep in the Dead",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "doom",
          "shareware",
          "phobos",
          dgettext("help", "episode 1"),
          dgettext("help", "id software"),
          "1993",
          dgettext("help", "knee deep")
        ],
        icon: :icon_game_doom,
        description:
          dgettext(
            "help",
            "The original 1993 shareware episode — 9 levels of demon-infested corridors on Phobos."
          ),
        see_also: [
          "feature-arcade-doom",
          "feature-arcade-freedoom1",
          "feature-arcade-freedoom2",
          "feature-arcade-freedm",
          "feature-arcade-chex-quest",
          "feature-arcade-hacx",
          "feature-arcade-rekkr"
        ]
      },
      %{
        id: "feature-arcade-freedoom1",
        title: "Freedoom: Phase 1",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "freedoom",
          dgettext("help", "phase 1"),
          dgettext("help", "open source"),
          "bsd",
          "free",
          dgettext("help", "ultimate doom")
        ],
        icon: :icon_game_freedoom1,
        description:
          dgettext(
            "help",
            "A complete free replacement for Ultimate DOOM — 4 episodes, 36 levels with original art and music."
          ),
        see_also: [
          "feature-arcade-doom",
          "feature-arcade-doom-shareware",
          "feature-arcade-freedoom2",
          "feature-arcade-freedm",
          "feature-arcade-chex-quest",
          "feature-arcade-hacx",
          "feature-arcade-rekkr"
        ]
      },
      %{
        id: "feature-arcade-freedoom2",
        title: "Freedoom: Phase 2",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "freedoom",
          dgettext("help", "phase 2"),
          dgettext("help", "open source"),
          "bsd",
          "free",
          dgettext("help", "doom ii"),
          dgettext("help", "super shotgun"),
          "pwad"
        ],
        icon: :icon_game_freedoom2,
        description:
          dgettext(
            "help",
            "A complete free replacement for DOOM II — 32 levels with the Super Shotgun. Compatible with community PWAD mods."
          ),
        see_also: [
          "feature-arcade-doom",
          "feature-arcade-doom-shareware",
          "feature-arcade-freedoom1",
          "feature-arcade-freedm",
          "feature-arcade-chex-quest",
          "feature-arcade-hacx",
          "feature-arcade-rekkr"
        ]
      },
      %{
        id: "feature-arcade-freedm",
        title: "FreeDM",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "freedm",
          "deathmatch",
          "arena",
          dgettext("help", "open source"),
          "bsd",
          "free",
          "multiplayer"
        ],
        icon: :icon_game_freedm,
        description:
          dgettext("help", "32 deathmatch-focused arena maps for the DOOM engine. BSD license."),
        see_also: [
          "feature-arcade-doom",
          "feature-arcade-doom-shareware",
          "feature-arcade-freedoom1",
          "feature-arcade-freedoom2",
          "feature-arcade-chex-quest",
          "feature-arcade-hacx",
          "feature-arcade-rekkr"
        ]
      },
      %{
        id: "feature-arcade-chex-quest",
        title: "Chex Quest",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "chex",
          dgettext("help", "chex quest"),
          "cereal",
          "zorcher",
          "flemoid",
          "1996",
          dgettext("help", "digital cafe"),
          dgettext("help", "kid friendly")
        ],
        icon: :icon_game_chex,
        description:
          dgettext(
            "help",
            "The legendary 1996 cereal box promotion — a kid-friendly DOOM total conversion where you zap Flemoids with the Zorcher."
          ),
        see_also: [
          "feature-arcade-doom",
          "feature-arcade-doom-shareware",
          "feature-arcade-freedoom1",
          "feature-arcade-freedoom2",
          "feature-arcade-freedm",
          "feature-arcade-hacx",
          "feature-arcade-rekkr"
        ]
      },
      %{
        id: "feature-arcade-hacx",
        title: "HacX: Twitch 'n Kill",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "hacx",
          "cyberpunk",
          dgettext("help", "total conversion"),
          dgettext("help", "banjo software"),
          "1997",
          "hacker",
          "dystopian"
        ],
        icon: :icon_game_hacx,
        description:
          dgettext(
            "help",
            "A cyberpunk DOOM total conversion with new weapons, enemies, and levels. Standalone v1.2 IWAD."
          ),
        see_also: [
          "feature-arcade-doom",
          "feature-arcade-doom-shareware",
          "feature-arcade-freedoom1",
          "feature-arcade-freedoom2",
          "feature-arcade-freedm",
          "feature-arcade-chex-quest",
          "feature-arcade-rekkr"
        ]
      },
      %{
        id: "feature-arcade-rekkr",
        title: "REKKR",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "rekkr",
          "viking",
          "norse",
          dgettext("help", "pixel art"),
          dgettext("help", "total conversion"),
          "cacoward",
          "2018",
          "axe",
          "bow",
          "runes"
        ],
        icon: :icon_game_rekkr,
        description:
          dgettext(
            "help",
            "A Viking-themed DOOM total conversion with hand-drawn pixel art — thirty-six levels, a bow, an axe and runes. Cacoward 2018 winner."
          ),
        see_also: [
          "feature-arcade-doom",
          "feature-arcade-doom-shareware",
          "feature-arcade-freedoom1",
          "feature-arcade-freedoom2",
          "feature-arcade-freedm",
          "feature-arcade-chex-quest",
          "feature-arcade-hacx"
        ]
      },
      # ── Solo Arcade: Individual Quake Engine Games ──────────
      %{
        id: "feature-arcade-quake-shareware",
        title: "Quake: Dimension of the Doomed",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "quake",
          "shareware",
          dgettext("help", "episode 1"),
          dgettext("help", "id software"),
          "1996",
          "lovecraft",
          dgettext("help", "dimension of the doomed")
        ],
        icon: :icon_game_quake,
        description:
          dgettext(
            "help",
            "The original 1996 shareware episode — full 3D FPS with Lovecraftian horrors and a Trent Reznor soundtrack."
          ),
        see_also: [
          "feature-arcade-quake",
          "feature-arcade-librequake",
          "feature-arcade-doom-shareware",
          "feature-arcade-quake2-shareware"
        ]
      },
      %{
        id: "feature-arcade-librequake",
        title: "LibreQuake",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "librequake",
          dgettext("help", "open source"),
          "bsd",
          "free",
          dgettext("help", "quake replacement"),
          "community"
        ],
        icon: :icon_game_librequake,
        description:
          dgettext(
            "help",
            "A free replacement for Quake, made by its community: its own levels, monsters, weapons and soundtrack, free to share under the BSD and GPL licenses."
          ),
        see_also: [
          "feature-arcade-quake",
          "feature-arcade-quake-shareware",
          "feature-arcade-freedoom1",
          "feature-arcade-freedoom2"
        ]
      },
      # ── Solo Arcade: Individual Quake II Game ──────────
      %{
        id: "feature-arcade-quake2-shareware",
        title: "Quake II Demo",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          dgettext("help", "quake 2"),
          dgettext("help", "quake ii"),
          "shareware",
          "demo",
          "strogg",
          "1997",
          dgettext("help", "id software"),
          dgettext("help", "unit 1")
        ],
        icon: :icon_game_quake2,
        description:
          dgettext(
            "help",
            "The official 1997 Quake II demo — Unit 1 of the singleplayer campaign against the Strogg."
          ),
        see_also: [
          "feature-arcade-quake2",
          "feature-arcade-quake-shareware",
          "feature-arcade-doom-shareware",
          "feature-arcade-wolfenstein-3d"
        ]
      },
      # ── Solo Arcade: Individual Wolfenstein 3D Game ──────────
      %{
        id: "feature-arcade-wolfenstein-3d",
        title: "Wolfenstein 3D: Escape from Castle",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "wolfenstein",
          "wolf3d",
          "shareware",
          dgettext("help", "episode 1"),
          "1992",
          dgettext("help", "id software"),
          "castle",
          "raycasting"
        ],
        icon: :icon_game_wolfenstein,
        description:
          dgettext(
            "help",
            "The grandfather of FPS games (1992) — 10 levels of castle-storming action in the shareware episode."
          ),
        see_also: [
          "feature-arcade-wolfenstein",
          "feature-arcade-doom-shareware",
          "feature-arcade-quake-shareware",
          "feature-arcade-halflife-uplink"
        ]
      },
      # ── Solo Arcade: Individual Half-Life Game ──────────
      %{
        id: "feature-arcade-halflife-uplink",
        title: "Half-Life: Uplink",
        category: dgettext("help", "Arcade: FPS"),
        keywords: [
          "half-life",
          "halflife",
          "uplink",
          "demo",
          "valve",
          "1999",
          dgettext("help", "black mesa"),
          dgettext("help", "gordon freeman")
        ],
        icon: :icon_game_halflife,
        description:
          dgettext(
            "help",
            "The official 1999 Valve demo — 3 unique levels not found in the full game, set in Black Mesa."
          ),
        see_also: [
          "feature-arcade-halflife",
          "feature-arcade-wolfenstein-3d",
          "feature-arcade-doom-shareware",
          "feature-arcade-quake-shareware"
        ]
      },
      # ── Solo Arcade: Individual ScummVM Adventure Games ──────────
      %{
        id: "feature-arcade-scummvm-bass",
        title: "Beneath a Steel Sky",
        category: dgettext("help", "Arcade: Adventures"),
        keywords: [
          dgettext("help", "beneath a steel sky"),
          "bass",
          dgettext("help", "revolution software"),
          "cyberpunk",
          "1994",
          dgettext("help", "dave gibbons"),
          "joey",
          dgettext("help", "union city")
        ],
        icon: :icon_game_bass,
        description:
          dgettext(
            "help",
            "Cyberpunk masterpiece by Revolution Software (1994) — escape Union City with your robot companion Joey."
          ),
        see_also: [
          "feature-arcade-scummvm",
          "feature-arcade-scummvm-drascula",
          "feature-arcade-scummvm-dreamweb",
          "feature-arcade-scummvm-fotaq",
          "feature-arcade-scummvm-lure",
          "feature-arcade-scummvm-soltys"
        ]
      },
      %{
        id: "feature-arcade-scummvm-drascula",
        title: "Drascula: The Vampire Strikes Back",
        category: dgettext("help", "Arcade: Adventures"),
        keywords: [
          "drascula",
          "vampire",
          "spanish",
          dgettext("help", "alcachofa soft"),
          "1996",
          "comedy",
          "parody",
          "dracula"
        ],
        icon: :icon_game_drascula,
        description:
          dgettext(
            "help",
            "Comic Spanish point & click adventure (1996): estate agent John Hacker meets Count Drascula, a vampire bent on ruling the world."
          ),
        see_also: [
          "feature-arcade-scummvm",
          "feature-arcade-scummvm-bass",
          "feature-arcade-scummvm-dreamweb",
          "feature-arcade-scummvm-fotaq",
          "feature-arcade-scummvm-lure",
          "feature-arcade-scummvm-soltys"
        ]
      },
      %{
        id: "feature-arcade-scummvm-dreamweb",
        title: "Dreamweb",
        category: dgettext("help", "Arcade: Adventures"),
        keywords: [
          "dreamweb",
          dgettext("help", "creative reality"),
          "cyberpunk",
          "top-down",
          "1994",
          "dark",
          "mature",
          "ryan"
        ],
        icon: :icon_game_dreamweb,
        description:
          dgettext(
            "help",
            "Top-down cyberpunk adventure by Creative Reality (1994): Ryan, a bartender, dreams of the Dreamweb. Rated 15."
          ),
        see_also: [
          "feature-arcade-scummvm",
          "feature-arcade-scummvm-bass",
          "feature-arcade-scummvm-drascula",
          "feature-arcade-scummvm-fotaq",
          "feature-arcade-scummvm-lure",
          "feature-arcade-scummvm-soltys"
        ]
      },
      %{
        id: "feature-arcade-scummvm-fotaq",
        title: "Flight of the Amazon Queen",
        category: dgettext("help", "Arcade: Adventures"),
        keywords: [
          dgettext("help", "flight of the amazon queen"),
          "fotaq",
          dgettext("help", "joe king"),
          "amazon",
          "1995",
          dgettext("help", "indiana jones"),
          "dinosaurs",
          "comedy"
        ],
        icon: :icon_game_fotaq,
        description:
          dgettext(
            "help",
            "Comic Indiana Jones-style adventure in the Amazon (1995) — pilot Joe King vs. a mad scientist's dinosaur plot."
          ),
        see_also: [
          "feature-arcade-scummvm",
          "feature-arcade-scummvm-bass",
          "feature-arcade-scummvm-drascula",
          "feature-arcade-scummvm-dreamweb",
          "feature-arcade-scummvm-lure",
          "feature-arcade-scummvm-soltys"
        ]
      },
      %{
        id: "feature-arcade-scummvm-lure",
        title: "Lure of the Temptress",
        category: dgettext("help", "Arcade: Adventures"),
        keywords: [
          dgettext("help", "lure of the temptress"),
          "lure",
          dgettext("help", "revolution software"),
          "1992",
          "medieval",
          dgettext("help", "virtual theatre"),
          "turnvale",
          "selena",
          "diermot",
          "ratpouch"
        ],
        icon: :icon_game_lure,
        description:
          dgettext(
            "help",
            "Revolution Software's first game (1992): Diermot escapes a cell in Turnvale, where the townsfolk go about lives of their own. Played with the mouse, or with taps and the pad on a phone."
          ),
        see_also: [
          "feature-arcade-scummvm",
          "feature-arcade-scummvm-bass",
          "feature-arcade-scummvm-drascula",
          "feature-arcade-scummvm-dreamweb",
          "feature-arcade-scummvm-fotaq",
          "feature-arcade-scummvm-soltys"
        ]
      },
      %{
        id: "feature-arcade-scummvm-soltys",
        title: "Soltys",
        category: dgettext("help", "Arcade: Adventures"),
        keywords: [
          "soltys",
          dgettext("help", "lk avalon"),
          "polish",
          "1995",
          "puzzle",
          "chief",
          "village",
          "leon",
          "wedding"
        ],
        icon: :icon_game_soltys,
        description:
          dgettext(
            "help",
            "LK Avalon's 1995 Polish comedy: the village chief brings back the groom who ran away from his daughter's wedding. Played with the mouse, or with taps and the pad on a phone."
          ),
        see_also: [
          "feature-arcade-scummvm",
          "feature-arcade-scummvm-bass",
          "feature-arcade-scummvm-drascula",
          "feature-arcade-scummvm-dreamweb",
          "feature-arcade-scummvm-fotaq",
          "feature-arcade-scummvm-lure"
        ]
      },
      %{
        id: "feature-virtual-spaces",
        title: dgettext("help", "Virtual Spaces"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "space",
          "virtual",
          "map",
          "avatar",
          "multiplayer",
          "walk",
          dgettext("help", "tile map")
        ],
        icon: :icon_community,
        description:
          dgettext(
            "help",
            "A multiplayer 8-bit virtual space built into every channel and every private conversation. Space, beside the tabs, opens it in a browser tab of its own — the conversation stays where it is, and the map gets a whole window instead of competing with the chat for the browser. Move with the Arrow keys, WASD or the on-screen pad in the bottom-right corner — tap for a single step or hold to walk continuously; Space or the pad's sword button swings your weapon. The line along the bottom is where you talk: what you type there is said in the conversation and pops up over your character. The translucent button in the top-right corner switches to fullscreen and back. Back to Chat, along the bottom edge, returns to the conversation."
          ),
        see_also: [
          "feature-space-talk",
          "feature-space-construct",
          "feature-space-office",
          "feature-space-game-room",
          "feature-choose-character",
          "feature-space-combat",
          "feature-space-emotes",
          "feature-space-tab",
          "feature-space-card",
          "feature-space-share"
        ]
      },
      %{
        id: "feature-choose-character",
        title: dgettext("help", "Making a Character"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "character",
          "avatar",
          "creator",
          "outfit",
          "hair",
          "hat",
          "skin",
          dgettext("help", "make character"),
          dgettext("help", "change character")
        ],
        icon: :icon_community,
        # Short sentences, each its own message: an engine keeps a short one
        # whole, and a button's name is the glossary's, not a guess.
        description:
          Enum.join(
            [
              dgettext("help", "When you enter a Space, you see the character creator first."),
              dgettext("help", "Each tab is one part of your character."),
              dgettext("help", "Each option shows how your character looks with it."),
              dgettext(
                "help",
                "Choose a piece to wear it, and a colour for each part that can be dyed."
              ),
              dgettext("help", "%{surprise} picks every part at random.",
                surprise: dgettext("help", "Surprise me")
              ),
              dgettext(
                "help",
                "%{walk_in} takes you into the map, where the others see you at once.",
                walk_in: dgettext("help", "Walk in")
              ),
              dgettext("help", "Next time, the creator opens with this character."),
              dgettext("help", "In the chat, its face is shown beside your nickname."),
              dgettext("help", "%{change} is next to the box you type in.",
                change: dgettext("help", "Change character")
              ),
              dgettext("help", "%{change} opens the creator over the map.",
                change: dgettext("help", "Change character")
              )
            ],
            " "
          ),
        see_also: ["feature-virtual-spaces", "feature-space-combat"]
      },
      %{
        id: "feature-space-talk",
        title: dgettext("help", "Talking in a Space"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "say",
          "talk",
          "bubble",
          "speech",
          "message",
          dgettext("help", "speech bubble"),
          dgettext("help", "talk in space")
        ],
        icon: :icon_community,
        description:
          dgettext(
            "help",
            "Type in the line along the bottom of a Space and press Enter or Say: the line is said in the conversation the space belongs to — the channel, or the private chat with the other person — and pops up as a bubble over your character for everyone in the space. Lines typed in the chat pop up the same way. Enter anywhere in the space puts the cursor in the line; Esc gives the keyboard back to the map, so the arrow keys walk again. /me works there too; every other command is typed in the chat."
          ),
        see_also: ["feature-virtual-spaces", "feature-space-combat"]
      },
      %{
        id: "feature-space-construct",
        title: dgettext("help", "The Construct"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "construct",
          "build",
          "portal",
          "gate",
          "chair",
          "table",
          "tree",
          "lamp",
          "door",
          "teleporter",
          "sign",
          "arcade",
          "floor",
          dgettext("help", "build"),
          dgettext("help", "furniture"),
          dgettext("help", "paint the floor")
        ],
        icon: :icon_community,
        description:
          Enum.join(
            [
              dgettext("help", "Every space has a Construct."),
              dgettext("help", "Everyone in the conversation can decorate it."),
              dgettext(
                "help",
                "Its green gate stands on the central island of the End of Time, a few steps from where you arrive."
              ),
              dgettext("help", "Press E beside the gate and answer Yes to go in."),
              dgettext(
                "help",
                "Choose a piece in the palette, then click the floor to place it."
              ),
              dgettext("help", "Press R to spin a piece."),
              dgettext("help", "A right-click removes a piece right away."),
              dgettext("help", "Press E next to a lamp, a door or an arcade cabinet to use it."),
              dgettext(
                "help",
                "When you stand next to a gate, an empty seat or a piece you can use, it gets a gold outline."
              ),
              dgettext("help", "A label above it shows what will happen."),
              dgettext("help", "Paint the floor from the Floor tab."),
              dgettext("help", "Each change appears at once for everyone inside."),
              dgettext("help", "The Construct is kept just as it was left.")
            ],
            " "
          ),
        see_also: [
          "feature-virtual-spaces",
          "feature-space-office",
          "feature-space-game-room",
          "feature-space-talk",
          "keyboard-shortcuts"
        ]
      },
      # ex_dna:disable-for-next-line help text: literal gettext data
      %{
        id: "feature-space-office",
        title: dpgettext("help", "space room", "The Office"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "office",
          "desk",
          "reception",
          "meeting",
          "door",
          "build",
          dgettext("help", "office"),
          dgettext("help", "furniture")
        ],
        icon: :icon_community,
        # ex_dna:disable-for-lines:2 help text: literal gettext data
        description:
          Enum.join(
            [
              dgettext("help", "Every space also has an office."),
              dgettext(
                "help",
                "Its wooden door stands on the central island of the End of Time, next to the green gate."
              ),
              dgettext("help", "Walk up to the door and press E."),
              dgettext(
                "help",
                "The office already has a reception, desks, a meeting table and a small kitchen."
              ),
              dgettext(
                "help",
                "The meeting table and the kitchen are behind glass walls."
              ),
              dgettext("help", "You can sit on its chairs and switch its lamps on and off."),
              dgettext("help", "Press E next to a glass door to open it, and again to close it."),
              dgettext("help", "Its furniture stays where it is."),
              dgettext("help", "Pieces are added the same way as in the Construct."),
              dgettext("help", "The office keeps everything that was added to it.")
            ],
            " "
          ),
        see_also: [
          "feature-space-construct",
          "feature-space-game-room",
          "feature-virtual-spaces",
          "keyboard-shortcuts"
        ]
      },
      # ex_dna:disable-for-next-line help text: literal gettext data
      %{
        id: "feature-space-game-room",
        title: dpgettext("help", "space room", "The Game Room"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "game room",
          "arcade",
          "pool",
          "ping-pong",
          "beanbag",
          "door",
          "build",
          dgettext("help", "game room"),
          dgettext("help", "arcade")
        ],
        icon: :icon_community,
        # ex_dna:disable-for-lines:2 help text: literal gettext data
        description:
          Enum.join(
            [
              dgettext("help", "Every space also has a game room."),
              dgettext(
                "help",
                "Its neon door stands on the central island of the End of Time, next to the wooden door of the office."
              ),
              dgettext("help", "Walk up to the door and press E."),
              dgettext(
                "help",
                "The game room comes with arcade machines, a pool table, a ping-pong table and computers."
              ),
              dgettext("help", "Press E next to an arcade machine to see which game it plays."),
              dgettext("help", "The other games are listed below it."),
              dgettext("help", "Press F next to a chair to sit down."),
              dgettext("help", "Its furniture stays where it is."),
              dgettext("help", "Pieces are added the same way as in the Construct."),
              dgettext("help", "The game room keeps everything that was added to it.")
            ],
            " "
          ),
        see_also: ["feature-space-construct", "feature-space-office", "feature-virtual-spaces"]
      },
      %{
        id: "feature-space-combat",
        title: dgettext("help", "Space Combat"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "combat",
          "attack",
          "sword",
          "hit",
          "damage",
          "hp",
          "knockout",
          "ko",
          dgettext("help", "sword fight"),
          dgettext("help", "health bar")
        ],
        icon: :icon_community,
        description:
          dgettext(
            "help",
            "Characters in a Space can spar with each other: press Space (or the pad's sword button) next to another character on their feet to land a hit. Each hit deals damage and shows a small health bar under their name; at zero HP the character is knocked down for a few seconds, then gets back up on their own with full health. A knockout never has any lasting effect — it is all in good fun."
          ),
        see_also: ["feature-virtual-spaces", "feature-choose-character", "feature-space-emotes"]
      },
      %{
        id: "feature-space-emotes",
        title: dgettext("help", "Greeting and Dancing"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "wave",
          "dance",
          "emote",
          "party",
          dgettext("help", "greeting"),
          dgettext("help", "dance")
        ],
        icon: :icon_community,
        description:
          dgettext(
            "help",
            "In a space, Q raises a hand to say hello. Z starts or stops a dance. Each one also has a button on the screen."
          ),
        see_also: ["feature-virtual-spaces", "feature-space-combat", "feature-choose-character"]
      },
      %{
        id: "feature-space-tab",
        title: dgettext("help", "A Space in Its Own Tab"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "space",
          "tab",
          "window",
          "browser",
          "address",
          "url",
          dgettext("help", "open in a tab")
        ],
        icon: :icon_community,
        description:
          dgettext(
            "help",
            "A space always runs in a browser tab of its own. Space, beside the conversation's tabs, puts the space's card in the conversation rather than opening it; Join on that card is the door, for you and for everybody reading. Pressing it again does not make a second space or a second address — it writes that one card again at the bottom, so you never have to go looking for it. Press it twice in a row and you get one card, because the second press has nothing to bring down. A space has no beginning and no end, so its address stays good: bookmark it and it takes you back."
          ),
        see_also: ["feature-virtual-spaces", "feature-space-card", "feature-space-share"]
      },
      %{
        id: "feature-space-card",
        title: dgettext("help", "Who Is in the Space Right Now"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "space",
          "card",
          "who",
          "inside",
          "gathering",
          dgettext("help", "someone is in the space")
        ],
        icon: :icon_community,
        description:
          dgettext(
            "help",
            "Walking into an empty space posts a card in the conversation it belongs to, so everybody reading can see that something is happening and follow it in. The card counts who is inside while it lasts, and once the last person leaves it becomes the record of what happened: how long the gathering ran, and how many people came. Walking into a space somebody is already in posts nothing — one gathering, one card. Only a registered nickname posts one; a guest still walks in as usual."
          ),
        see_also: ["feature-virtual-spaces", "feature-space-tab", "feature-space-share"]
      },
      %{
        id: "feature-space-share",
        title: dgettext("help", "Inviting Someone to a Space"),
        category: dgettext("help", "Virtual Spaces"),
        keywords: [
          "share",
          "link",
          "invite",
          "url",
          "space",
          "paste"
        ],
        icon: :icon_btn_link,
        description:
          dgettext(
            "help",
            "Share, on the character creator, mints a link and opens it in a small window with Copy and Revoke beside it. Pasting it into a conversation draws a card instead of a bare address. That link names the place rather than one evening in it, so it keeps working after everyone has gone home. It carries which space it is and never permission to be in it: a channel's space still asks whoever follows the link to be in that channel, and a private space still belongs to its two people. Only a registered nickname can mint one."
          ),
        see_also: ["feature-virtual-spaces", "feature-space-tab"]
      }
    ]
  end
end
