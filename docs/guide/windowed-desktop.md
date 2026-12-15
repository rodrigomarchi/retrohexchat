# Windowed desktop UI (retro desktop)

Read when adding or changing a window, dialog, taskbar entry, or Start menu item in the classic desktop shell.

Part of the [Agent Guide](../AGENT-GUIDE.md) (§7). Section numbers there are stable — `§7` still means this file.

---

- Each feature lives in a `desktop_window` — client-side chrome owned by a
  `WindowManagerHook` (position/size/z-order/min-max/open remembered in tab memory per `persist_key`) wrapping a
  **stateless panel** fed by assigns. The island is only the window **body** — mount the
  `live_component` inside the `desktop_window` slot. `cid` and change-tracking work through the
  function-component slot; you do NOT hoist the wrapper into a LiveView.
- **An island drives its own window** via
  `push_event("window_command", %{action: "open"|"close"|"flash", id})`, which works from
  inside `update/2` (not just `handle_event`) because the hook's `this.handleEvent` is global,
  not element-scoped. A window's `on_close` event becomes a thin host adapter that
  `send_update`s the island (preserves the testid + Playwright contract).
- **Closing a window only hides it** (visibility class); it must NOT unmount the island or its
  hook — critical for features whose hook/data channel must stay alive the whole connection
  (WebRTC/file/game). Islands with a live hook are **always mounted**. Add a test asserting the
  hook (`phx-hook="…"`) is still in the DOM after close.
- Preserve the `h-full` chain: the island root wrapper needs `class="h-full"` (or `"contents"`)
  so the panel's `flex-1`/`h-full` layout survives inside `window_body`.
- **Taskbar badges and any cross-cutting aggregator window stay on the host.** The island
  mirrors a minimal summary up via `send(self(), {:feature_summary, key, summary})`; the host
  stores it. The summary shape is the **union of what every host reader needs** (badge + status
  strip), mirrored via `Map.take/2` — check all host template readers first, not just the badge.
  The `handle_info({:feature_summary, ...})` clause must sit above the catch-all (see [`liveview-islands.md` §6.6](liveview-islands.md)); a
  badge-glyph test is the canary. PubSub subscriptions stay on the host; feature `handle_info`s
  become thin adapters → `send_update`.
- **Don't extract a small, churny cross-cutting aggregator** (a connection/stats window that
  reads a bit of every feature). Keep it in the host and feed it via summaries — moving it just
  relocates the coupling.
- **A desk carries no chrome.** Menus and status belong to a window, not to the screen:
  `desktop_window/1`'s `:menu` slot (a `menu_bar` under the title bar) and `:status` slot
  (`window_status_bar_field` elements — fields, not a second frame). All five shells work this
  way; `desktop/1` has no header slot to put a strip in. The manager decides strip-vs-icon-rail
  from the window's own width against the menus its bar carries, so a bar with three menus
  survives a narrower window than one with seven.

### 7.0 Satellites: one window, and no chrome around it

Every screen in this app runs this shell, and each one that is not the chat runs it with
**no taskbar and no Start menu** — one pinned, maximised window and a status bar.
That is a decision, not an omission:

- The Start menu is a **superset of every menu bar**, grey where a screen cannot
  reach — +177 nodes, +17 KB raw, +1 KB gzip per screen. On the chat's desktop
  every one of those entries leads somewhere. On a single-purpose satellite they
  are 177 rows that do nothing, on every satellite there is.
- What a satellite owes instead is the way **back**: `← Chat` in the status bar,
  always visible, which focuses the chat tab when there is one
  (`Components.UI.SurfaceTabLink.back_to_chat/1`). A space on its map carries it
  on the say bar instead, the one line under the map.

`payload_budget_test.exs` holds every satellite to it, so a Start menu added by
reflex fails a test rather than costing nodes nobody looks at.

**A tab you already have is not opened again.** `RetroHexChat.Surfaces` monitors
every surface process and knows the address of each, so "open in a tab" draws as
"go to the tab" when that address is already open; the click asks the existing
tab to come forward over a `BroadcastChannel` and falls back to the plain link
when nothing answers within 300 ms. Focusing is the bonus and degrading is the
requirement: `window.focus()` from a background tab is refused often, and
silently. Use `Live.OpenSurfaces` to read the set and `surface_tab_link/1` to
draw it — never a hand-written anchor, because the shape has two states now and
the wrong one is destructive (a second tab of a P2P session *moves the session
into it*).

### 7.0.1 The pages of the site: window groups

A page of the site opens over the chat as a **group of windows**. Every
public page is a group of one: its sections are the tabs of one window
(`Window.tabbed/2`), or the window is the program's own (§7.0.3) — a page
that opened a window per section covered the desk, and one window reads
better. Help, an
invitation and sign-in are one window each (ids `doc-help`, `doc-join`,
`connect`). Every page lives in a slot
(`Site.Registry`): all pages of the site share `:site`, the way a browser shows
one page at a time, so help and sign-in open beside the page, not instead of it.

- **A window is declared once.** A page lists its windows in `load/2` as
  `Site.Window` entries, in the order they open: id, title, icon, size, status
  bar fields, an optional shorter taskbar label — and `body`, the function
  component that draws what the window holds (a template of its own under the
  page's directory, `embed_templates "features/*"`). Nothing else names a
  window's title, size or contents, as `WindowRegistry` keeps them for the chat's
  windows; the desktop draws every window from its entry
  (`Components.UI.Site.Document`). The site's About is declared the same way
  (`Site.About`), and the page list itself is `PublicPages`, which
  `Site.Registry`, the desktop's icons and Start ▸ Navigate all read.
- **Every body is an island, fed by values.** `Site.WindowBody` receives the
  window and what its page loaded — values that change only when the page does —
  and calls the body itself. Never hand a body to an island as a slot: a slot is
  the parent's markup and re-renders with the parent, and the parent here is the
  chat. For the same reason the desktop passes `site_documents/1` `@docs` and
  `@doc_order`, never `assigns`. `site/window_body_test.exs` fails if a chat
  re-render reaches a window's island.
- **The group is the window manager's.** Windows carry `data-window-group`; the
  group's root says whether they start open, whether the first takes the front,
  and which page they are (`data-document-address`) — the same window id met
  again on another page (`site-intro`) is that page's window and starts afresh.
  What opening a group does is decided in `lib/window_manager/window_groups.js`
  (`planOpenGroup`): a group with nothing open opens whole and is laid out with
  the page cascade, a page that just arrived is laid out, and one already on the
  desk comes forward without undoing what the reader closed.
- **The address is the page in front.** A focus the reader gives a page's window
  is reported (`window_focused` with its `slot`) and `Site.Documents` replaces the
  address with that page's; closing a page's last window is reported
  (`document_closed`) and the address goes to the page behind, or to the chat.
  Clicks on the taskbar, Start menu and desktop icons are the reader's; only a
  `window_command` from the server, and the layout it causes, is not reported
  back. Before the chat has started, everything the manager would report is held
  (`wm:deferred-push`) and sent in order once it has.
- **The home is the chat.** A visitor arriving at `/` gets the chat in front and
  the home's windows on the desk, closed — their words in the HTML. Coming to the
  home again from within the desktop — the Welcome icon (`open_page`), Start ▸
  Navigate ▸ Home, a move back — opens them.
- A new page is a `Site.Page` module with its `Site.Window` entries and their
  body templates, an entry in `PublicPages` (or `Site.Registry`, for an address
  no menu names) and a route in the `:desktop` live_session; nothing in the
  chat's template changes.

### 7.0.2 Folders inside folders, and groups inside groups

A desktop folder (`Components.UI.DesktopLaunchers`) may hold folders, to any
depth, and the Start menu shows the same tree as groups inside groups. It is a
property of the desktop, not of one feature: the game catalogues are the first to
use it (Retro Games and the Arcade hold a folder per category), and anything else
that outgrows one folder takes the same shape.

- **Declare the tree once.** A folder inside a folder is an item built with
  `DesktopLaunchers.folder/6` — window id, id, label, icon, items, and
  `view: :icons | :cards`. Its items are the usual ones (`window`, `action`,
  `patch`, `link`, `separator`) or folders again; a `:cards` folder holds
  `DesktopLaunchers.card/3`s and draws them as screenshot cards
  (`Landing.GameCards.game_card/1`) in a grid that follows the window's width.
  Window ids extend the parent's: `desktop-launcher-arcade` holds
  `desktop-launcher-arcade-fps`.
- **Everything else follows from it.** Every folder in the tree gets a
  client-owned window (`open={false}`, like the top-level folders) and a taskbar
  button, and the Start menu renders it with `start_menu_folder/1`: a submenu
  whose first row opens the folder's window, then its items, recursing into any
  folder among them. Its rows are drawn by the same `group_item/1` that draws
  every group's, so any kind a desktop folder holds works in the menu too.
- **Where to put a folder.** In a group of `AppGroups` (Tools, Accessories,
  Automation, Account), as one more item: the desktop folder and the Start menu
  group both read that list, so both nest it. The game catalogues are top-level
  folders of their own (`DesktopLaunchers.catalogues/0`, listed under Start ▸
  Games). Test ids follow `folder_key/1` — the window id without its
  `desktop-launcher-` prefix, `arcade-fps` — so two folders with the same name in
  different parents never collide.
- **The menu nests in the window manager.** Opening a group keeps every group
  above it open and shuts the rest (`startSubmenuPath`), so one path of flyouts
  shows at a time; a flyout that would leave the screen opens to the left of its
  row (`placeStartSubmenuPanel`). On a phone the menu drills one level per tap: a
  group with an open group inside it is marked `data-submenu-child-open`, and the
  CSS hides its row and its other entries so the inner group's row becomes the
  header that leads back. A server patch puts back the whole path from the
  deepest open group's key, keeping the level and the scroll the reader was on.
- **Depth is not a way to make room.** The root of the Start menu has a height
  budget (`start_menu_symmetry_test.exs`), but a row hidden two levels down is a
  row nobody finds. Nest what is naturally a catalogue — many entries of one
  kind, sorted into kinds — not unrelated features.

### 7.0.3 A program's page is the program's window

When the desktop already has a window that explains a program — a PC's
window (`PcWindow` + `PcCatalog`), with its tabs and sheets — its public page
is **that window, one, in front of the chat**: not a group of section windows
saying the same things in other words. Two texts for one program drift apart
the day after they are written, and a desk covered in seven windows reads
worse than one with tabs. Every program's page is built this way
(`Site.Pages.ProgramPage`): the desktop PCs' (`/dos`, `/reactos`,
`/kolibrios`, `/riscos`, `/atarist`, `/dsl`, `/pdp11`) are their windows;
Hex Paint's, ASCII Art's and Hex Radio's (`/paint`, `/ascii-art`, `/radio`)
are their sheets (`Components.UI.ProgramSheet`, the words in
`ProgramSheets`), which the chat opens from the program's Help > About — or,
on Hex Radio, its `?` key — as `paint-about`, `ascii-art-about` and
`radio-about`.

A page with no program window behind it keeps declaring its sections as
`Site.Window`s and hands them to **`Window.tabbed/2`**: one window, a tab per
section, each drawn by its own body (`Components.UI.Site.TabbedPage`), the
intro — with the page's `h1` — the tab it opens on. Its tabs switch in the
browser; every section is in the first HTML. Under the intro, a **Contents**
list names the other tabs, a button each that opens its tab (`Tabs.show_tab/2`).
`/games` is built this way, and
an Arcade game's page keeps the games beside it as the last tab of its home.

To move a page onto its program's window:

1. **Shoot it first** — desktop and phone, visitor and member
   (`make e2e.shots FILE="tests/accessory-pages.spec.ts -g <path>"`), to
   compare after.
2. **Diff the words.** List what only the page says. Each piece moves *into
   the window*, for everyone, keeping its msgid so the 13 translations come
   with it: the page's heading and paragraph become the first tab's, drawn by
   `PcCatalog.intro_head/1` (`heading="h1"` on the page, `h2` in the chat); a
   page picture becomes the top of its category's tab (`category_feature/1`). "How to get in" is not
   carried: the way in is the platform's own (below).
3. **Declare the page with `Site.Pages.ProgramPage.load/2`**: the head
   (`Accessory.head/1`: title, description, card, JSON-LD) and one window,
   `flush: true` at the chat window's size, whose body mounts the PC's island
   under an id of its own (`<key>-page-sheet`), so it never collides with the
   chat's copy of the window.
4. **The way in is the sign-in window.** A visitor browses every tab and
   sheet — component events never reach the visitor gate — and the window's
   Open button patches to `Paths.visitor_sign_in_path/2` in the same tab
   (`sign_in_path`), which names the program and returns to it. A member's
   Open behaves as in the chat.
5. **Delete the page's templates**, re-extract gettext and merge the domains
   it used (`make i18n.gettext.extract`, `make i18n.gettext.merge
   DOMAINS=landing,<pc> APP=web`): the diff must be removals and `#:` drift
   only.
6. **Tests:** one window in the group, one `h1`, the category pictures, the
   visitor's Open patching to sign-in without `target="_blank"`, a sheet
   opening for a visitor, the member's Open as before
   (`accessory_pages_test.exs`, `accessory-pages.spec.ts` PW43); then shoot
   the same states again and read them zoomed.
7. **Keep what search engines read.** The page is indexed first, looked at
   second: title, description, canonical, hreflang, card and JSON-LD come
   from `Accessory.head/1` unchanged; the one `h1` is the first tab's; the
   PC's screen is fetched first on the page (`fetchpriority="high"`, never in
   the chat); the help topics stay linked (`PcCatalog.help_section/1`, at the
   end of First steps). Compare the new HTML with production's, page by page
   and in one other language, before shipping: inactive tabs are in the HTML,
   hidden — indexed, but no longer what the reader sees first.

### 7.1 Chat: managed windows (server-owned lifecycle)

An island whose hooks or data channels must outlive a close is kept **always mounted** (rule
above) — the P2P session's islands, at the session's own address, are the case that named it. A second kind — **`managed` windows** — coexists.
The chat is one `pinned default_maximized` window (never closable); the former modals are windows;
confirmations/transient prompts stay modal `UI.Dialog`; persistence is ON (`persist_key="chat"`,
unique per LiveView).

- **Adding a chat window — the steps, and what catches each.**

  | Step | Where | Caught by |
  |---|---|---|
  | Declare it: id, title, icon, geometry, `managed?`, `opener:` (or `admin:`), `family:` | `ChatLive.WindowRegistry` | `window_registry_test.exs` (ids, icons, geometry, taskbar reachability) |
  | The island (`use DialogIsland`) and its panel | `live/chat_live/components/`, `components/ui/dialogs/` | — |
  | Draw it. Island needs only `session` → `island:` on the entry and one `<.registered_window id=…/>` line; otherwise a `<.desktop_window {WindowRegistry.attrs(id)}>` block (title, icon and geometry come from the entry) | `desktop_live.html.heex` | `window_registry_test.exs`: every window drawn exactly once, admin blocks gated |
  | Open it. An event that only opens → `opener:` on the entry (`WindowOpenEvents`, or `AdminEvents` for `admin:`); opening with server work → that window's own `*Events` hook in `event_hooks/0` | registry or `live/chat_live/*_events.ex` | `window_registry_test.exs` (openers unique, admin and plain disjoint) |
  | List it. Admin/System → automatic from the registry; Tools, Automation, Account → one line in `AppGroups` (Start menu and desktop folders both read it); the menu bar's classic menus are written by hand | `components/ui/shell/app_groups.ex`, `menu_bar_app.ex` | `window_registry_test.exs` (every group window registered), `start_menu_superset_test` |
  | Help topic, User Interface category | `HelpTopics` + `controllers/help_content/` | `help_content_coverage_test.exs` |
  | Strings in every locale | `make i18n.gettext.merge` | `make i18n.gettext.check` |

- **Managed vs always-mounted — the decision.** `managed` = the host mounts/unmounts the island
  (`managed?: true` on its `WindowRegistry` entry, read through `WindowRegistry.managed_ids/0`, + an
  `open_windows` MapSet assign; render the window
  `:if={"<id>" in @open_windows}` with the `managed` attr). Choose `managed` ONLY when the island
  holds no state that must survive a close AND receives no `send_update` while closed — closing is
  then a clean reset. Otherwise keep it **always-mounted** (`open={false}`, client owns
  visibility): the island accumulates state while hidden (UrlCatcher) or receives passthrough data
  while closed. "Receives updates while closed" forces always-mounted only when the updates target
  the ISLAND; if they mutate the host read-model, a managed island gets fresh state at mount
  (NotifyList is managed despite live buddy updates).
- **One opener: `Windows.open/2`.** Every server entry point (menu bar / toolbar / keyboard
  `dispatch_action` / commands) calls it — it adds the id to `open_windows` when managed and pushes
  `window_command open` either way (open/focus, never toggle, never duplicate). Start-menu items are
  `window_item` (client `data-window-open`) EXCEPT when opening implies a data load — then keep a
  server `app_item` so the fresh data is fetched (ChannelList).
- **Mount-state rides `mount/3`, never a post-mount `send_update`.** A managed island loads its
  initial data in its own `mount/3` (`assign(:bots, Queries.list_bots())`) so it travels in the
  mount's main diff — always DOM-safe. Delivering initial data via a post-mount `send_update` (even
  deferred) RACES the managed-window mount patch client-side: the component-only diff merges into
  the virtual tree but never mutates the DOM, so the data silently never appears. `Windows.open_with/4`
  (defer one hop) is for a DIRECTIVE to an island that owns the data lifecycle (which tab to select,
  an auth mode) — not for initial data. This class is invisible to ExUnit; **only E2E catches it.**
- **Optimistic stream rows: key by the id the echo will carry.** Seed an optimistic channel row
  with the persisted DB id (`Server.send_message` returns `{:ok, id}`), never a temp id you swap on
  the echo. Phoenix `stream_insert` UPDATES an existing id in place; a fresh id APPENDS at the tail,
  so a temp→real swap reorders/duplicates under rapid sends (paste). Same rule kills the
  pending-reconciliation bookkeeping entirely.
- **Panel extraction for a big dialog.** Add a `windowed` flag to the design-system `*_dialog/1`:
  windowed → a bare `<div id="#{@id}-content" data-testid="…-panel">`; else → the `<.dialog>`
  wrapper (showcase keeps it). Move the shared body into a private no-attr `*_body/1`/`*_tabs/1`
  that both branches render via `{assigns}` spread — no re-declaring ~90 attrs. The island passes
  `windowed`; the window chrome (title bar / close X) replaces the modal header/footer.
- **Admin-gated windows.** The opener event's admin check IS the server-side authorization for a
  forged `window_open` (the generic `window_open` handler adds any managed id to `open_windows`
  without gating). The window's `:if={admin?(@session) and …}` render guard is defense-in-depth —
  no admin content in a non-admin's DOM. Test both.
- **Island → host command dispatch is always delegated.** Never call a host-level function that
  reads host assigns (`CommandDispatch.dispatch_command_*`, which touches `show_status_tab`) on the
  island's component socket — KeyError crash. `send(self(), {:admin_console_command, name, args})`;
  the host runs it on its full socket and reflects the result back via `send_update`.
- **Escape is layered client-side** (WM menus → `data-escape-guard` overlays → topmost unpinned
  window), stopPropagation'd when consumed. The server `dismiss_topmost` ladder therefore only ever
  sees the non-window overlays (modal survivors + search/notice). New Escape-owning overlays carry
  `data-escape-guard`.
- **Test contract shift.** A migrated window has no `#<id>-show-trigger`; assert with the window
  `data-testid`, `has_element?(view, "#<id>-content")`, `render_hook(view, "window_open"/
  "window_closed")`, and `assert_push_event(view, "window_command", %{action: "open", id})`. E2E
  page objects target the window testid + `[data-window-control="close"]` (the X lives outside the
  panel). And: the Playwright config uses `reuseExistingServer` — after an Elixir change, kill the
  stale server on its port (`lsof -ti:<port> | xargs kill -9`) or you validate old code.
- **A program that runs a heavy page goes to a tab of its own, never an iframe in a window.**
  An iframe of `static.retrohexchat.app` is the same *site* as the chat, so the browser keeps both
  in one process and they share the main thread: the DOS Prompt's PC (v86) ran in a window once
  and was moved to `/play/dos` in a new tab, like the arcade's games. The window explains the
  program and links the tab; the link records what it must on `phx-click`, and the browser opens
  the tab on the click itself (a tab opened later from a server event is a blocked pop-up). Every
  PC (the DOS Prompt, ReactOS) is one such window, built on `PcWindow` + `Components.UI.PcCatalog`:
  a new PC is a content module, a catalogue and a `use`, never a copy of another PC's window.
- **A popup anchored inside a scroller is `fixed`, never `absolute`.** A scroll container clips on
  *both* axes — `overflow-y: visible` is not honoured when the other axis is `auto` — so an
  `absolute bottom-full` flyout out of the `overflow-x-auto` taskbar is cut off and its clicks land
  on whatever is behind it. Playwright reports this as `subtree intercepts pointer events` on an
  element it also calls "visible, enabled and stable". Follow the taskbar context menus: a `fixed`
  panel positioned by the hook from the trigger's `getBoundingClientRect()`, clamped to the viewport.
- **Every popup root owns its own data attribute.** `data-taskbar-group` is not `data-start-submenu`
  is not the menu bar's submenu attribute. Different roots, different hooks — sharing the attribute
  makes one panel close the other. This has bitten three times.
- **Merge instead of extracting when tabs are one surface with a discriminator.** List each assign
  and assign it to a tab: nothing shared → independent features, extract; shared snapshot but
  divergent content → leave them as separate tabs; same surface with a discriminator → merge. The
  merge signature is mechanical — tabs already share a render function, near-identical
  sub-forms, assigns in parallel triples (`*_selected` ×3), handler families in parallel, derived
  getters differing only by key. Three or more signals and the merge is safe; one or two, stop —
  that's coincidence of shape, not of meaning. Merging is **not** a cheap way to cut tab count: if
  the lists came from different services or had different permission gates, the selector would hide
  a real difference. Unlike extraction, nothing is created before deleting — collapse in place, from
  the innermost sub-form outward, and let the discriminator dictate the whole vocabulary (one
  testid, not N; the dispatch table in the island, the labels in the presentational component).
