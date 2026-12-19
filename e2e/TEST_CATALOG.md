# E2E Test Catalog

Index of the browser-level Playwright suite.

**The specs are the source of truth.** Each `e2e/tests/*.spec.ts` documents its own
flows in an `@flow` header; the index below is generated from those headers by
`scripts/catalog.mjs`. Do not edit the generated block — edit the spec, then run
`make e2e.catalog`. `make ci` fails if the two disagree.

Everything outside the generated markers is hand-written and stays that way.

Planned-but-unwritten journeys live in [`TEST_BACKLOG.md`](TEST_BACKLOG.md), not
here: this file describes what the suite _does_, the backlog describes what it
does not. A flow only appears below once a spec actually covers it.

## Operating Rules

- Strict black-box: no test-only routes, no DB reset endpoints, no HTTP seeds, no backdoors.
- Every prerequisite must be created through browser actions inside the spec.
- Use unique nicknames, channels, bot names, messages, and settings per run.
- Selectors: `data-testid` first, then stable `id`, then role/name. Never Tailwind classes.
- Page Object Model lives in `e2e/pages/*.ts`; specs should read like scenarios.
- Chat never steals focus. Incoming PMs, channel messages, invites, perform/autojoin, and reconnect flows should use indicators/tabs until the user clicks.
- If a focused browser spec exposes product behavior a real user would consider broken, fix product behavior or explicitly decide otherwise before weakening the assertion.
- For E2E-only changes, run the focused spec and TypeScript checks if Page Objects changed.
- For product code changes, run the focused E2E spec and `make ci`.

## Run Commands

Run focused Playwright commands from `e2e/`.

```bash
make e2e.install
make e2e.db.setup
SLOW_MO=300 npx playwright test tests/<spec>.spec.ts --headed
npx tsc --noEmit
make ci
```

```bash
make e2e.catalog          # regenerate the index from the spec headers
make e2e.catalog.check    # verify it is current (also runs in make ci)
```

## Status Legend

- `done` - implemented and passing.
- `block` - intentionally not runnable until a safe black-box strategy exists.

## Intentional Block

| #   | Reason                                                                                                                                                                                                                      |
| --- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| M13 | Confirmed `/admin nuke --confirm` is destructive. Keep only the non-confirming help/confirmation path in the shared E2E DB until a separate disposable E2E profile exists and still satisfies strict black-box constraints. |

## Page Objects

| Page Object            | Status | Purpose                                                                  |
| ---------------------- | ------ | ------------------------------------------------------------------------ |
| `pages/ConnectPage.ts` | done   | Connect/register/auth flows and `uniqueNickname()` helper                |
| `pages/ChatPage.ts`    | active | Chat shell locators and shared high-level actions (incl. the game folders) |

## Notable Product Fixes Found By E2E

- Send button was permanently disabled because the client character counter did not sync button state.
- `/help` text referenced F1 even though the full help system is menu-driven; copy was corrected.
- PM unread indicators now use the same PM key shape as conversations/tabs.
- Reconnect UI hook is mounted in the app shell and preserves typed drafts across disconnect/reconnect.
- History pagination for channel and PM windows now loads older rows in chronological order without duplicate messages.
- Reply preview updates now reinsert complete stream items and survive parent edit/delete.
- PM edit/delete events now preserve edited/deleted metadata in the rendered stream.
- Slash command parsing now trims leading whitespace, handles bare slash input, and preserves free-text argument spacing.
- Command autocomplete now groups registered commands by category and keeps the complete registry visible for an empty `/` trigger.
- Sensitive NickServ-style commands are excluded from browser history and recent-command ranking, including PM and automation variants.
- Message rows now allow the content grid item to shrink and wrap long unbroken text inside the chat layout.
- Cancelling a blocked multi-line paste now returns focus to the chat input.
- Reply parent navigation now resolves current LiveView message DOM ids and runs through the mounted message-list hook.
- Reply parent navigation now reports when an older parent is not currently loaded instead of silently doing nothing.
- Search highlights now reapply when paginated messages enter the DOM, and history-mode counts avoid double-counting loaded matches.
- Search result navigation now scrolls the containing message row and chat auto-scroll ignores internal highlight DOM mutations.
- Switching to Status now clears the visible search UI just like channel and PM switches.
- Failed temporary `pending_*` channel messages can now be removed from the local stream through Delete.
- Chat message timestamps now have a stable `data-testid` for timezone/format coverage.
- Channel List menu action now opens as well as closes the dialog.
- Search opened from View now focuses the search input.
- Chat input draft is synced to LiveView so unrelated rerenders do not clear typed text.
- Dialog focus and close paths now restore focus and keep server-side state in sync for title close, backdrop, Escape, and cancel flows.
- Help menu now exposes Shortcut Cheatsheet.
- Reconnect UI disables destructive File/View/Tools menus while keeping Help accessible.
- Highlight dialog color picker now accepts the shared color-picker `index` payload and stores the selected IRC color.
- Sound Settings now renders domain sound values with human labels, sends selected sounds to LiveView, and avoids sticky client-side select labels that outlive Cancel/reopen.
- Flood Protection dialog now unmounts when closed so canceled numeric edits do not survive in hidden browser input state.
- Perform dialog now wires Auto-Join tab selection/actions to `autojoin_*` events, and Auto-Join edit submits its disabled channel through a hidden field.
- Autorespond rules now reject empty commands, and the dialog table renders domain `trigger_event`/`channel_filter` fields instead of stale display keys.
- Custom Menus now reject empty/chained commands on add and edit, validate duplicate labels on edit, and expose stable row/form test ids.
- Alias entries now reject empty expansions, warn when an alias directly expands to itself, and expose stable row/form test ids.
- Address Book contact notes now surface in the hover card and `/whois` output for contextual lookup.
- `/clear` now also resets pagination state so scroll history loading cannot immediately repopulate a locally cleared window.
- Nick color changes now refresh the active chat stream so existing rows and future rows use the updated Address Book/context-menu color.
- Address Book Control and ignore-list persistence now include the `notices` ignore type, and `/ignore` help text documents it consistently.
- Conversations sidebar now renders Popular Channels from the channel-directory read-model and keeps Browse All Channels in that same section.
- Channel List close preserves the current filter search, and Browse All Channels from the conversations sidebar reapplies it to the refreshed channel list.
- Conversations sidebar context menus now support PM mute/copy actions, and PM mute suppresses sound/title flash while preserving unread indicators.
- Closing channel or PM tabs now clears unread/flash state so reopening the same conversation does not resurrect stale unread indicators.
- Remote nick changes now rename existing PM conversations and carry unread/mute/flash state to the new nick, preventing duplicate stale PM tabs.
- Nick-change remount now preserves the user's joined channels and active window by retargeting reconnect state from the old nick to the new nick.
- `/nick` now blocks active nickname collisions before confirmation, preventing accidental takeover/disconnect of the user already holding that nick.
- `/whowas` now detects online users and points to `/whois` for current information instead of returning a misleading missing-cache response.
- Whowas retention is now configurable through `/admin server set whowas_retention_seconds`, allowing safe verification of expiry behavior through normal admin UI.
- Away changes now broadcast to open channel views, refresh nicklist status, and keep nicklist hover cards in sync.
- Topic bar now receives the active channel mode string, making slash `/mode` changes visible in the channel header.
- Channel ban masks now match wildcard nick hostmasks for joins, knocks, and lower-rank ejections instead of exact nick only.
- Channel membership PubSub updates now ignore inactive-channel membership/away events for the visible nicklist, preventing cross-channel duplicates.
- Invite exceptions now use the same nick hostmask matcher as bans, so Channel Central Hostmask entries work for invite-only joins.
- `/cs register` now marks the live channel process as registered immediately, so later joins and mode persistence do not depend on process restart.
- Server bans now display a human-readable reconnect alert and prevent banned existing sessions from reopening `/chat`.
- `/admin log` now includes non-empty audit details such as ban reasons instead of hiding the persisted metadata.
- Bot creation from the management dialog now reports changeset field errors and converts the displayed cooldown seconds to milliseconds.
- Bot Management now renders enabled/disabled status from persisted bot state and lists capability names without crashing on capability maps.
- Timers now capture their creation window, target that window when firing, and restore the user's active tab so delayed commands cannot steal focus.
- P2P, call, sendfile, and game commands now reject registered targets who are offline before creating sessions or invite messages.
- P2P and game invite handling now respects invite-specific ignores for PM invite cards, status notifications, and session creation while leaving message-only ignores scoped to channel messages.
- P2P session close/expiry/failure notifications now originate from the session server and reach both participants' chat windows even if only one user opened the lobby.
- P2P media permission failures now show actionable browser-permission guidance once instead of duplicating the same error in the lobby chat.
- P2P video calls now render remote muted/camera-off indicators from the peer media state already broadcast by the session.
- P2P audio-to-video upgrade responses now clear or promote local responder state so both peers can decline, retry, and accept upgrades coherently.
- P2P file-transfer cancellation now preserves file context and renders `Cancelled` instead of mislabeling the transfer as failed.
- P2P file-transfer validation errors now remain visible in the lobby and keep the file picker usable for a corrected file.
- Autojoin and reconnect rejoin now use background channel joins so no-focus-steal does not reload the active chat and wipe command output.
- Solo arcade sessions open external static game pages directly instead of embedding them in a local iframe blocked by the external frame-ancestors CSP.
- Same-nick takeover now waits for the previous LiveView to finish channel cleanup and skips duplicate terminate cleanup, preventing the old session from removing the new session's `#lobby` membership.

<!-- BEGIN GENERATED INDEX -->

## Coverage

- **323 spec files** under `e2e/tests/`.
- **972 Playwright `test()` cases**.
- **912 documented flows**, 911 done, 1 not done.
- **Every spec documents its own flows.**

## Flow index

Grouped by section. Every row comes from an `@flow` line in the spec itself.

### Auth And Lifecycle

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| A | Brand-new user registers a nickname in the sign-in window and lands in the chat | `tests/connect-flow.spec.ts` | done |
| B | Register a nick, disconnect, reconnect with correct password lands in the chat | `tests/returning-user.spec.ts` | done |
| C1 | Empty nickname keeps Connect disabled | `tests/nickname-validation.spec.ts` | done |
| C2 | Nickname longer than 16 chars shows inline error | `tests/nickname-validation.spec.ts` | done |
| C3 | Nickname containing a space shows inline error | `tests/nickname-validation.spec.ts` | done |
| C4 | Nickname starting with a digit shows inline error | `tests/nickname-validation.spec.ts` | done |
| D | Returning user wrong password shows error; retry with correct password works | `tests/returning-user.spec.ts` | done |
| E | Register step password mismatch shows inline error | `tests/register-validation.spec.ts` | done |
| F | Register step short password shows inline error | `tests/register-validation.spec.ts` | done |
| G | Back button returns from register/password to nickname | `tests/navigation.spec.ts` | done |
| H | The chat's old address `/chat` (and `?join=`) redirects permanently to the desktop: without a session that is the visitor's read-only chat, never a bounce to `/connect` | `tests/chat-guard.spec.ts` | done |
| I | `/connect?reason=expired` surfaces session expired message | `tests/disconnect-reason.spec.ts` | done |
| J | `/connect?reason=disconnected` surfaces session ended message | `tests/disconnect-reason.spec.ts` | done |
| K | A second browser context with the same nickname leaves the first one connected | `tests/multi-tab-takeover.spec.ts` | done |
| K2 | A game surface tab and the chat tab coexist in one browser context, and a second chat tab disturbs neither | `tests/surface-multi-tab.spec.ts` | done |
| K3 | A game address with no session lands on connect and reaches the game once the nickname is registered | `tests/surface-multi-tab.spec.ts` | done |
| K4 | A shared game link minted in one browser is followed from another with no session: the public card asks for a connect, and the connect lands back on the link | `tests/share-link-join.spec.ts` | done |
| K5 | A surface open beside the chat offers to go back to the tab that exists instead of opening a second chat, and says so when no tab answers | `tests/surface-cross-tab.spec.ts` | done |
| K6 | Copy on a surface's share bar puts the address on the clipboard with no chat tab involved | `tests/surface-cross-tab.spec.ts` | done |
| K7 | Opening the conference you are already in at its own address takes the seat rather than adding one: the other participant still sees a single row for you, and the room still counts two | `tests/surface-cross-tab.spec.ts` | done |
| K8 | With the conference open at its own address and not in the chat's window, the chat's status bar says the call is in another tab and is a way over to it | `tests/surface-cross-tab.spec.ts` | done |
| K9 | Opening a conference writes its card into the channel by itself, and that card counts up on its own when somebody joins the call, with no reload | `tests/share-link-join.spec.ts` | done |
| K10 | When the conference ends, the card in the channel becomes the record of it — when it stopped, how long it ran and how many people were in it — and offers no way on, with no reload | `tests/share-link-join.spec.ts` | done |
| K11 | A channel invite link shows a stranger the room, its topic and the last lines said there, and lands them inside the channel after connecting | `tests/share-link-join.spec.ts` | done |
| K12 | A fourth screen ends the one unused for longest and leaves the rest connected | `tests/multi-tab-takeover.spec.ts` | done |
| L | Logged-in user disconnects via UI and lands on `/connect` | `tests/logout.spec.ts` | done |
| M | Admin bans user with `/admin user ban` and victim is force-disconnected | `tests/admin-ban.spec.ts` | done |
| N | Admin closes registration; new user sees registration closed; spec restores open | `tests/admin-registration-closed.spec.ts` | done |

### Chat Foundation

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| A1 | Type and send a message via Enter; it appears in the message list | `tests/chat-send.spec.ts` | done |
| A1b | Send button click submits the message and resets input | `tests/chat-send.spec.ts` | done |
| A2 | Send button reflects textarea content: disabled, enabled, disabled | `tests/chat-send.spec.ts` | done |
| A3 | Character counter shows `<count>/1000` while typing | `tests/chat-send.spec.ts` | done |
| A4 | `/me dance` renders action-style line containing the nick | `tests/chat-commands-basic.spec.ts` | done |
| A5 | Status tab reveals the server welcome banner | `tests/chat-welcome.spec.ts` | done |
| B1 | A sends message; B sees it in real time in same channel | `tests/chat-multiuser.spec.ts` | done |
| B2 | B joins `#lobby`; A sees join system message | `tests/chat-multiuser.spec.ts` | done |
| B3 | B disconnects; A sees left system message | `tests/chat-multiuser.spec.ts` | done |
| B4 | Nicklist updates when another user joins | `tests/chat-multiuser.spec.ts` | done |
| C1 | `/join #room` creates tab and switches to it | `tests/chat-channels.spec.ts` | done |
| C2 | Switching tabs preserves message history | `tests/chat-channels.spec.ts` | done |
| C3 | Close-tab button removes a channel tab | `tests/chat-channels.spec.ts` | done |
| C4 | `/part #room` leaves channel and removes tab | `tests/chat-channels.spec.ts` | done |
| C5 | `/topic My new topic` updates visible topic bar | `tests/chat-channels.spec.ts` | done |
| D1 | `/msg <bob> hi` opens sender PM tab without focus steal | `tests/chat-pm.spec.ts` | done |
| D2 | Recipient sees PM in tab labeled with sender nick | `tests/chat-pm.spec.ts` | done |
| D3 | PM reply updates other user's PM tab | `tests/chat-pm.spec.ts` | done |
| D4 | Closing PM tab removes it from tablist | `tests/chat-pm.spec.ts` | done |
| D5 | Close Conversation puts a private message away without marking it read (features P2) | `tests/chat-pm.spec.ts` | done |
| D6 | `/me` in a private chat sends an action both people see | `tests/chat-pm.spec.ts` | done |
| E1 | `/nick newname` confirms dialog and updates own nicklist entry | `tests/chat-identity.spec.ts` | done |
| E2 | `/away At lunch` and `/away` emit set/clear status messages | `tests/chat-identity.spec.ts` | done |
| F1 | `/help` lists available commands in active message list | `tests/chat-help.spec.ts` | done |
| F2 | Bold formatting button inserts IRC bold control code | `tests/chat-formatting.spec.ts` | done |
| F3 | Typing `@` shows nickname autocomplete dropdown | `tests/chat-autocomplete.spec.ts` | done |
| F4 | Typing `/jo` shows command autocomplete dropdown | `tests/chat-autocomplete.spec.ts` | done |

### UI Features Browser Regression

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| UI1 | Account dialog covers drop/re-register, profile bio, presence away state, wallops user mode, and Whois bio output (features 01, 10) | `tests/chat-ui-features-shell.spec.ts` | done |
| UI2 | Notify List opens from View; Bot Management is hidden from regular users and opens for admin users (features 02, 03) | `tests/chat-ui-features-shell.spec.ts` | done |
| UI3 | Edit menu preserves Clear/Copy/Find behavior through menu entry points (features 04) | `tests/chat-ui-features-shell.spec.ts` | done |
| UI4 | /me command and Send Notice composer send through the real chat input (features 07) | `tests/chat-ui-features-shell.spec.ts` | done |
| UI5 | Timers dialog opens from Tools and bare `/timer`, validates repeat intervals, saves once timers, and stops timers (features 08) | `tests/chat-ui-features-shell.spec.ts` | done |
| UI6 | User Lookup dialog and result cards cover Whois, Query, and Whowas flows (features 10) | `tests/chat-ui-features-shell.spec.ts` | done |
| UI7 | Channel nick context menu performs voice/devoice/op/deop/mute/unmute and blocks/restores target sends (features 05) | `tests/chat-ui-features-channel.spec.ts` | done |
| UI8 | Invite picker invites from a joined channel; Channel List knock request sends real knock flow (features 06) | `tests/chat-ui-features-channel.spec.ts` | done |
| UI9 | Channel Central applies welcome message, join throttle, and ownership transfer (features 09) | `tests/chat-ui-features-channel.spec.ts` | done |
| UI10 | Channel Central registration tab performs ChanServ register and AOP add/remove (features 11) | `tests/chat-ui-features-channel.spec.ts` | done |
| UI11 | Admin journeys across the split windows: server settings, MOTD, broadcast, audit log, TURN, danger preview, console (features 12) | `tests/chat-ui-features-admin.spec.ts` | done |
| UI11a | Admin Users window: info lookup and mute/unmute from File > Admin > Users (features 12) | `tests/chat-admin-users-window.spec.ts` | done |
| UI11b | Admin Users window opens from the File > Admin submenu and closes from its title bar (features 12) | `tests/chat-admin-users-window.spec.ts` | done |
| UI11c | Admin Channels window: create, inspect, and delete with typed confirmation (features 12) | `tests/chat-admin-channels-window.spec.ts` | done |
| UI11d | Admin Channels window opens from the File > Admin submenu and closes from its title bar (features 12) | `tests/chat-admin-channels-window.spec.ts` | done |
| UI11e | All nine admin windows open from File > Admin and close from their title bar (features 12) | `tests/chat-ui-features-admin.spec.ts` | done |

### G - Command Surface, Help, Autocomplete, Validation

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| G1 | Unknown command shows helpful unknown-command message (features P0) | `tests/chat-command-surface.spec.ts` | done |
| G2 | Missing args show usage for `/msg`, `/join`, `/mode`, `/ns`, `/admin` (features P0) | `tests/chat-command-surface.spec.ts` | done |
| G3 | `/help join` renders command-specific help (features P1) | `tests/chat-help-detail.spec.ts` | done |
| G4 | Help Topics menu opens full help system without submitting chat input (features P1) | `tests/chat-help-detail.spec.ts` | done |
| G5 | Syntax tooltip appears for `/mode` and tracks argument position (features P1) | `tests/chat-syntax-tooltip.spec.ts` | done |
| G6 | Subcommand autocomplete appears for `/ns`, `/cs`, `/perform`, `/autojoin` (features P1) | `tests/chat-autocomplete-advanced.spec.ts` | done |
| G7 | Selecting `/msg` autocomplete fills input and then nick autocomplete appears (features P1) | `tests/chat-autocomplete-advanced.spec.ts` | done |
| G8 | Autocomplete navigation never sends a chat message (features P1) | `tests/chat-autocomplete-advanced.spec.ts` | done |
| G9 | Command history recalls non-sensitive commands and skips sensitive NickServ commands (features P2) | `tests/chat-command-history.spec.ts` | done |
| G10 | Escape closes autocomplete, syntax tooltip, and history search in order (features P2) | `tests/chat-command-history.spec.ts` | done |

### H - Channels, Server Messages, Local Window State

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| H1 | `/join room` without `#` shows validation error (features P0) | `tests/chat-channel-errors.spec.ts` | done |
| H2 | Joining over channel limit shows max-channel error without losing tab (features P1) | `tests/chat-channel-errors.spec.ts` | done |
| H3 | `/leave #room bye` works as `/part`, removes tab, broadcasts reason (features P1) | `tests/chat-channel-lifecycle.spec.ts` | done |
| H4 | `/part #other` from `#lobby` removes only `#other` and does not steal focus (features P1) | `tests/chat-channel-lifecycle.spec.ts` | done |
| H5 | `/clear` clears only active window; other windows preserve history (features P1) | `tests/chat-channel-lifecycle.spec.ts` | done |
| H6 | `/topic` with no args prints current topic (features P1) | `tests/chat-topic-advanced.spec.ts` | done |
| H7 | Topic changes are visible in realtime to another user (features P1) | `tests/chat-topic-advanced.spec.ts` | done |
| H8 | `/list` opens channel list; search and the row press join (features P1) | `tests/chat-channel-list.spec.ts` | done |
| H8b | a registered channel everybody left stays listed, says when it was last used, and still joins | `tests/chat-channel-list.spec.ts` | done |
| H8c | a `+s` channel is missing from a non-member's list and from their /whois of a member | `tests/chat-channel-list.spec.ts` | done |
| H8d | a `+p` channel shows a non-member only a "Prv" row with its user count | `tests/chat-channel-list.spec.ts` | done |
| H9 | `/setwelcome` shows welcome once for a later joiner (features P1) | `tests/chat-channel-welcome.spec.ts` | done |
| H10 | `/clearwelcome` stops welcome for later joiners (features P1) | `tests/chat-channel-welcome.spec.ts` | done |
| H11 | `/setmotd`, `/motd`, new connect, and `/clearmotd` work (features P1) | `tests/chat-server-messages.spec.ts` | done |
| H12 | `/quit reason` disconnects self and broadcasts reason to channel (features P1) | `tests/chat-quit.spec.ts` | done |
| H13 | An operator schedules a channel event; the room gets a card in its own time zone, a second person says they are going, and the window lists it (features P1) | `tests/chat-channel-events.spec.ts` | done |

### I - Channel Modes, Privileges, Moderation

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| I1 | First user in unique channel is owner (features P0) | `tests/chat-channel-roles.spec.ts` | done |
| I2 | `/op`, `/deop`, `/voice`, `/devoice` update role in realtime (features P0) | `tests/chat-channel-roles.spec.ts` | done |
| I3 | Non-operator `/mode +m` or `/kick` gets permission error (features P0) | `tests/chat-channel-permissions.spec.ts` | done |
| I4 | Half-op can voice/devoice but cannot set protected modes (features P1) | `tests/chat-channel-modes.spec.ts` | done |
| I5 | Moderated channel blocks unvoiced user; voice restores; `-m` restores normal (features P0) | `tests/chat-channel-modes.spec.ts` | done |
| I6 | Invite-only channel blocks direct join; `/invite` allows join (features P0) | `tests/chat-channel-modes.spec.ts` | done |
| I7 | `/invite auto` toggles auto-join-on-invite without focus steal (features P2) | `tests/chat-channel-invite.spec.ts` | done |
| I8 | Keyed channel requires correct key (features P1) | `tests/chat-channel-modes.spec.ts` | done |
| I9 | Channel limit is enforced and removing it allows join (features P1) | `tests/chat-channel-modes.spec.ts` | done |
| I10 | Protected topic blocks non-op topic changes; `-t` restores (features P1) | `tests/chat-channel-modes.spec.ts` | done |
| I11 | `/ban bob` removes/blocks; `/unban bob` allows rejoin (features P0) | `tests/chat-channel-moderation.spec.ts` | done |
| I12 | `/kick bob reason` removes tab and broadcasts reason (features P0) | `tests/chat-channel-moderation.spec.ts` | done |
| I13 | `/mute bob` blocks channel messages; `/unmute bob` restores (features P0) | `tests/chat-channel-moderation.spec.ts` | done |
| I14 | `/slow 60` throttles rapid joins; `/slow 0` disables (features P2) | `tests/chat-channel-modes.spec.ts` | done |
| I15 | `/knock` notifies operators and repeated knock throttles (features P2) | `tests/chat-channel-knock.spec.ts` | done |
| I16 | `/mode +K` disables knock; `-K` allows it again (features P2) | `tests/chat-channel-knock.spec.ts` | done |
| I17 | `/transfer bob` changes ownership and privileges (features P1) | `tests/chat-channel-transfer.spec.ts` | done |
| I18 | Channel Central edits modes/key/limit consistently with slash output (features P2) | `tests/chat-channel-central.spec.ts` | done |
| I19 | `/mute bob 5s` blocks channel messages and lifts itself when the time is up | `tests/chat-channel-moderation.spec.ts` | done |
| I20 | `+c` strips colour and bold from every line sent to the channel; `-c` lets them through again | `tests/chat-channel-modes.spec.ts` | done |

### J - User Commands, Privacy, Presence

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| J1 | `/query bob` opens PM tab without sending a message (features P0) | `tests/chat-user-commands.spec.ts` | done |
| J2 | `/notice bob text` delivers notice without opening PM tab (features P0) | `tests/chat-notice.spec.ts` | done |
| J3 | `/notice #room text` delivers to channel and respects routing (features P1) | `tests/chat-notice.spec.ts` | done |
| J4 | `/notice_routing` reports current routing behavior (features P2) | `tests/chat-notice.spec.ts` | done |
| J5 | `/ignore bob all` hides channel messages, actions, PMs, notices, invites (features P0) | `tests/chat-ignore.spec.ts` | done |
| J6 | Type-specific ignore separates channel messages from PMs (features P1) | `tests/chat-ignore.spec.ts` | done |
| J7 | `/ignore` lists entries and `/unignore bob` restores visibility (features P0) | `tests/chat-ignore.spec.ts` | done |
| J8 | `/ignore <ownnick>` shows self-ignore error (features P1) | `tests/chat-ignore.spec.ts` | done |
| J9 | Timed ignore expiry emits status (features P2) | `tests/chat-ignore.spec.ts` | done |
| J10 | `/bio text` appears in another user's `/whois`; `/bio clear` removes it (features P1) | `tests/chat-whois.spec.ts` | done |
| J11 | `/whois bob` shows online, idle, registered, shared channels, away, bio (features P0) | `tests/chat-whois.spec.ts` | done |
| J12 | `/whois missingNick` shows not-online/not-found message (features P1) | `tests/chat-whois.spec.ts` | done |
| J13 | `/away msg` affects `/whois` and PM auto-reply behavior (features P1) | `tests/chat-away-advanced.spec.ts` | done |
| J14 | `/whowas bob` after disconnect shows last-seen data (features P1) | `tests/chat-whowas.spec.ts` | done |
| J15 | `/notify add bob` shows online/offline status messages (features P0) | `tests/chat-notify.spec.ts` | done |
| J16 | `/notify edit/list/remove` updates output and Address Book state (features P1) | `tests/chat-notify.spec.ts` | done |
| J17 | `/umode +w` opts in to wallops; `-w` opts out (features P1) | `tests/chat-wallops.spec.ts` | done |
| J18 | `/wallops msg` reaches opted-in users and enforces privileges (features P1) | `tests/chat-wallops.spec.ts` | done |
| J19 | Notify List opens from the View menu and status-bar online buddy badge (features P0) | `tests/chat-notify.spec.ts` | done |
| J20 | `/ignore bob actions` hides only actions; `notices` hides only notices | `tests/chat-ignore.spec.ts` | done |

### K - NickServ And ChanServ

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| K1 | `/nick`, `/ns register`, `/ns info` registration lifecycle (features P0) | `tests/chat-nickserv.spec.ts` | done |
| K2 | `/ns identify wrong` fails; correct password succeeds (features P0) | `tests/chat-nickserv.spec.ts` | done |
| K3 | `/ns drop wrong` fails; correct password deletes registration (features P1) | `tests/chat-nickserv.spec.ts` | done |
| K4 | `/ns ghost` rejects wrong password and disconnects stale session with correct password (features P1) | `tests/chat-nickserv.spec.ts` | done |
| K5 | `/nick registeredNick` opens password dialog and confirms only with correct password (features P0) | `tests/chat-nickserv.spec.ts` | done |
| K6 | `/cs register` registers channel and `/cs info` shows founder (features P0) | `tests/chat-chanserv.spec.ts` | done |
| K7 | `/cs aop add bob` auto-ops bob on rejoin (features P1) | `tests/chat-chanserv.spec.ts` | done |
| K8 | `/cs vop add bob` auto-voices bob on rejoin (features P1) | `tests/chat-chanserv.spec.ts` | done |
| K9 | `/cs sop/aop/vop list` displays access and `del` removes entry (features P1) | `tests/chat-chanserv.spec.ts` | done |
| K10 | Non-founder cannot `/cs drop`; founder can drop (features P1) | `tests/chat-chanserv.spec.ts` | done |
| K11 | `/admin ns info/resetpass/drop` changes NickServ state (features P1) | `tests/chat-admin-services.spec.ts` | done |
| K12 | `/admin cs info/access/transfer/drop` changes ChanServ state (features P1) | `tests/chat-admin-services.spec.ts` | done |
| K13 | The session form refuses a registered nickname sent without its password | `tests/chat-nickserv.spec.ts` | done |
| K14 | A nickname registered inside the chat stays identified across a reload of that session | `tests/chat-nickserv.spec.ts` | done |
| K15 | A member who is not an operator cannot `/cs register` the channel | `tests/chat-chanserv.spec.ts` | done |

### L - Config, Scripting, Timers, Custom Menus

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| L1 | `/alias add`, invoke, list, remove (features P0) | `tests/chat-alias.spec.ts` | done |
| L2 | Alias variables `$1`, `$nick`, `$chan`, `$$` expand correctly (features P1) | `tests/chat-alias.spec.ts` | done |
| L3 | Alias recursion limit errors instead of freezing UI (features P1) | `tests/chat-alias.spec.ts` | done |
| L4 | Alias expansion rejects command chaining characters (features P1) | `tests/chat-alias.spec.ts` | done |
| L5 | Alias dialog add/edit/remove mirrors slash output (features P2) | `tests/chat-alias-dialog.spec.ts` | done |
| L6 | `/perform add/list/move/remove/clear` updates output (features P0) | `tests/chat-perform.spec.ts` | done |
| L7 | Perform entries execute on reconnect without focus steal (features P0) | `tests/chat-perform.spec.ts` | done |
| L8 | Sensitive perform command display is masked and disallowed commands rejected (features P1) | `tests/chat-perform.spec.ts` | done |
| L9 | `/autojoin add/list/remove/clear` and invalid channel errors (features P0) | `tests/chat-autojoin.spec.ts` | done |
| L10 | Joining channel auto-adds to autojoin; part removes it (features P1) | `tests/chat-autojoin.spec.ts` | done |
| L11 | Autojoin entries execute on reconnect without focus steal (features P0) | `tests/chat-autojoin.spec.ts` | done |
| L12 | Autorespond `on_join` fires with variable expansion (features P1) | `tests/chat-autorespond.spec.ts` | done |
| L13 | Autorespond `on_part` and `on_nick_change` fire (features P2) | `tests/chat-autorespond.spec.ts` | done |
| L14 | Autorespond list/remove and invalid chaining behavior (features P1) | `tests/chat-autorespond.spec.ts` | done |
| L15 | `/timer once` fires once then disappears from list (features P1) | `tests/chat-timer.spec.ts` | done |
| L16 | `/timer stop` cancels; missing timer errors (features P1) | `tests/chat-timer.spec.ts` | done |
| L17 | Repeating timer clamp notice appears and can be stopped (features P2) | `tests/chat-timer.spec.ts` | done |
| L18 | `/popups` custom menu dialog and custom menu execution (features P2) | `tests/chat-custom-menus.spec.ts` | done |
| L18b | A tabbed window opened after the page loaded marks its first tab active and shows only that tab's panel | `tests/chat-custom-menus.spec.ts` | done |

### M - Admin, Server Operations, Bots

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| M1 | Non-admin `/admin server info` shows permission error (features P0) | `tests/chat-admin-extended.spec.ts` | done |
| M2 | Admin server info/get/settings displays server data (features P1) | `tests/chat-admin-extended.spec.ts` | done |
| M3 | Admin server setting validation and restore in `finally` (features P1) | `tests/chat-admin-extended.spec.ts` | done |
| M4 | `/admin user list --search`, info, banlist display rows (features P1) | `tests/chat-admin-users.spec.ts` | done |
| M5 | `/admin user kick` force-disconnects target; target can reconnect (features P0) | `tests/chat-admin-users.spec.ts` | done |
| M6 | `/admin user mute/unmute` blocks and restores target sends (features P0) | `tests/chat-admin-users.spec.ts` | done |
| M7 | `/admin user rename` updates target session and nicklists (features P1) | `tests/chat-admin-users.spec.ts` | done |
| M8 | `/admin user role` validates root restriction and promotion denial (features P2) | `tests/chat-admin-users.spec.ts` | done |
| M9 | `/admin channel create/info/list/banlist/delete` over unique channels (features P1) | `tests/chat-admin-channels.spec.ts` | done |
| M10 | `/admin channel purge #room --from bob` removes bob's visible history only (features P2) | `tests/chat-admin-channels.spec.ts` | done |
| M11 | Admin diagnostics render without crashing (features P2) | `tests/chat-admin-diagnostics.spec.ts` | done |
| M12 | `/admin nuke` without confirm shows destructive confirmation/help only (features P2) | `tests/chat-admin-nuke.spec.ts` | done |
| M13 | `/admin nuke --confirm` in disposable isolated E2E profile (features P2) | `tests/chat-admin-nuke.spec.ts` | block |
| M14 | Non-admin `/bot` is refused; admin `/bot` opens management dialog (features P1) | `tests/chat-bots.spec.ts` | done |
| M15 | Admin creates bot, joins unique channel, sees bot in nicklist (features P1) | `tests/chat-bots.spec.ts` | done |
| M16 | Bot custom command add/list/invoke/delete works (features P1) | `tests/chat-bots.spec.ts` | done |
| M17 | Bot enable/disable/destroy changes response behavior and cleans up (features P2) | `tests/chat-bots.spec.ts` | done |
| M18 | `/announce` broadcasts to connected users and bypasses ignore (features P1) | `tests/chat-announce.spec.ts` | done |
| M19 | Regular user admin-only commands show permission errors (features P1) | `tests/chat-admin-permissions.spec.ts` | done |
| M20 | The Arcade desktop icon opens a folder per category, a category's window shows its game cards, a card opens the game's sheet, which launches a WASM session through a noopener anchor at its own address, and Back returns to the category | `tests/chat-arcade.spec.ts` | done |
| M21 | The production provisioning script runs end to end with every line accepted by the Admin Console | `tests/chat-admin-server-provision.spec.ts` | done |
| M22 | A newcomer joining a provisioned channel is greeted, and every advertised bot trigger answers | `tests/chat-admin-server-provision.spec.ts` | done |
| M23 | The Bot Management roster describes each bot, and selecting one drills into it | `tests/chat-bot-management-window.spec.ts` | done |
| M24 | System overview reports the node's identity, limits, and memory split | `tests/chat-system-windows.spec.ts` | done |
| M25 | The process listing filters and reorders against the live node | `tests/chat-system-windows.spec.ts` | done |
| M26 | Every runtime listing window opens and renders rows | `tests/chat-system-windows.spec.ts` | done |
| M27 | Host readings render, or say plainly that they cannot be read | `tests/chat-system-windows.spec.ts` | done |
| M28 | App info counts the channels and people actually present | `tests/chat-system-windows.spec.ts` | done |
| M29 | A database report runs and returns rows | `tests/chat-system-windows.spec.ts` | done |
| M30 | Metrics charts subscribe to a group and draw | `tests/chat-system-windows.spec.ts` | done |
| M31 | The live log streams only once asked | `tests/chat-system-windows.spec.ts` | done |
| M32 | The Oban health window groups contracts into tabs without horizontal overflow | `tests/chat-system-windows.spec.ts` | done |
| M33 | A runtime listing is resized, narrowed, and read row by row | `tests/chat-system-windows.spec.ts` | done |
| M34 | Open system windows are reachable from the taskbar | `tests/chat-system-windows.spec.ts` | done |
| M35 | The system windows coexist on one desktop | `tests/chat-system-windows.spec.ts` | done |
| M36 | The Games folder holds a folder per category, each a window of game cards: a card opens the game's home over the chat, and its Play opens the game in a tab of its own (features P2) | `tests/chat-retro-games.spec.ts` | done |
| M37 | Start -> Games -> Retro Games opens the folder, a category's group lists its games, a game opens its home, and the Arcade is a folder of its own (features P2) | `tests/chat-retro-games.spec.ts` | done |
| M38 | An admin gives a bot a language with /bot set or Bot Management, and its flag is drawn beside its nickname in the user list, the roster and its detail | `tests/chat-bot-management-window.spec.ts` | done |
| M39 | /bot set game_announce on gives a bot the Game capability, which Bot Management shows as a working capability that can be switched off | `tests/chat-bot-management-window.spec.ts` | done |
| M40 | Play on an arcade game's public page opens the Arcade on that game for a member; a visitor browses the Arcade's folders and is asked to sign in only on picking a game | `tests/chat-arcade.spec.ts` | done |
| M41 | End pressed mid-match (from the menu over it) writes the match down as it stood: the score and "Ended early", with nobody named the winner (features P2) | `tests/chat-retro-games.spec.ts` | done |
| M42 | On a phone, Start drills one level per tap down Games -> Arcade -> First-Person Shooters, its header leads back up, and a category's window shows its cards two to a row | `tests/chat-retro-games.spec.ts` | done |
| M43 | Every DOOM-engine game (DOOM, Freedoom 1 and 2, FreeDM, Chex Quest, HacX, REKKR) played on a desktop with the keyboard: Play opens the game in its own tab, Esc and Enter go through its menus into a game of the player's own (not the title's demo), W walks, the arrows turn, Ctrl fires, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M44 | LibreQuake played on a desktop with the keyboard: Play opens it in its own tab, its data loads whole (LibreQuake's own paks, not plain Quake), Enter picks Solo and New Game into a game of the player's own, W walks, the arrows turn, Ctrl fires, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M45 | Wolfenstein 3D played on a desktop with the keyboard: Play opens it in its own tab, ECWolf loads the shareware episode's own data files, Esc and Enter go from its title through New Game, the episode and the skill into Floor 1, the up arrow walks, the left arrow turns, Ctrl fires, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M46 | Quake shareware played on a desktop with the keyboard: Play opens it in its own tab, its shareware pak loads whole (all 339 files), Esc and Enter go from the title's demo through Single Player and New Game into the start hall, W walks, the arrows turn, Ctrl fires, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M47 | The Quake II demo played on a desktop with the keyboard: Play opens it in its own tab, the demo's pak loads whole (all 1106 files), Esc and Enter go from the title's demo through Game and Easy into Outer Base, W walks, the arrows turn, Ctrl fires, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M48 | Beneath a Steel Sky played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, ScummVM loads its CD data whole, Esc skips the comic-book introduction, a left click walks Foster along the gantry, a right click uses, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M49 | Drascula played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, ScummVM loads its data, Esc skips the introduction into the tavern, a right click opens and closes the verbs and inventory, a left click walks John Hacker, Esc asks to press it again to exit and N stays, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M50 | Dreamweb played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, Esc skips the introduction a part at a time into Eden's bedroom (read from the picture), a click on the jeans names them in the bottom-left box, the disk icon leads to ScummVM's save list, a new save takes a typed name once per key, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M51 | Flight of the Amazon Queen played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, its voices and music decode (no MP3 warning), Esc skips the introduction a scene at a time into Joe's hotel room (read from the picture), a left click walks Joe, and Look at from the panel then the chest makes him say what he sees, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M52 | Lure of the Temptress played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, Esc skips the introduction into Diermot's cell (read from the picture), a right click opens a menu of actions, the down arrow moves it to Status and a left click picks it, a left click walks Diermot, Esc asks whether to quit and N stays, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M53 | Soltys played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, Esc skips the opening credits into the chief's yard (read from the picture), the line in the panel names what the pointer is on, a left click on the shed's door walks the chief to it, a right click opens it, and End session closes the Arcade | `tests/chat-arcade.spec.ts` | done |
| M54 | A visitor opening a provisioned room with a picture (#doom-shareware) is drawn it as text art above the bot's welcome, for their eyes only, on a desktop and on a phone | `tests/chat-admin-server-provision.spec.ts` | done |

### N - P2P, File, Call, Game

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| N1 | Channel group call opens for two registered users, shows the rich live channel badge/popover before the second user joins, exchanges live remote video both ways, names each remote tile after its participant, toggles mic/camera by asserting local `MediaStreamTrack.enabled` and remote participant media state, then removes a leaver (features P0) | `tests/chat-group-call.spec.ts` | done |
| N2 | Channel group call renegotiates with three registered media users: third participant joins, all clients receive two live remote videos each named after its participant, audio/video off-on state propagates to both observers, the third participant leaves, and remaining users keep media (features P0) | `tests/chat-group-call.spec.ts` | done |
| N3 | Channel group call pre-join persists muted media preferences after cancel/reopen, enters with microphone and camera disabled, mounts WebRTC with disabled media state, avoids local media tracks, and propagates disabled media to another participant (features P0) | `tests/chat-group-call.spec.ts` | done |
| N4 | Channel group call screen share uses browser display capture, replaces the published video, marks the remote tile as `source=screen`, and returns to camera when stopped (features P0) | `tests/chat-group-call.spec.ts` | done |
| N5 | Channel group call participant quality and active speaker indicators update the ignored video tile and LiveView participant row from a browser stats summary (features P0) | `tests/chat-group-call.spec.ts` | done |
| N6 | Channel group call failed media recovery shows a manual Retry action, requests a fresh media offer, keeps the conference window open, and preserves remote video (features P0) | `tests/chat-group-call.spec.ts` | done |
| N7 | Channel group call camera moderation lets a higher-ranked participant disable another user's camera, verifies the target browser video track is disabled, prevents local re-enable while blocked, and restores video after release (features P0) | `tests/chat-group-call.spec.ts` | done |
| N8 | Channel group call bulk moderation lets a higher-ranked participant mute microphones and turn off cameras for lower-ranked participants, verifies two target browsers are forced off, and confirms local attempts cannot bypass the server block (features P0) | `tests/chat-group-call.spec.ts` | done |
| N9 | Channel group call lock lets a moderator prevent lower-ranked users from joining, shows the locked state in the channel badge, and returns a locked-call error when a blocked user attempts to enter (features P0) | `tests/chat-group-call.spec.ts` | done |
| N10 | Channel group call request-to-speak lets a muted participant raise a hand, shows the moderator queue, lets the moderator allow speech, and verifies the target browser audio track is re-enabled (features P0) | `tests/chat-group-call.spec.ts` | done |
| N11 | Channel group call screen-share moderation lets a moderator stop a participant screen share, blocks immediate re-share on the target browser, and re-allows sharing afterward (features P0) | `tests/chat-group-call.spec.ts` | done |
| N12 | Channel group call mini mode shrinks the call to a small window and expanding restores its size, keeps the WebRTC surface mounted, preserves the same remote video element, exposes compact mic/camera/leave/expand controls, and verifies compact mute affects the real local track and remote participant state (features P0) | `tests/chat-group-call.spec.ts` | done |
| N13 | Channel group call can dock the statistics window beside the conference without stealing the call workflow, then maximize and restore the conference window while stats remains visible (features P1) | `tests/chat-group-call.spec.ts` | done |
| N14 | Channel group call advanced layouts switch to speaker view from active-speaker state, pin a participant, preserve the same remote video element across layout transitions, and expose compact grid density through the WebRTC surface (features P1) | `tests/chat-group-call.spec.ts` | done |
| N15 | Channel group call reactions send through the conference signaling channel, appear on the remote video tile and participant row, then expire from the tile overlay (features P1) | `tests/chat-group-call.spec.ts` | done |
| N16 | Channel group call pre-join handles denied microphone/camera permission with a visible warning, retry action, and a receive-only join path that mounts without local tracks (features P0) | `tests/chat-group-call.spec.ts` | done |
| N17 | Channel group call visual polish renders SVG reaction controls, captures desktop/mobile windows, and asserts the conference panel has no horizontal layout overflow (features P1) | `tests/chat-group-call.spec.ts` | done |
| N18 | Both peers enter the session by the card the invite writes into the private message | `tests/chat-p2p.spec.ts` | done |
| N19 | The auto-started call carries real video both ways; file transfer and the game share the same connection | `tests/chat-p2p.spec.ts` | done |
| N20 | pt-BR privacy relay setup connects both peers when TURN is available | `tests/chat-p2p.spec.ts` | done |
| N21 | Receive-only setup joins without local tracks and keeps remote media reachable | `tests/chat-p2p.spec.ts` | done |
| N22 | Audio-only setup publishes the microphone without a local camera and still receives remote video | `tests/chat-p2p.spec.ts` | done |
| N23 | Screen share marks the peer tile and the P2P stats video source | `tests/chat-p2p.spec.ts` | done |
| N24 | Failed recovery offers a retry without closing the P2P console | `tests/chat-p2p.spec.ts` | done |
| N25 | Mini mode, the stats section, and maximize keep the P2P video alive | `tests/chat-p2p.spec.ts` | done |
| N26 | Declining the invite tells the inviter and clears the pending state | `tests/chat-p2p.spec.ts` | done |
| N27 | The inviter cancels a pending invite from the room the card led to | `tests/chat-p2p.spec.ts` | done |
| N28 | A settled call keeps its picture and logs no signalling failure | `tests/chat-p2p-negotiation.spec.ts` | done |
| N29 | The picture arrives without renegotiating repeatedly | `tests/chat-p2p-negotiation.spec.ts` | done |
| N30 | Publishing a camera mid-call renegotiates without desync | `tests/chat-p2p-negotiation.spec.ts` | done |
| N31 | The picture comes back after the peer cycles their camera | `tests/chat-p2p-negotiation.spec.ts` | done |
| N32 | A relay-only call carries the picture end to end (skipped unless E2E_BASE_URL points at a deployment with TURN: `config/e2e.exs` sets `turn_listener_count: 0`) | `tests/chat-p2p-negotiation.spec.ts` | done |
| N33 | A call negotiated across intercontinental latency stays clean | `tests/chat-p2p-negotiation.spec.ts` | done |
| N34 | P2P stays actionable across a short LiveView outage and can end after reconnect | `tests/chat-call-fault-injection.spec.ts` | done |
| N35 | The P2P recovery-error End button opens confirm and terminates the session | `tests/chat-call-fault-injection.spec.ts` | done |
| N36 | A P2P answerer reloads while applying the initial offer and reconnects media | `tests/chat-call-fault-injection.spec.ts` | done |
| N37 | Simultaneous manual P2P retries stay coordinated and recover media | `tests/chat-call-fault-injection.spec.ts` | done |
| N38 | A conference stays actionable across a short LiveView outage and can be left after reconnect | `tests/chat-call-fault-injection.spec.ts` | done |
| N39 | A conference participant reloads while applying the SFU offer and rejoins media | `tests/chat-call-fault-injection.spec.ts` | done |
| N40 | Conference retry rejoins media when the participant PeerServer disappears | `tests/chat-call-fault-injection.spec.ts` | done |
| N41 | The conference recovery-error Leave button opens confirm and exits cleanly | `tests/chat-call-fault-injection.spec.ts` | done |
| N42 | The P2P session at /p2p/:token carries real video both ways, and file transfer and the game share the same connection; the game is on its stage, and Esc opens and closes the menu over the match | `tests/p2p-surface.spec.ts` | done |
| N43 | A second tab of the same session moves it, and the displaced tab takes it back | `tests/p2p-surface.spec.ts` | done |
| N44 | Closing the P2P tab does not end the session for the other side | `tests/p2p-surface.spec.ts` | done |
| N45 | A match link minted inside a game is followed from another browser, the seat is taken and the game runs over the P2P session | `tests/game-open-lobby.spec.ts` | done |
| N46 | A third person following the same match link is told the seat is taken, and it stays taken after the match ends | `tests/game-open-lobby.spec.ts` | done |
| N47 | The P2P summary popover in the PM toolbar opens above the strip, stays open while messages arrive, and closes on Escape | `tests/chat-p2p.spec.ts` | done |
| N48 | Choosing a call layout rearranges the call: side by side puts your camera beside the peer's, focus puts it in a corner of theirs | `tests/chat-p2p-call-moments.spec.ts` | done |
| N49 | A reaction sent from one side of the call appears on the other side's peer tile | `tests/chat-p2p-call-moments.spec.ts` | done |
| N50 | A second file picked while one is transferring waits in the queue, then is offered and completes by itself | `tests/chat-p2p-call-moments.spec.ts` | done |
| N51 | Leaving the call leaves only you: the peer is told you left instead of a frozen picture, and you can join again | `tests/chat-p2p-call-moments.spec.ts` | done |
| N52 | Channel group call per-participant moderation mutes one participant's microphone from their row's menu: their own browser's audio track goes off, their row is marked as muted by the moderator, their own toggle cannot turn it back on, and the moderator's "Allow participant microphone" restores it (features P0) | `tests/chat-group-call.spec.ts` | done |
| N53 | Removing a participant from the conference bans them from its channel: after the confirm, their row leaves the moderator's call, their own tab says they were removed and banned, and the channel's tab leaves their chat (features P0) | `tests/chat-group-call.spec.ts` | done |
| N54 | Focusing a participant from their row's menu puts their tile on the stage, the Settings section names the layout in use, and Auto layout lets the call arrange itself again (features P1) | `tests/chat-group-call.spec.ts` | done |
| N55 | The speaker picked before joining is the one the call plays through: the remote participant's audio is routed to that output device (features P1) | `tests/chat-group-call.spec.ts` | done |
| N56 | Six people in one channel conference each receive live video from the other five, and the Leave confirmation stays on top of the full grid: its button is what a click on it reaches, never a tile's nameplate (features P1) | `tests/chat-group-call.spec.ts` | done |
| N57 | A participant whose microphone carries sound lights up as the active speaker on another participant's screen, from the audio level measured in the call, with no simulated stats (features P0) | `tests/chat-group-call.spec.ts` | done |
| N58 | Push-to-talk: holding Ctrl+Shift+Z while muted turns the microphone on for as long as it is held, and letting go turns it off again (features P1) | `tests/chat-group-call.spec.ts` | done |
| N59 | The layout picked before joining offers every layout the call has, Speaker included, and the call opens in the one picked (features P1) | `tests/chat-group-call.spec.ts` | done |
| N60 | A call tab that loses the server says so: its status reads "Reconnecting to the server…" instead of the last state it heard, and its controls read as unavailable until the page is connected again, when the status and the controls come back by themselves (features P0) | `tests/chat-group-call.spec.ts` | done |
| N61 | Closing the call tab by accident is not leaving: reopening the call's address within the reconnection window puts you straight back in your seat — even after a moderator locked the room — with no antechamber, live video both ways, and one row for you on the other side (features P0) | `tests/chat-group-call.spec.ts` | done |
| N62 | While your conference runs in its own tab, the chat keeps up: coming back to it shows the newest lines of the channel, the call's card included, and a line you send scrolls into view (features P0) | `tests/chat-group-call.spec.ts` | done |
| N63 | Ending the conference for everyone ends it on every page and says so: the moderator's tab says they ended it, each other participant's tab names who did, and neither points back at a room that no longer exists (features P0) | `tests/chat-group-call.spec.ts` | done |
| N64 | A game's channel names its game under the topic, and Find a partner puts one seat's card in the channel; pressing it again points at the same card | `tests/game-channels.spec.ts` | done |
| N65 | A match between two people is written down once: Scoreboard, the room's announcing bot, says it in the game's channel with a card, and the same card lands in the two players' private conversation | `tests/game-channels.spec.ts` | done |
| N66 | A visitor reads a game's channel and its public page — ranking, latest matches, the channel's last lines — and pressing Find a partner opens the sign-in window | `tests/game-channels.spec.ts` | done |
| N67 | Somebody with no account watches the match being played, at its /watch address, drawn live from the host's relayed frames, with nothing over it but the key that opens its menu | `tests/game-open-lobby.spec.ts` | done |
| N68 | The players see how many are watching and the watch link to hand on, in the menu over their match (which fits a phone-sized window); the match is offered to watch under its game channel's topic and on the game's page | `tests/game-open-lobby.spec.ts` | done |
| N69 | A full match's link, a playing nickname's menu and the game's page each lead to watching it; a member's Play on the game's page opens beside the desktop | `tests/game-open-lobby.spec.ts` | done |
| N70 | A result card's game name opens the game's home, whose You tab shows the player's own rating and latest matches | `tests/game-channels.spec.ts` | done |
| N71 | Whoever enters a game's channel is told by Scoreboard what the game is and where its weekly challenge stands, and !ranking is answered in the room from the game's own data | `tests/game-channels.spec.ts` | done |
| N72 | An arcade game's channel names its game under the topic and Pixel tells whoever arrives what the game is and its controls; Play opens the in-app Arcade on that game, and starting it is said by Pixel in the game's channel and in #arcade, each line with its card | `tests/arcade-channels.spec.ts` | done |
| N73 | An arcade game's page is its home: Play with the game's sheet, who played it lately, who plays it most, the reader's own plays and the channel's last lines | `tests/arcade-channels.spec.ts` | done |
| N74 | A visitor reads an arcade game's channel and its page; pressing Play opens the sign-in window, which returns to the same game | `tests/arcade-channels.spec.ts` | done |
| N75 | A game played alone (Hex Jungle): its home offers Play and nothing that needs somebody else — no partner, match link, invitation or Live tab; a run ended with End from the menu is written down, in the player's own record and among the best runs | `tests/game-solo-only.spec.ts` | done |
| N76 | In the channel of a game played alone, the strip offers Play without Find a partner, and /lfg says the game is played alone | `tests/game-solo-only.spec.ts` | done |
| N77 | Players who take their time in a match room — reading it, pressing Ready a while after arriving — still get the game when the host presses Start | `tests/game-open-lobby.spec.ts` | done |
| N78 | When a match room ends, the window says why and that the match did not start, and offers Play again — a new room for the same game — or the game's page | `tests/game-open-lobby.spec.ts` | done |
| N79 | Hex Solitaire on the desktop: opened from the Retro Games folder, played with the mouse (a click on the stock turns a card), ended with End from the menu and written down | `tests/game-hex-solitaire.spec.ts` | done |
| N80 | Hex Solitaire on a phone: the table stands up, fits the screen below the menu's key, and a tap on the stock turns a card | `tests/game-hex-solitaire.spec.ts` | done |
| N81 | Hex FreeCell on the desktop: opened from the Retro Games folder, played with the mouse (a click on a column's foot moves its card), ended with End from the menu and written down | `tests/game-hex-freecell.spec.ts` | done |
| N82 | Hex FreeCell on a phone: the table stands up with the mini cards, fits the screen, and a tap moves a card | `tests/game-hex-freecell.spec.ts` | done |
| N83 | Hex Spider on the desktop: opened from the Retro Games folder, played with the mouse (a click on the stock deals a row), ended with End from the menu and written down | `tests/game-hex-spider.spec.ts` | done |
| N84 | Hex Spider on a phone: the table stands up with the mini cards, fits the screen, and a tap on the stock deals a row | `tests/game-hex-spider.spec.ts` | done |
| N85 | Hex Mines on the desktop: opened from the Retro Games folder, a click opens the field, a right click plants a flag, ended with End from the menu and written down | `tests/game-hex-mines.spec.ts` | done |
| N86 | Hex Mines on a phone: the board stands up and fits the screen, a tap opens it, and the switch turns a tap into a flag | `tests/game-hex-mines.spec.ts` | done |
| N87 | Hex Sudoku on the desktop: opened from the Retro Games folder, the grid is made, a click chooses a square, the arrows move it, H gives a hint, N turns the pencil on, ended with End from the menu and written down | `tests/game-hex-sudoku.spec.ts` | done |
| N88 | Hex Sudoku on a phone: the keypad stands under the grid and fits the screen, a tap chooses a square, the pencil switches on, the lamp gives a hint, and the page does not scroll | `tests/game-hex-sudoku.spec.ts` | done |
| N89 | Hex Blocks on the desktop: opened from the Retro Games folder, the count runs out with nothing over the game but the corner key (no pad on a computer), the arrows move the piece and the space bar drops it, ended with End from the menu and written down | `tests/game-hex-blocks.spec.ts` | done |
| N90 | Hex Blocks on a phone: the pad every keyboard game shares stands under the well, none of the well behind it, and fits the screen, a tap on its drop button drops a piece, two fingers hold the cross and a button at once, and the page does not scroll | `tests/game-hex-blocks.spec.ts` | done |
| N91 | A Retro Game on its stage, on the desktop: Hex Pong fills the window with its menu over it (what it plays to, its keys, the difficulty, Play vs AI) and no pad; once the match runs nothing is over the game but the corner key; Esc holds it under the Paused menu and Continue goes on; End shows the result in the menu, and Again brings the ready menu back | `tests/game-stage.spec.ts` | done |
| N92 | A Retro Game on its stage, on a phone: Hex Pong and its pad fit the screen, the pad stands under the game, a finger on the cross holds the arrow key down and lifting it lets go, the page does not scroll, and the corner key opens the Paused menu | `tests/game-stage.spec.ts` | done |
| N93 | Hex Boxing against the AI: the menu names the match (best of 3 rounds); once the bell rings, Space throws a punch that winds up first — the arm draws back and the fist glows — and then strikes, while the match goes on with nothing over the ring but the corner key | `tests/game-hex-boxing.spec.ts` | done |
| N94 | Hex Invaders' home offers its three ways — the war, Co-op and Blitz — each against the computer; Co-op opens on its stage naming 10 waves and plays with the computer beside you; Blitz names 5 waves, and a match played to its end shows the result | `tests/game-hex-invaders.spec.ts` | done |
| N95 | Find a partner on Hex Invaders puts a seat's card in #hex-invaders; a friend's Join takes it, both are ready, the match runs while a third person watches it, and Scoreboard says the result in the channel | `tests/game-hex-invaders.spec.ts` | done |
| N96 | In #hex-pong, the game's name on its line under the topic opens Hex Pong's home, with its one way; Play on the same line opens the game in a tab of its own, its stage naming First to 11, and a match against the computer played to its end shows the result | `tests/game-hex-pong.spec.ts` | done |
| N97 | Find a partner on the game's line under #hex-pong's topic puts a seat's card in the channel; a friend's Join takes it, both are ready, the match runs while a third person watches it, and Scoreboard says the result in the channel | `tests/game-hex-pong.spec.ts` | done |
| N98 | Start -> Games -> Retro Games -> Action -> Block Breakers opens the game's home, with its one way; Play opens the game in a tab of its own, its stage naming Clear all blocks, and a match beside the computer's paddle played to its end shows the board cleared or out of lives | `tests/game-block-breakers.spec.ts` | done |
| N99 | Find a partner on Block Breakers' home puts a seat's card in #block-breakers; a friend's Join takes it, both are ready, the pair plays one board while a third person watches it, and Scoreboard says how it ended in the channel | `tests/game-block-breakers.spec.ts` | done |
| N100 | In two friends' private conversation, the card of their last Star Duel match opens the game's home by its name, on the You tab with that match in it; Play opens the game in a tab of its own, its stage naming First to 7, and a match against the computer played to its end shows the result | `tests/game-star-duel.spec.ts` | done |
| N101 | Play with someone on Star Duel's stage opens a match room with one seat empty; its Share link, sent in a private message, becomes the match's card there; the friend's Join on it takes the seat, both are ready, the duel is played to the end, and its result card lands in the same conversation | `tests/game-star-duel.spec.ts` | done |
| N102 | In #gravity-well, the game's name on its line under the topic opens Gravity Well's home, with its one way; Play opens the game in a tab of its own, its stage naming First to 7, and a match against the computer at Hard, played round the star, ends with the result | `tests/game-gravity-well.spec.ts` | done |
| N103 | Find a partner on the game's line under #gravity-well's topic puts a seat's card in the channel; a friend's Join takes it and both are ready; somebody in the channel finds the match live under the topic and watches it in a tab of its own, the host's menu over the match says 1 watching, and Scoreboard says the result in the channel | `tests/game-gravity-well.spec.ts` | done |
| N104 | In #debris-field, !challenge is answered by Scoreboard with this week's challenge — Debris Field, the most wins against other players — and where it stands; Play on the game's line opens the game in a tab of its own, its stage naming First to 7, and a match against the computer at Hard, played among the rocks, ends with the result | `tests/game-debris-field.spec.ts` | done |
| N105 | Find a partner on #debris-field's line, a friend's Join takes the seat, the duel is played to the end and Scoreboard says the result in the channel; asked again, !recent names both players and !challenge says who leads the week | `tests/game-debris-field.spec.ts` | done |
| N106 | Hex Warlords' home names its goal — Last king standing — and Play opens the game in a tab of its own; a match against the computer at Hard, where the first king hit ends it, is played to the result | `tests/game-hex-warlords.spec.ts` | done |
| N107 | Play with somebody you know on Hex Warlords' home invites a friend by nickname: the invitation lands in their private conversation as the match's card, both enter Hex Warlords' match room through it, both are ready, the host starts, and the match played to its end leaves its result card in the same conversation | `tests/game-hex-warlords.spec.ts` | done |
| N108 | Hex Raid's home lists its three ways to fly — Hex Raid, Pacifist and Blitz — and its invitation picks one of them; Play opens the game in a tab of its own, its menu naming the goal (3 lives — top score wins), and a match against the computer at Hard is played to the result | `tests/game-hex-raid.spec.ts` | done |
| N109 | A best of three by invitation: from Hex Raid's home a friend is invited by nickname once in each way to fly — Pacifist, Blitz, then Hex Raid — each invitation lands in their private conversation as that mode's match, both enter it, both are ready, the host starts, each match played to its end leaves its result card in the same conversation, and the host ends that session before the next invitation — three cards in all | `tests/game-hex-raid.spec.ts` | done |
| N110 | Hex Boxing's home has its one way; Play opens the game in a tab of its own, its menu naming the match (Best of 3 rounds), and a fight against the computer at Hard is boxed to the result | `tests/game-hex-boxing.spec.ts` | done |
| N111 | A fight between friends, round by round: Find a partner on Hex Boxing's home puts a seat's card in #hex-boxing, a friend already there takes it with Join, both are ready, the host starts; round one ends with one boxer a round up on both screens and round two begins, the fight goes on until a boxer has two rounds, the result shows in both rooms, and Scoreboard says it in the channel with both names | `tests/game-hex-boxing.spec.ts` | done |
| N112 | Hex Outlaw's home lists its four streets — Hex Outlaw, Ricochet, Stagecoach and No Man's Land; Play on each opens the game in a tab of its own, its menu naming the match (First to 10 · best of 3 rounds), and against the computer at Hard each street is a duel under way; on Hex Outlaw's own street the duel is played to the result | `tests/game-hex-outlaw.spec.ts` | done |
| N113 | A duel by invitation on Ricochet: from Hex Outlaw's home a friend is invited by nickname with Ricochet picked under Play with somebody you know; the invitation lands in their private conversation as that street's match, both enter it, both are ready, the host starts, the duel of bank shots is played to its end and its result card lands in the same conversation | `tests/game-hex-outlaw.spec.ts` | done |
| N114 | Hex Tennis's home lists its three formats — Hex Tennis (a full set), Quick Match and Sudden Death; Play on each opens the game in a tab of its own, and against the computer at Hard each is a match under way; Quick Match is played to the result | `tests/game-hex-tennis.spec.ts` | done |
| N115 | A Sudden Death tournament in #hex-tennis: two semifinals, each made with Find a partner on the home's Sudden Death row — a seat's card in the channel, a friend already there takes it with Join, both ready, the host starts — are played to the end one after the other and Scoreboard says each result in the channel; the two winners meet in a final made the same way, played to the end, its result on both screens and its card in the finalists' private conversation | `tests/game-hex-tennis.spec.ts` | done |
| N116 | Hex Hockey's home lists its three formats — Hex Hockey (three periods), Blitz and Showdown; Play on each opens the game in a tab of its own, its menu naming the match, and against the computer at Hard each is a match under way | `tests/game-hex-hockey.spec.ts` | done |
| N117 | Climbing the ranking: a player with no rating yet plays Blitz with Find a partner on the home's Blitz row, a friend taking the seat in #hex-hockey; after the match both are in the Rating list of the home's Ranking tab, one above the 1200 everybody starts at and one below; a second Blitz match against another friend moves the player's rating again, and the You tab gives the player's rating and place | `tests/game-hex-hockey.spec.ts` | done |
| N118 | Light Trails' home has its one way; Play opens the game in a tab of its own, its menu naming First to 3 games, and a match against the computer at Hard, the player's own cycle steered by the seat's AI, is played to its result | `tests/game-light-trails.spec.ts` | done |
| N119 | Find a partner on Light Trails' home puts a seat's card in #light-trails; a friend's Join takes it, both are ready, the match runs with both cycles steered from their own screens while a third person watches it, and Scoreboard says the result in the channel | `tests/game-light-trails.spec.ts` | done |
| N120 | From the stands: while two friends play Light Trails, a third finds their match under #light-trails' topic and in the Live tab of the game's home, and watches it from there in a tab of its own — Live, one watching, both players named — to the end, where the watch page gives the score; its "Play Light Trails yourself" leads to the home, where the watcher's Find a partner is taken by the match's winner, and the loser, from the channel, watches that match, its players told one is watching | `tests/game-light-trails.spec.ts` | done |
| N121 | Pixel Tanks' home has its one way; Play opens the game in a tab of its own, its menu naming Best of 3 rounds, and a match against the computer at Hard, the player's own tank driven by the seat's AI, is played to its result | `tests/game-pixel-tanks.spec.ts` | done |
| N122 | Find a partner on Pixel Tanks' home puts a seat's card in #pixel-tanks; a friend's Join takes it, both are ready, the match runs with both tanks driven from their own screens while a third person watches it, and Scoreboard says the result in the channel | `tests/game-pixel-tanks.spec.ts` | done |
| N123 | A rematch: a Pixel Tanks match made with Find a partner and played to its end shows Final Score on both screens; the one who did not win presses Rematch on it and, the seat having been taken for this game, the second match starts on both screens in the same room with no second yes, played to its end with its own Final Score | `tests/game-pixel-tanks.spec.ts` | done |
| N124 | Hex Enduro's home lists its three races — Hex Enduro (three days), Night Race and Sprint; Play on each opens the game in a tab of its own, its menu naming the race, and against the computer at Hard each is a race under way | `tests/game-hex-enduro.spec.ts` | done |
| N125 | Find a partner on the home's Sprint row puts a seat's card in #hex-enduro; a friend's Join takes it, both are ready, the race runs with both cars driven from their own screens while a third person watches it, and Scoreboard says the result in the channel | `tests/game-hex-enduro.spec.ts` | done |
| N126 | A double header: a Sprint made with Find a partner is raced to its Final Score; in the same session the host goes Back to games, proposes Night Race from the session's games, the friend is asked — "wants to play" — and accepts, and the night race is run in the same room to its own Final Score | `tests/game-hex-enduro.spec.ts` | done |
| N127 | Hex Skiing's home lists its three descents — Hex Skiing (best of three runs), Escape and Clean Run; Play on each opens the game in a tab of its own, its menu naming the descent, and against the computer at Hard each is a descent under way | `tests/game-hex-skiing.spec.ts` | done |
| N128 | Find a partner on the home's Escape row puts a seat's card in #hex-skiing; a friend's Join takes it, both are ready, the descent runs with the same slope — trees, rocks and gates — on both screens while a third person watches it, and Scoreboard says the result in the channel | `tests/game-hex-skiing.spec.ts` | done |
| N129 | The avalanche: an Escape made with Find a partner runs past the point where the slope grows thicker; the avalanche, slower than the skiers at first, speeds up until its front comes into view behind them, and swallows them, the Final Score on both screens | `tests/game-hex-skiing.spec.ts` | done |
| N130 | Hex Frost's home lists its three games — Hex Frost (best of five rounds), Blizzard and Peaceful; Play on each opens the game in a tab of its own, its menu naming the game, and against the computer at Hard each is a round under way | `tests/game-hex-frost.spec.ts` | done |
| N131 | Find a partner on the home's Blizzard row puts a seat's card in #hex-frost; a friend's Join takes it, both are ready, the round runs with the same ice — blocks, enemies and both igloos — on both screens while a third person watches it, and Scoreboard says the result in the channel | `tests/game-hex-frost.spec.ts` | done |
| N132 | The steal: in a Blizzard made with Find a partner, the igloos grow as each skater lands on white blocks, and a landing on the rival's block takes a piece from their igloo for one's own — one igloo up as the other goes down — until the round ends and the Final Score is on both screens | `tests/game-hex-frost.spec.ts` | done |
| N133 | A whole Hex Jungle expedition, played by its computer player through the explorer's keys: Play on the home's row opens the stage, the explorer finds treasure, goes down into the tunnels, and the run ends on its own — the 32nd treasure or the twenty minutes — with its points on the result, saved and a personal best; Scoreboard posts its card, Personal best, in #hex-jungle, and the home's ranking puts the run above the friends' best runs | `tests/game-hex-jungle.spec.ts` | done |
| N134 | Dealt until won, by its computer player through the canvas's taps and drags: a deal with no way on is ended with End — written down as it stood, Ended early — and Play again deals another; a won deal's cards cascade, its points come up as a personal best, Scoreboard posts its card in #hex-solitaire (and none for the deals given up), and the home's ranking puts it above the friends' best games | `tests/game-hex-solitaire.spec.ts` | done |
| N135 | A deal won against the clock by its computer player through the canvas's taps and drags: cards into the free cells and runs between columns, the rest going up by themselves once every column runs down, the cascade; the result's points carry the time bonus and are a personal best, Scoreboard posts that card in #hex-freecell, and the home's ranking puts it above the friends' best games | `tests/game-hex-freecell.spec.ts` | done |
| N136 | A one-suit game won suit by suit by its computer player through the canvas's taps and drags, on a deal the page names: rows dealt from the deck, each whole suit going to its place, the eighth ending the game with the cascade; the result's points are a personal best, Scoreboard posts that card in #hex-spider, and the home's ranking puts it above the friends' best games | `tests/game-hex-spider.spec.ts` | done |
| N137 | Level by level, by its computer player through the canvas — a click opens, a right click flags — on a deal the page names: the beginner field won, then Intermediate, then Expert; each win's points carry its level's weight, so the Expert win is the personal best Scoreboard posts in #hex-mines and the one that tops the home's ranking, above the friends' best games | `tests/game-hex-mines.spec.ts` | done |
| N138 | A Hard grid solved by its computer player through the canvas — a tap on a square, a tap on its digit — by logic alone, no mistake and no hint; the win's points carry the Hard level's weight and are a personal best, Scoreboard posts that card in #hex-sudoku, and the home's ranking puts it above the friends' best games | `tests/game-hex-sudoku.spec.ts` | done |
| N139 | A Sprint won by its computer player through the keys — each piece turned, slid and dropped where it leaves the well lowest — forty zigzag rows against the clock; the time's points are a personal best, Scoreboard posts that card in #hex-blocks, and the home's ranking puts it above the friends' best Sprints | `tests/game-hex-blocks.spec.ts` | done |
| N140 | Both people entering the starting room at the same moment see each other in it, and Start lights once both are Ready | `tests/p2p-surface.spec.ts` | done |

### O - Chat UI Micro-Journeys

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| O1 | Emoji picker opens, searches, inserts emoji, closes (features P1) | `tests/chat-emoji.spec.ts` | done |
| O2 | Formatting buttons insert expected IRC control codes (features P1) | `tests/chat-formatting-advanced.spec.ts` | done |
| O3 | Strip formatting toggle affects rendered formatted text (features P2) | `tests/chat-formatting-advanced.spec.ts` | done |
| O4 | Multi-line paste confirmation send/cancel paths (features P1) | `tests/chat-paste.spec.ts` | done |
| O5 | Large paste flood warning and sequential send order (features P2) | `tests/chat-paste.spec.ts` | done |
| O6 | Search opens, highlights, navigates, invalid regex errors (features P1) | `tests/chat-search.spec.ts` | done |
| O7 | Search options persist while search stays open (features P2) | `tests/chat-search.spec.ts` | done |
| O8 | Reply context menu creates reply bar; send includes reply block; dismiss cancels (features P1) | `tests/chat-message-actions.spec.ts` | done |
| O9 | Edit last own message with ArrowUp; submit edit updates message (features P1) | `tests/chat-message-actions.spec.ts` | done |
| O10 | Delete own message marks deleted placeholder for both users (features P1) | `tests/chat-message-actions.spec.ts` | done |
| O11 | Retry failed pending message appears when send rejected by mode/mute (features P2) | `tests/chat-message-actions.spec.ts` | done |
| O12 | Nicklist context menu query/whois/ignore/op/voice actions (features P1) | `tests/chat-context-menus.spec.ts` | done |
| O13 | Conversation context menu mark-read, mute, copy, leave/settings (features P2) | `tests/chat-context-menus.spec.ts` | done |
| O14 | Hover card shows registered/away/idle/shared channel info (features P2) | `tests/chat-hover-card.spec.ts` | done |
| O15 | URL catcher records links, search filters, preview updates (features P2) | `tests/chat-url-catcher.spec.ts` | done |
| O16 | Address Book add/edit/remove contact, notify, color, control entries (features P2) | `tests/chat-address-book.spec.ts` | done |
| O17 | Custom nick color applies to chat nick rendering (features P2) | `tests/chat-address-book.spec.ts` | done |
| O18 | Keyboard shortcuts switch windows/open dialogs without accidental submit (features P1) | `tests/chat-keyboard.spec.ts` | done |
| O19 | Status bar mute toggle reflects mute state and survives rerender (features P2) | `tests/chat-statusbar.spec.ts` | done |
| O20 | An uploaded image renders as an inline thumbnail with an authorized download | `tests/chat-attachments.spec.ts` | done |
| O21 | Non-inline uploads render as safe file cards carrying path metadata | `tests/chat-attachments.spec.ts` | done |
| O22 | The nicklist renders a role-grouped IRC roster with status badges inside the platform sidebar | `tests/chat-nicklist-sidebar.spec.ts` | done |
| O23 | A BBC RSS item renders as a rich Markdown message in the desktop timeline | `tests/chat-rss-link-preview-visual.spec.ts` | done |
| O24 | The BBC RSS Markdown preview stays contained at phone width | `tests/chat-rss-link-preview-visual.spec.ts` | done |
| O25 | A pasted link grows the RSS card under the message, live and again after a reload | `tests/chat-link-card.spec.ts` | done |
| O26 | A card landing decorates its message in place, without reordering the conversation | `tests/chat-link-card.spec.ts` | done |
| O27 | A link in the first private message is captured and carded on both sides, once | `tests/chat-pm-link-card.spec.ts` | done |
| O28 | Reacting from the smiley the pointed-at line shows reaches the other person's screen, and clicking again removes it | `tests/chat-message-actions.spec.ts` | done |
| O29 | A link posted in a channel asks before opening a tab, naming the host and the whole address | `tests/chat-open-tab-confirm.spec.ts` | done |
| O30 | Cancelling the question opens nothing and leaves the conversation where it was | `tests/chat-open-tab-confirm.spec.ts` | done |
| O31 | Ctrl-clicking a link skips the question, because it already asked for a tab | `tests/chat-open-tab-confirm.spec.ts` | done |
| O32 | On a desktop the composer toolbar offers the microphone; a discarded take sends nothing, a finished one is sent alone — even with a file attached mid-take, which stays pending — and a file attached alone sends without text | `tests/chat-voice-messages.spec.ts` | done |
| O33 | The conversation is one Tab stop: arrows move between lines, Enter reacts, Shift+F10 opens the line's menu | `tests/chat-message-actions.spec.ts` | done |
| O34 | One conversation holding every kind of line — runs of one speaker, a mention, /me, a reply, emoji alone, photos, a reaction, an edit and a delete — read on a desktop and on a phone | `tests/chat-message-layout.spec.ts` | done |
| O35 | A sound attached to a message plays in the Hex player: Play, Pause where it was, the position slider, Stop back at the start — never the browser's own controls | `tests/hex-player.spec.ts` | done |
| O36 | A video attached to a message plays on the Hex player's screen, with a key to fill the screen, and comes back to the start when it ends | `tests/hex-player.spec.ts` | done |
| O37 | Only one thing plays at a time: starting a second sound pauses the first | `tests/hex-player.spec.ts` | done |
| O38 | On a phone the Hex player fits the conversation's width with every key reachable | `tests/hex-player.spec.ts` | done |
| O39 | A voice message recorded in the browser — a file with no length of its own — plays and moves through the length the server measured | `tests/hex-player.spec.ts` | done |
| O40 | Typed and clicked give one result: nick double-click opens the PM, a #channel in a message joins it, menu Kick says what /kick says | `tests/chat-context-menus.spec.ts` | done |

### P - Persistence, Reconnect, History, No-Focus-Steal

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| P1 | Registered PM partners restore on reconnect ordered by recency (features P0) | `tests/chat-persistence.spec.ts` | done |
| P2 | Guest PM partners do not persist after reconnect (features P1) | `tests/chat-persistence.spec.ts` | done |
| P3 | Incoming PM marks indicator without switching active tab (features P0) | `tests/chat-no-focus-steal.spec.ts` | done |
| P4 | Incoming channel message marks unread without switching active tab (features P0) | `tests/chat-no-focus-steal.spec.ts` | done |
| P5 | Perform/autojoin on reconnect create tabs without focus steal (features P0) | `tests/chat-autojoin.spec.ts`, `tests/chat-perform.spec.ts` | done |
| P6 | Registered aliases/perform/autojoin/ignore/notify/colors persist (features P1) | `tests/chat-settings-persistence.spec.ts` | done |
| P7 | Guest aliases/perform/autojoin/ignore/notify are session-only (features P2) | `tests/chat-settings-persistence.spec.ts` | done |
| P8 | Browser reload keeps chat session and reconnects LiveView cleanly (features P1) | `tests/chat-reconnect.spec.ts` | done |
| P9 | Reconnect UI disables input and preserves typed draft (features P2) | `tests/chat-reconnect.spec.ts` | done |
| P10 | Scroll loader loads older channel/PM history without duplicates (features P2) | `tests/chat-history-pagination.spec.ts` | done |
| P10a | Scrolling back loads the older page, keeps the reader's place, and marks the beginning of history (features P1) | `tests/chat-infinite-scroll.spec.ts` | done |
| P10b | Pagination survives an ignored author filling the first page (`has_more` comes from the database) (features P1) | `tests/chat-infinite-scroll.spec.ts` | done |
| P10c | Trusted Terminals security log pages past the first page and closes with an end marker (features P2) | `tests/chat-trusted-terminals-pagination.spec.ts` | done |
| P10d | A 1000-message channel walks back to its first message: every window consecutive, no page fetched and dropped (features P1) | `tests/chat-scrollback-audit.spec.ts` | done |
| P11 | `/whois` idle increases and resets after command/message (features P2) | `tests/chat-idle.spec.ts` | done |
| P12 | PM typing indicator appears and clears after timeout or send (features P1) | `tests/chat-typing-indicator.spec.ts` | done |
| P13 | Newest channel messages stay visible until the reader intentionally scrolls up | `tests/chat-autoscroll.spec.ts` | done |
| P14 | Paging back through history leaves the reader where they were reading | `tests/chat-scrollback-position.spec.ts` | done |
| P15 | A message arriving while the reader is in history does not move them | `tests/chat-scrollback-position.spec.ts` | done |
| P16 | The view stays on the newest message while the reader is at the end | `tests/chat-scrollback-position.spec.ts` | done |
| P17 | A short outage shows the reconnect banner but not the intrusive modal (BA1) | `tests/chat-deploy-reconnect.spec.ts` | done |
| P18 | A cold remount does not replay the login sequence (BA2) | `tests/chat-deploy-reconnect.spec.ts` | done |
| P19 | A mention made while away is counted, listed in the Mentions window, and leads back to the line | `tests/chat-mentions.spec.ts` | done |
| P20 | Reading, leaving, receiving and coming back draws the new-messages rule in the right place | `tests/chat-unread-divider.spec.ts` | done |

### Q - Catalog, Help, Parser, And Command Surface

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| Q1 | `/help` output includes every registered command and no stale command names (features P1) | `tests/chat-command-registry.spec.ts` | done |
| Q2 | `/help <command>` renders detailed inline help for every registered command (features P1) | `tests/chat-command-registry.spec.ts` | done |
| Q3 | Inline command help deep links render full Help Topics pages (features P1) | `tests/chat-command-registry.spec.ts` | done |
| Q4 | Command autocomplete exposes every registered command grouped by category (features P2) | `tests/chat-command-registry.spec.ts` | done |
| Q5 | Slash commands are case-insensitive for channel, PM, and service handlers (features P1) | `tests/chat-command-parser.spec.ts` | done |
| Q6 | Leading/trailing whitespace around commands and args keeps dispatch behavior (features P1) | `tests/chat-command-parser.spec.ts` | done |
| Q7 | Bare slash inputs show helpful errors without changing active tab state (features P2) | `tests/chat-command-parser.spec.ts` | done |
| Q8 | Free-text command args preserve punctuation, repeated spaces, unicode, and IRC formatting (features P2) | `tests/chat-command-parser.spec.ts` | done |
| Q9 | Sensitive command names/args cannot be recalled from command history (features P1) | `tests/chat-command-history-sensitive.spec.ts` | done |
| Q10 | Recent-command autocomplete ranks safe commands without leaking sensitive commands (features P2) | `tests/chat-command-history-sensitive.spec.ts` | done |

### R/Y - Security, Safety, And Rendering Additions

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| R1 | Chat message HTML/script content renders escaped and never executes (features P0) | `tests/chat-security-escaping.spec.ts` | done |
| R2 | Topic, welcome, MOTD, away, bio, alias expansion, bot response, and autorespond output escape HTML/script content (features P0) | `tests/chat-security-escaping.spec.ts` | done |
| R3 | Unsafe URL schemes such as `javascript:` and `data:` are not rendered as clickable links (features P0) | `tests/chat-security-links.spec.ts` | done |
| R4 | Long unbroken words and very long URLs stay inside the desktop chat layout (features P2) | `tests/chat-message-rendering.spec.ts` | done |
| R5 | Unicode, emoji, combining marks, and non-Latin text survive send, reload, edit, search, and visible copy flows (features P2) | `tests/chat-unicode.spec.ts` | done |
| R6 | Message input enforces the 1000-character limit for typing, paste, Send button, and Enter submit (features P1) | `tests/chat-input-limits.spec.ts` | done |
| R7 | Paste confirmation disables Send above max line count and Cancel restores input focus (features P1) | `tests/chat-paste-limits.spec.ts` | done |
| R8 | Flood Protection settings affect rapid paste behavior and Reset Defaults restores effective defaults (features P1) | `tests/chat-flood-protection.spec.ts` | done |
| R9 | P2P command errors and failed sends leave no stale pending messages or disabled input (features P2) | `tests/chat-rate-limit.spec.ts` | done |
| R10 | Empty message edit opens delete confirmation and cancel restores normal input state (features P1) | `tests/chat-message-edit-delete-edges.spec.ts` | done |
| Y10 | Reciprocal autorespond notice rules fire once and do not loop (features P0) | `tests/chat-autorespond-loop.spec.ts` | done |

### S - Message Lifecycle Additions

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| S1 | Non-author cannot edit or delete another user's channel message (features P0) | `tests/chat-message-permissions.spec.ts` | done |
| S2 | PM messages support reply, edit, delete, and deleted placeholders (features P1) | `tests/chat-pm-message-actions.spec.ts` | done |
| S3 | Reply preview updates when the parent message is edited (features P1) | `tests/chat-message-reply-edges.spec.ts` | done |
| S4 | Reply preview shows deleted state when the parent message is deleted (features P1) | `tests/chat-message-reply-edges.spec.ts` | done |
| S5 | Reply parent link scrolls to and highlights a loaded parent message (features P2) | `tests/chat-message-reply-edges.spec.ts` | done |
| S6 | Reply parent link reports clearly when the parent is only in older unloaded history (features P2) | `tests/chat-message-reply-history.spec.ts` | done |
| S7 | Search history mode highlights matches that become available after scroll pagination (features P2) | `tests/chat-search-history.spec.ts` | done |
| S8 | Search Next/Prev scrolls the active highlighted result into view and preserves active highlight (features P2) | `tests/chat-search-navigation.spec.ts` | done |
| S9 | Search closes on channel, PM, and Status switches while preserving the last query for reopening (features P2) | `tests/chat-search-window-state.spec.ts` | done |
| S10 | Failed pending message retry succeeds after removing the blocking channel mode (features P1) | `tests/chat-message-retry.spec.ts` | done |
| S11 | Failed pending message can be deleted without leaving retry/orphan UI behind (features P2) | `tests/chat-message-retry.spec.ts` | done |
| S12 | Message timestamps use detected browser timezone with the current default `dd/mm HH:MM` format (features P2) | `tests/chat-timestamps.spec.ts` | done |
| S13 | Saving a message from its menu keeps it in the Saved Messages window, privately, with a note (features P1) | `tests/chat-saved-messages.spec.ts` | done |
| S14 | A message that was answered counts its replies and opens them together, while every reply stays in the room (features P1) | `tests/chat-threads.spec.ts` | done |
| S15 | An operator pins a line from its right-click menu; every member gets the Pinned button and the window lists it; Unpin there removes it | `tests/chat-pins.spec.ts` | done |
| S16 | `/pin <id>` and `/unpin <id>` do the same by number; a regular member is refused and has no Pin menu item | `tests/chat-pins.spec.ts` | done |

### T - Desktop Shell, Menus, Toolbars, Dialogs, And Keyboard

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| T1 | File/View/Tools/Help menu items open the same shell surfaces as keyboard equivalents where both exist (features P1) | `tests/chat-menu-toolbar-parity.spec.ts` | done |
| T2 | Menus keep chat input focus and intentional dialog inputs own focus (features P1) | `tests/chat-menu-focus.spec.ts` | done |
| T3 | About dialog opens from the Help menu and from Start, closes cleanly, and restores chat input focus (features P2) | `tests/chat-about-dialog.spec.ts` | done |
| T3b | The one About, opened from Start and from the About this site folder, is photographed | `tests/chat-about-dialog.spec.ts` | done |
| T4 | View menu toggles conversations, nicklist, channel list, and search without losing active tab or unread state (features P1) | `tests/chat-view-menu.spec.ts` | done |
| T5 | Tools menu opens Address Book, Highlights, URL Catcher, Channel Central, Perform, Sound, Flood Protection, Alias, Custom Menus, and Autorespond (features P1) | `tests/chat-tools-menu.spec.ts` | done |
| T6 | Escape closes only the topmost dialog/menu layer and preserves underlying state (features P1) | `tests/chat-dialog-keyboard.spec.ts` | done |
| T7 | Enter submits primary sub-dialog action and Escape/cancel paths discard drafts (features P2) | `tests/chat-dialog-keyboard.spec.ts` | done |
| T8 | Tab focus stays inside major modal dialogs (features P2) | `tests/chat-dialog-keyboard.spec.ts` | done |
| T9 | Window switch shortcuts skip Status and cycle channels/PMs in stable order (features P1) | `tests/chat-window-shortcuts.spec.ts` | done |
| T10 | Shortcut cheatsheet opens from Help menu and shortcut, lists active bindings, and does not submit draft input (features P2) | `tests/chat-cheatsheet.spec.ts` | done |
| T10b | A key is drawn the same way wherever it is named — the cheatsheet, a game's page, the help — and each is photographed | `tests/keycaps.spec.ts` | done |
| T11 | Dialog title close, cancel buttons, and backdrop paths close major dialogs consistently (features P2) | `tests/chat-dialog-close.spec.ts` | done |
| T12 | Reconnect state disables destructive shell menus while keeping Help accessible and preserving draft input (features P1) | `tests/chat-reconnect-shell.spec.ts` | done |
| T13 | Taskbar collapses a window family into one grouped entry, expands it, and drops back to a plain button (features P2) | `tests/chat-taskbar-groups.spec.ts` | done |
| T14 | Window title bar, taskbar button, and browser tab all name the active conversation `#channel[nick]` and follow tab switches (features P1) | `tests/chat-window-title.spec.ts` | done |
| T15 | Activity flash alternates over the conversation's name and restores it (features P1) | `tests/chat-window-title.spec.ts` | done |
| T16 | A private message titles the window `remote:mine` (features P2) | `tests/chat-window-title.spec.ts` | done |
| T17 | Every desktop hangs the wallpaper, and the file behind it really loads | `tests/desktop-wallpaper.spec.ts` | done |
| T18 | A phone-width viewport hangs the tall wallpaper instead of the wide one | `tests/desktop-wallpaper.spec.ts` | done |
| T19 | The wide wallpaper is preloaded in the head; the tall one deliberately is not | `tests/desktop-wallpaper.spec.ts` | done |
| T24 | The character made in a space stands beside the nickname in the chat, in the nicklist and on the hover card, and View ▸ Character Portraits turns them off (features P2) | `tests/chat-character-portraits.spec.ts` | done |
| T25 | The desktop's Tools folder lists what Start ▸ Tools lists — Saved Messages and Events included — and each opens its window (features P2) | `tests/desktop-tools-folder.spec.ts` | done |

### U - Dialog CRUD And Settings Depth

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| U1 | Highlight dialog adds, edits, removes a word/color and matching inbound messages render highlighted (features P1) | `tests/chat-highlights.spec.ts` | done |
| U2 | Highlight settings persist for registered users and remain session-only for guests after reload (features P2) | `tests/chat-highlights-persistence.spec.ts` | done |
| U3 | Sound Settings OK/Apply/Cancel/Preview persists only intended settings (features P2) | `tests/chat-sound-settings.spec.ts` | done |
| U4 | Sound mute/status-bar setting and Sound Settings preview stay in sync across rerenders/reconnect (features P2) | `tests/chat-sound-settings.spec.ts` | done |
| U5 | Flood Protection save/reset/cancel paths update effective paste flood behavior only when intended (features P1) | `tests/chat-flood-protection.spec.ts` | done |
| U6 | Perform window edit/move/toggle-enabled paths mirror slash command behavior and reconnect execution (features P1) | `tests/chat-perform-dialog.spec.ts` | done |
| U6b | Removing the last row keeps the keyboard inside the list instead of dropping it on the page | `tests/chat-perform-dialog.spec.ts` | done |
| U7 | Auto-Join window add/edit/remove paths mirror slash command behavior and reconnect execution (features P1) | `tests/chat-perform-dialog.spec.ts` | done |
| U8 | Autorespond dialog add/edit/toggle/delete validates fields and mirrors slash list output (features P1) | `tests/chat-autorespond-dialog.spec.ts` | done |
| U9 | Custom Menus dialog validates duplicate labels, empty command, command chaining, and tab-specific menu types (features P1) | `tests/chat-custom-menus-dialog.spec.ts` | done |
| U10 | Alias dialog validates duplicate aliases, empty expansion, recursion warning, and cancel/discard behavior (features P1) | `tests/chat-alias-dialog-edges.spec.ts` | done |
| U11 | Notify List dialog auto-WHOIS and auto-add-PM settings affect later online/PM behavior (features P1) | `tests/chat-notify-settings.spec.ts` | done |
| U12 | Address Book contact notes surface in hover card and whois output (features P2) | `tests/chat-address-book-contacts.spec.ts` | done |
| U13 | Address Book nick color edit/delete immediately updates existing chat rows and future rows (features P2) | `tests/chat-address-book-colors.spec.ts` | done |
| U14 | Control-list entries from Address Book match `/ignore` filtering behavior by type (features P1) | `tests/chat-address-book-control.spec.ts` | done |
| U15 | Channel Central ban exception and invite exception add/remove flows affect join/ban behavior (features P1) | `tests/chat-channel-central-exceptions.spec.ts` | done |
| U16 | Channel Central topic/mode edits stay in sync with slash command output after dialog close/reopen (features P2) | `tests/chat-channel-central-sync.spec.ts` | done |
| U17 | The Sounds window carries a Notify box per event and says what the browser answered about permission | `tests/chat-sound-settings.spec.ts` | done |
| U18 | The Sounds window offers one switch for notifications with the chat closed, and remembers it per browser | `tests/chat-sound-settings.spec.ts` | done |
| U19 | An administrator adds a server emoji from its window, and everybody writing :name: sees the picture while an unknown name stays text (features P2) | `tests/chat-server-emoji.spec.ts` | done |
| U20 | An administrator's desktop has the Admin and System folders, and the Admin folder lists the same windows as the Start menu's Admin group, Server Emoji included | `tests/chat-server-emoji.spec.ts` | done |

### V - Conversations, Tabs, Unread, Mute, And No-Focus-Steal Depth

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| V1 | Conversation sidebar section collapse/expand state survives rerenders and does not affect active tab (features P2) | `tests/chat-conversations-sidebar.spec.ts` | done |
| V2 | Popular channel item joins/switches channel through browser UI without command typing (features P2) | `tests/chat-conversations-sidebar.spec.ts` | done |
| V3 | Browse all channels from conversations sidebar opens the channel list and preserves the previous filter search (features P2) | `tests/chat-conversations-sidebar.spec.ts` | done |
| V4 | Conversation context menu Mark Read clears unread indicators in the tab bar and conversations sidebar without switching focus (features P1) | `tests/chat-conversation-unread.spec.ts` | done |
| V5 | Muted channels and PM conversations suppress sound/title flash while keeping visual unread indicators (features P1) | `tests/chat-conversation-mute.spec.ts` | done |
| V6 | Copy name from the conversations context menu writes channel and PM targets to the clipboard (features P2) | `tests/chat-conversation-context-clipboard.spec.ts` | done |
| V7 | Leave from the conversations context menu removes only the targeted inactive or active channel (features P1) | `tests/chat-conversation-context-leave.spec.ts` | done |
| V8 | Channel Settings from the conversations context menu opens Channel Central for the targeted channel, not the active channel (features P1) | `tests/chat-conversation-context-settings.spec.ts` | done |
| V9 | Closing unread channel and PM tabs clears stale unread state before the conversation is reopened (features P2) | `tests/chat-tab-unread-edges.spec.ts` | done |
| V10 | Incoming PM and typing from an ignored user do not create unread indicators, typing UI, or title flash (features P1) | `tests/chat-ignore-notifications.spec.ts` | done |
| V11 | Incoming invite from an ignored user does not open invite UI or steal focus (features P1) | `tests/chat-ignore-notifications.spec.ts` | done |
| V12 | Multiple simultaneous PM unread counts update independently and reset only when each PM is opened (features P1) | `tests/chat-pm-unread-multiple.spec.ts` | done |
| V13 | A visitor's sidebar suggests by subject: a Games section opening with #retro-games and the game rooms, empty ones included, then News with the rooms in the reader's language first, then the popular channels about anything else — each row carrying only its language flag, on a desktop and on a phone | `tests/chat-conversations-sidebar.spec.ts` | done |
| V14 | "See more…" under a featured section opens the Channel List narrowed to that subject, said by a strip above the rooms; the Category list switches the subject, the strip's X shows every room again, and a member and a visitor get the same — on a desktop and on a phone | `tests/chat-conversations-sidebar.spec.ts` | done |

### W - Presence, Identity, Nick Changes, Whois/Whowas

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| W1 | Remote nick change updates nicklist, existing PM tab labels, conversations sidebar PM item, future channel attribution, and future PM routing (features P1) | `tests/chat-nick-change-realtime.spec.ts` | done |
| W2 | Nick collision shows an error without opening takeover flow and both users keep their channel membership (features P1) | `tests/chat-nick-change-edges.spec.ts` | done |
| W3 | Registered nick password dialog Cancel keeps the old nickname, active channel, and usable chat input (features P1) | `tests/chat-nickserv-dialog-edges.spec.ts` | done |
| W4 | NickServ register/drop changes are reflected by another user's `/whois Registered:` output without reconnect (features P2) | `tests/chat-nickserv-whois-realtime.spec.ts` | done |
| W5 | `/whowas` for an online nick points users to `/whois` for current info instead of stale/offline lookup (features P2) | `tests/chat-whowas-edges.spec.ts` | done |
| W6 | `/whowas` records expire after the configured retention period using the public admin setting (features P3) | `tests/chat-whowas-edges.spec.ts` | done |
| W7 | Away auto-reply fires once per sender, resets after clearing away, and fires again after a new away message (features P1) | `tests/chat-away-edges.spec.ts` | done |
| W8 | Away state immediately updates already-open channel nicklists and nicklist hover cards (features P2) | `tests/chat-away-edges.spec.ts` | done |
| W9 | Notify auto-WHOIS emits online notification plus WHOIS registration detail when a watched user connects (features P1) | `tests/chat-notify-settings.spec.ts` | done |
| W10 | Notify auto-add-PM adds first PM partners and persists the entry across registered-user reconnect (features P1) | `tests/chat-notify-settings.spec.ts` | done |
| W11 | Passive tab switching, dialog open/close, and nicklist hover do not reset the observed idle timer (features P2) | `tests/chat-idle-passive.spec.ts` | done |
| W12 | A private conversation shows the same user list as a channel, listing both participants with the peer first (features P1) | `tests/chat-pm-user-list.spec.ts` | done |
| W13 | The peer's away state reaches a private conversation's user list with no channel in common (features P1) | `tests/chat-pm-user-list.spec.ts` | done |
| W14 | Another case of a registered nickname asks for its password and signs in shown as typed | `tests/nickname-casemap.spec.ts` | done |
| W15 | `/msg alice` reaches whoever is online as AlIcE, live | `tests/nickname-casemap.spec.ts` | done |
| W16 | `/op alice` finds the member AlIcE and the nick list keeps her spelling | `tests/nickname-casemap.spec.ts` | done |
| W17 | An identified user changes only the case of their nickname without a password | `tests/nickname-casemap.spec.ts` | done |
| W18 | Everybody's nickname carries the flag of the language they use the chat in: the user list, their lines, the hover card and a private conversation's row and tab, on a desktop and on a phone | `tests/chat-locale-flags.spec.ts` | done |
| W19 | A visitor watching without an account is listed under Visitors with the flag of the language the chat is shown to them in | `tests/chat-locale-flags.spec.ts` | done |
| W20 | The tools that list people draw the same flag: autocomplete, whois, the address book, notify list, nick colours, ignore list, URL catcher, mentions, pinned lines, Channel Central and a private conversation's typing line | `tests/chat-locale-flags.spec.ts` | done |
| W21 | A channel's founder sets the language it is spoken in with /cs language or Channel Central's Registration tab, and its flag is drawn beside the channel's name: the tab, the topic bar, the conversations list, the channel list and the public archive, on a desktop and on a phone | `tests/chat-locale-flags.spec.ts` | done |
| W22 | A channel's founder says what it is about with /cs category or Channel Central, and its coloured plaque is drawn ahead of the language flag beside the channel's name: the tab, the topic bar, the conversations list, the channel list and the public archive; the help lists every plaque | `tests/chat-locale-flags.spec.ts` | done |

### X - Channel Modes, Services, Permissions, Persistence Edges

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| X1 | Combined `+imntkl` channel modes survive Channel Central reopen and render in channel mode output (features P1) | `tests/chat-channel-mode-matrix.spec.ts` | done |
| X2 | `/mode -k` and `/mode -l` clear Channel Central state and remove join restrictions (features P1) | `tests/chat-channel-mode-matrix.spec.ts` | done |
| X3 | Wildcard ban masks block matching nicks, spare non-matching nicks, and allow rejoin after unban (features P2) | `tests/chat-channel-ban-masks.spec.ts` | done |
| X4 | Matching ban exception hostmask overrides a wildcard ban, and removal restores the ban (features P1) | `tests/chat-channel-ban-exceptions.spec.ts` | done |
| X5 | Matching invite exception hostmask allows invite-only join, and removal restores the restriction (features P1) | `tests/chat-channel-invite-exceptions.spec.ts` | done |
| X6 | ChanServ registered channel access survives an empty channel and later founder/member rejoins (features P1) | `tests/chat-chanserv-persistence.spec.ts` | done |
| X7 | Admin-transferred founder controls future ChanServ access after empty-channel rejoin (features P1) | `tests/chat-chanserv-transfer-persistence.spec.ts` | done |
| X8 | SOP/AOP/VOP hierarchy controls automatic roles and access-management permissions (features P2) | `tests/chat-chanserv-access-hierarchy.spec.ts` | done |
| X9 | Non-founder access mutations fail clearly and leave AOP/VOP state unchanged (features P1) | `tests/chat-chanserv-permission-edges.spec.ts` | done |
| X10 | Admin channel delete removes open tabs and sends after deletion target the fallback channel (features P1) | `tests/chat-admin-channel-destructive.spec.ts` | done |
| X11 | Admin channel purge removes visible history from already-open clients in realtime (features P2) | `tests/chat-admin-channel-purge-realtime.spec.ts` | done |
| X12 | Server bans block reconnect and stale-session desktop access until admin unban restores login (features P1) | `tests/chat-admin-ban-persistence.spec.ts` | done |
| X13 | Server mutes survive disconnect/reconnect and block sends until admin unmute restores sending (features P1) | `tests/chat-admin-user-mute-persistence.spec.ts` | done |
| X14 | Server operator role appears after reconnect and grants operator-only command/menu access (features P2) | `tests/chat-admin-role-persistence.spec.ts` | done |
| X15 | Admin audit log shows actor, target, action, and persisted reason for user ban entries (features P1) | `tests/chat-admin-audit-log.spec.ts` | done |
| X16 | a registered channel keeps its topic and modes while empty; an unregistered one forgets them | `tests/chat-chanserv-persistence.spec.ts` | done |

### Y - Bot And Automation Edges

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| Y1 | Duplicate bot name/nickname creation attempts show field-specific errors and leave one bot list row (features P1) | `tests/chat-bot-edges.spec.ts` | done |
| Y2 | Bot join/part across two channels updates each nicklist and `/bot info` channel count (features P1) | `tests/chat-bot-channel-membership.spec.ts` | done |
| Y3 | Bot custom command variables and HTML-like special characters render as escaped text (features P1) | `tests/chat-bot-custom-command-edges.spec.ts` | done |
| Y4 | Disabled bot state persists across Bot Management reopen and operator reconnect (features P2) | `tests/chat-bot-persistence.spec.ts` | done |
| Y5 | Timers execute in the window active at creation even when another tab is active at fire time (features P1) | `tests/chat-timer-window-context.spec.ts` | done |
| Y6 | Timer-fired `/query` opens a PM tab without switching away from the user's active tab (features P1) | `tests/chat-timer-window-context.spec.ts` | done |
| Y7 | A timer whose creation window disappears reports an error, removes itself, and does not deliver to another tab (features P2) | `tests/chat-timer-error-edges.spec.ts` | done |
| Y8 | Perform reconnect continues later entries after an earlier command reports an error (features P1) | `tests/chat-perform-error-edges.spec.ts` | done |
| Y9 | Auto-join reconnect continues later channels after an earlier key-protected channel fails (features P1) | `tests/chat-autojoin-error-edges.spec.ts` | done |
| Y11 | Alias commands expand inside timer, perform reconnect, and autorespond trigger flows (features P2) | `tests/chat-automation-composition.spec.ts` | done |
| Y12 | Rapid nick change plus immediate channel message leaves no stale old nick tab, nicklist row, or attribution (features P2) | `tests/chat-realtime-race-edges.spec.ts` | done |

### AA - Reconnect, Multi-Context, Browser State, And Destructive Safety

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| AA1 | Browser offline/online during an active PM preserves the PM draft, selected PM tab, existing unread PM badge, and typing indicator state (features P1) | `tests/chat-reconnect-window-state.spec.ts` | done |
| AA2 | Browser offline/online with an unsaved Alias Editor draft preserves the dialog inputs and can save/run the alias after reconnect (features P2) | `tests/chat-reconnect-dialog-state.spec.ts` | done |
| AA4 | A second context of the same nickname leaves the first one's unsaved draft and open dialog intact, and starts clean itself | `tests/multi-tab-takeover-edges.spec.ts` | done |
| AA5 | Admin kick while a target browser is offline redirects on reconnect but allows later login, while admin ban blocks reconnect until unban (features P1) | `tests/chat-admin-reconnect-edges.spec.ts` | done |
| AA6 | Closed registration blocks brand-new nick registration while existing registered users can still authenticate (features P1) | `tests/admin-registration-closed-edges.spec.ts` | done |
| AA7 | Closed registration keeps a nickname password-gated: a wrong password neither signs in nor displaces the session already using it, and the right one signs in beside it (features P2) | `tests/admin-registration-closed-edges.spec.ts` | done |
| AA8 | Mute survives reload for the account that set it, silences its sound preview, and does not leak to another session (features P2) | `tests/chat-mute-isolation.spec.ts` | done |

### MB - Mobile & Touch

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| MB1 | The phone desktop shows one fullscreen window at a time, switched via the taskbar | `tests/chat-mobile-desktop.spec.ts` | done |
| MB2 | Sidebars are reachable from the toolbar and the composer stays touch-sized | `tests/chat-mobile-desktop.spec.ts` | done |
| MB3 | The Start menu drills one level at a time | `tests/chat-mobile-desktop.spec.ts` | done |
| MB4 | The mobile taskbar collapses while the virtual keyboard is open | `tests/chat-mobile-desktop.spec.ts` | done |
| MB5 | Emoji opens from the mobile composer and inserts into a message | `tests/chat-mobile-message-flow.spec.ts` | done |
| MB6 | Long press drives reply and edit without a hardware keyboard | `tests/chat-mobile-message-flow.spec.ts` | done |
| MB7 | Message deletion confirms and cancels from the long-press menu | `tests/chat-mobile-message-flow.spec.ts` | done |
| MB8 | PM reply, edit, and delete work from touch message actions | `tests/chat-mobile-message-flow.spec.ts` | done |
| MB9 | Nicklist and conversation actions open by long press; Whois from it shows the /whois card | `tests/chat-mobile-message-flow.spec.ts` | done |
| MB10 | Every tab and control fits the phone's tab strip without clipping | `tests/chat-mobile-desktop.spec.ts` | done |
| MB11 | A voice message is recorded from the microphone in the phone composer's single toolbar row and sent on its own, keeping the typed draft | `tests/chat-mobile-voice.spec.ts` | done |
| MB12 | A reaction is picked from the quick picks on top of the line's long-press menu; no smiley is printed on the line | `tests/chat-mobile-message-flow.spec.ts` | done |
| MB13 | Swiping a line to the right opens the reply bar quoting it | `tests/chat-mobile-message-flow.spec.ts` | done |
| MB14 | Every conversation action stays on a 360px phone whatever the channel name or call state: the actions move under the tabs instead of leaving the screen | `tests/chat-mobile-fit.spec.ts` | done |
| MB15 | The message box grows with what is typed, up to a few lines, then scrolls, and shrinks back after sending — on a phone and on a desk | `tests/chat-mobile-fit.spec.ts` | done |
| MB16 | Tapping or clicking the topic opens it whole under the topic bar; Escape closes it | `tests/chat-mobile-fit.spec.ts` | done |
| MB17 | A P2P invite on a phone opens a toast whose Open button leads into the private message | `tests/chat-mobile-fit.spec.ts` | done |
| MB18 | On a phone a tip opens at the top, away from the message box, and keyboard tips say how to do it by touch | `tests/chat-mobile-fit.spec.ts` | done |
| MB19 | A P2P starting room on a phone keeps Ready and Start on screen for both people, clear of the ← Chat bar, while the panels above scroll | `tests/call-mobile-fit.spec.ts` | done |
| MB20 | A P2P call on a phone shows each camera whole, the self view keeps its name, and ← Chat stays whole and finger-sized beside the status message | `tests/call-mobile-fit.spec.ts` | done |
| MB21 | A P2P session that ends says what happened and offers Back to chat, on a phone and on a desk | `tests/call-mobile-fit.spec.ts` | done |
| MB22 | In a group call a raised hand shows on the raiser's picture for everyone and goes away when lowered; on a phone the reactions open clear of the self view and cameras are shown whole | `tests/call-mobile-fit.spec.ts` | done |
| MB23 | On a desk the P2P starting room, the P2P call and the group call keep filling their tiles as before | `tests/call-mobile-fit.spec.ts` | done |
| MB24 | On a touch screen every control of the main windows (chat, Channel Central, Help, About, Notify list, Find, URL Catcher, Start menu, a dialog) is at least a 32px fingertip square, counting the label of a box | `tests/touch-targets-mobile.spec.ts` | done |
| MB25 | On a phone with many windows open the taskbar names the window in front and shows every other as its icon; when the strip runs past an edge an arrow says so, and every window is reached by swiping and tapping its button — nothing slides under the tray | `tests/taskbar-mobile.spec.ts` | done |
| MB26 | On a desk the taskbar keeps a named button for every window and no arrows | `tests/taskbar-mobile.spec.ts` | done |
| MB27 | Find on a phone with the on-screen keyboard up keeps the line found in view above the keyboard; the message box, tabs and Find's options come back when the keyboard goes down | `tests/chat-mobile-find.spec.ts` | done |
| MB28 | A Retro Game's page tells a touch screen how to play with the on-screen pad, and a desk how to play with the keys | `tests/games-controls-mobile.spec.ts` | done |
| MB29 | Tour on a phone, the cold open: in a busy channel the people button opens the list of people, and Start ▸ Games offers the Retro Games and the Arcade | `tests/mobile-tour.spec.ts` | done |
| MB30 | Tour on a phone, signing up: a nickname and a password typed with the on-screen keyboard up, Register, and the desktop shows one window and the taskbar | `tests/mobile-tour.spec.ts` | done |
| MB31 | Tour on a phone, real IRC: the people grouped by rank, /join with the message box growing to two lines, /me, a coloured line from the toolbar, and the command list filtered as /jo is typed | `tests/mobile-tour.spec.ts` | done |
| MB32 | Tour on a phone, running a channel: Channel Central from the tab row, Moderated and Topic lock applied and shown in the topic bar, the access lists, and registration with ChanServ | `tests/mobile-tour.spec.ts` | done |
| MB33 | Tour on a phone, a bot: it greets someone who walks in, answers a dice roll and asks the first trivia question | `tests/mobile-tour.spec.ts` | done |
| MB34 | Tour on two phones, a private session: the invite's toast opens the private chat, both starting rooms keep Ready and Start on screen and the camera previewed after Ready, the call is live both ways, a file arrives complete, and Hex Pong is played with the pad on screen | `tests/mobile-tour.spec.ts` | done |
| MB35 | Tour on two phones, a group call: the device check, both on one grid, a raised hand on the raiser's picture for the other, and a heart sent | `tests/mobile-tour.spec.ts` | done |
| MB36 | Tour on a phone, a Space: the character creator, the map, a walk with the pad on screen, and a line said there floating over the speaker and landing in the channel | `tests/mobile-tour.spec.ts` | done |
| MB37 | Tour on a phone, the Arcade: Start ▸ Games ▸ Arcade ▸ a DOOM-engine game's sheet (DOOM, Freedoom 1 and 2, FreeDM, Chex Quest, HacX, REKKR), Play opens the game in a tab of its own with its touch pad, and the pad drives the game through its menus into a game of the player's own (not the title's demo) and in play | `tests/mobile-tour.spec.ts` | done |
| MB38 | Tour on a phone, the small things: a link preview, the URL Catcher, the Notify list seeing a friend come online, Find with the keyboard up keeping the match in view, and the Help window | `tests/mobile-tour.spec.ts` | done |
| MB39 | Tour on a phone, open source: Start ▸ Help holds GitHub, the MIT License and About, which opens and closes | `tests/mobile-tour.spec.ts` | done |
| MB40 | Tour on a phone, LibreQuake: Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ LibreQuake's sheet, Play opens it in a tab of its own with its touch pad, its data loads whole, and the pad's Enter picks Solo and New Game into a game of the player's own, where the disc walks and Fire fires | `tests/mobile-tour.spec.ts` | done |
| MB41 | Tour on a phone, Wolfenstein 3D: Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ Wolfenstein 3D's sheet, Play opens it in a tab of its own with its touch pad, ECWolf loads the shareware episode's data, the pad's Esc and Enter go from the title into Floor 1, where the disc walks and Fire fires | `tests/mobile-tour.spec.ts` | done |
| MB42 | Tour on a phone, Quake shareware: Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ Quake's sheet, Play opens it in a tab of its own with its touch pad, its shareware pak loads whole, the pad's Esc and Enter go from the title's demo into the start hall, where the disc walks and Fire fires | `tests/mobile-tour.spec.ts` | done |
| MB43 | Tour on a phone, the Quake II demo: Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ the Quake II demo's sheet, Play opens it in a tab of its own with its touch pad, the demo's pak loads whole, the pad's Esc and Enter go from the title's demo into Outer Base, where the disc walks and Fire fires | `tests/mobile-tour.spec.ts` | done |
| MB44 | Tour on a phone, Beneath a Steel Sky: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad (Esc, No, Menu, Action, Keys), its CD data loads whole, the pad's Esc skips the introduction, a tap on the picture walks Foster, and Action turns the next tap into a right click | `tests/mobile-tour.spec.ts` | done |
| MB45 | Tour on a phone, Drascula: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad (Esc, No, Menu, Action, Keys), the pad's Esc skips the introduction, Action then a tap opens and closes the verbs and inventory, a tap held on the floor walks John Hacker, Esc asks to quit and the pad's No stays, and Menu opens ScummVM's menu, whose Resume takes a tap | `tests/mobile-tour.spec.ts` | done |
| MB46 | Tour on a phone, Dreamweb: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad (Esc, No, Menu, Action, Keys), the pad's Esc skips the introduction into Eden's bedroom, a tap on the jeans names them, the disk icon leads to ScummVM's save list, and Keys opens the phone's keyboard, whose typing names the save | `tests/mobile-tour.spec.ts` | done |
| MB47 | Tour on a phone, Flight of the Amazon Queen: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad (Esc, No, Menu, Action, Keys), the pad's Esc skips the introduction into Joe's hotel room, a tap walks Joe, and Look at from the panel then a tap on the chest makes him say what he sees | `tests/mobile-tour.spec.ts` | done |
| MB48 | Tour on a phone, Lure of the Temptress: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad and Lure's own ▲ ▼, the pad's Esc skips the introduction into Diermot's cell, a tap walks him, Action then a tap opens a menu of actions, ▼ lights Status and a tap picks it, and the pad's Esc asks whether to quit and No stays | `tests/mobile-tour.spec.ts` | done |
| MB49 | Tour on a phone, Soltys: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad, the pad's Esc skips the opening credits into the chief's yard, a tap on the shed's door walks him to it, and Action then a tap opens it | `tests/mobile-tour.spec.ts` | done |

### SP - Virtual Spaces

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| SP1 | The door of a space is the character creator: pieces, each pictured on the character, colours and Surprise me change the preview, and entering wears exactly that character; one body is no tab | `tests/space-character-creator.spec.ts` | done |
| SP2 | A PM space mounts the End of Time scene with the character made at its door | `tests/space-end-of-time.spec.ts` | done |
| SP3 | The toggle enters and exits fullscreen on the space stage | `tests/space-fullscreen.spec.ts` | done |
| SP4 | Holding the virtual pad walks continuously, sliding off it onto the floor and lifting stops the walk, and the sword button attacks | `tests/space-virtual-pad.spec.ts` | done |
| SP5 | The creator's art is its catalog and its PNG pieces, each decodable, the catalog asked for at most once per screen, and no per-class sprite sheet ever | `tests/space-character-creator.spec.ts` | done |
| SP6 | A space is entered from the conversation and runs in a tab of its own | `tests/space-surface.spec.ts` | done |
| SP7 | A shared space link resolves to a card and then to the space itself | `tests/space-surface.spec.ts` | done |
| SP8 | Two people in the same space see each other | `tests/space-surface.spec.ts` | done |
| SP9 | Walking into an empty space writes its card into the conversation | `tests/space-surface.spec.ts` | done |
| SP10 | The creator opens on the character the nickname made last | `tests/space-surface.spec.ts` | done |
| SP11 | A line typed in a channel's space is said in the channel and pops up over the speaker for everyone in the space | `tests/space-talk.spec.ts` | done |
| SP12 | Enter puts the cursor in the space's say line, Esc gives the keyboard back to the map, and typing never walks | `tests/space-talk.spec.ts` | done |
| SP13 | A line typed in a private space goes to the other person's private chat | `tests/space-talk.spec.ts` | done |
| SP14 | Change character swaps the character inside a running space, for everyone, without leaving it | `tests/space-talk.spec.ts` | done |
| SP15 | Four sword hits knock a character out for everyone in the space, and a few seconds later they get back up on their own | `tests/space-gathering.spec.ts` | done |
| SP16 | A space's card in the channel shows the gathering live, counts the people in it, and becomes its record once everybody has left | `tests/space-gathering.spec.ts` | done |
| SP17 | E at the End of Time's gate asks before going: No stays on the island, Yes opens the channel's Construct with the same character, and its white gate leads back | `tests/space-construct.spec.ts` | done |
| SP18 | A piece placed from the Construct's palette is seen by everyone inside, can be dragged elsewhere and removed with a right-click, and the room is still built the next time it opens | `tests/space-construct.spec.ts` | done |
| SP19 | A chair placed in the Construct can be sat in with F | `tests/space-construct.spec.ts` | done |
| SP20 | On the touch pad, the hand button goes through the gate and sits down on a chair, as E and F do | `tests/space-construct.spec.ts` | done |
| SP21 | E switches a Construct lamp off and on and opens a door to walk through, and a second person inside sees both | `tests/space-construct-objects.spec.ts` | done |
| SP22 | E on a die rolls it: the face shows over the die and the roll is said in the channel's chat | `tests/space-construct-objects.spec.ts` | done |
| SP23 | Two teleporters placed in a Construct pair up, and E on one sends you to the other | `tests/space-construct-objects.spec.ts` | done |
| SP24 | Whoever put up a sign writes on it from its panel and the line floats over it; somebody else only reads it | `tests/space-construct-objects.spec.ts` | done |
| SP25 | A board shows the channel's topic, a screen the last picture posted, an arcade cabinet its games | `tests/space-construct-objects.spec.ts` | done |
| SP26 | Dragging across the floor from the Floor tab paints it, for everyone inside, and it is still painted the next time the room opens | `tests/space-construct-objects.spec.ts` | done |
| SP27 | A long table covers two tiles and turns with its footprint; chairs set around it are sat in, and a room of each theme (home, office, garden, gamer) is built from the palette's tabs | `tests/space-construct-library.spec.ts` | done |
| SP28 | The End of Time's own pieces — Morpheus, Neo, the old TV, the DeLorean, the Balrog — are placed in a Construct, animated and lit as on the island | `tests/space-construct-library.spec.ts` | done |
| SP29 | A sofa seats two people at once, one on each of its tiles | `tests/space-construct-library.spec.ts` | done |
| SP30 | On a phone, the space's screens — the character creator, the build palette, the pad, a piece's panel — wear the space's pixel-art kit and fit the screen | `tests/space-pixel-ui.spec.ts` | done |
| SP31 | A line said in Japanese or in Traditional Chinese is drawn over the speaker in the pixel font, that region's own glyphs fetched for it | `tests/space-pixel-ui.spec.ts` | done |
| SP32 | A character who takes a hit shows the kit's HP bar under its nameplate until it is whole again | `tests/space-pixel-ui.spec.ts` | done |
| SP33 | The Construct's pieces live in a Build menu; what is in hand shows on a card that turns, removes or drops it, so a touch screen can let go of a piece | `tests/space-pixel-ui.spec.ts` | done |
| SP34 | An arcade cabinet shelves its games as cartridges, each with its cover, under the cabinet's own icon | `tests/space-pixel-ui.spec.ts` | done |
| SP35 | The pad is held like a handheld (actions under the left thumb, the D-pad under the right) and the say bar carries the status on one line, on a desktop, a phone and a small phone in Russian | `tests/space-pixel-ui.spec.ts` | done |
| SP36 | A fair and a fantasy corner are built from their own tabs — tents, stalls, Leene's Bell, the Telepod, Nu, braziers and arches, some of them moving; the End of Time's lamppost and the Victorian lamp switch off, and the wingback chair is sat in | `tests/space-construct-library.spec.ts` | done |
| SP37 | The character made at the door is remembered for the nickname on reload, and another person in the channel sees it beside the nickname | `tests/space-character-creator.spec.ts` | done |
| SP38 | Q waves and Z starts and stops a dance, and the other person in the space sees both; a step ends the dance | `tests/space-emotes.spec.ts` | done |
| SP39 | On the on-screen pad, the hand button waves and the note button dances | `tests/space-emotes.spec.ts` | done |
| SP40 | The gate stands a few steps from where people arrive; the hand button stays dim until the gate is in reach, then lights up while the gate glows under a prompt | `tests/space-construct.spec.ts` | done |
| SP41 | The Office's wooden door stands south of where people arrive: it lights up in reach, asks before going, and opens a furnished room whose furniture cannot be picked up, where a piece can still be added, whose glass doors open with E, and whose own door leads back | `tests/space-office.spec.ts` | done |
| SP42 | The Game Room's neon door stands beside the Office's wooden door: it lights up in reach, asks before going, and opens a furnished room whose arcade cabinets each play one Retro Game of their own and list the rest, whose furniture cannot be picked up, where a piece can still be added, and whose own neon door leads back | `tests/space-game-room.spec.ts` | done |

### LC - Localization

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| LC1 | The sign-in window switches between English and pt-BR, at the address in that language, and persists the selection | `tests/i18n.spec.ts` | done |
| LC2 | A first visit uses pt-BR from Accept-Language | `tests/i18n.spec.ts` | done |
| LC3 | Switching to Japanese survives a reload | `tests/i18n.spec.ts` | done |
| LC4 | pt-BR is kept through registration into the chat shell | `tests/i18n.spec.ts` | done |
| LC5 | Language switches from the chat menu bar | `tests/i18n.spec.ts` | done |
| LC6 | A public page and the Start menu fit in the languages that run longest | `tests/i18n.spec.ts` | done |

### PW - Public Pages, Landing, And Showcase

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| PW1 | The home loads the desktop's small first-paint bundle, README.txt on the desk opens in place, and a desktop icon moves to another page without a page load | `tests/landing-public.spec.ts` | done |
| PW2 | On a phone a page shows its one window on its first tab, and another tab, or its button in the first tab's contents, brings another section to the screen, with no sideways scroll | `tests/landing-public.spec.ts` | done |
| PW3 | The Start menu reaches every page as windows of the desktop, and closing a page's last window hands the address back to the chat | `tests/landing-public.spec.ts` | done |
| PW4 | Help wears the phone chrome of a window with a menu bar; the sign-in window carries no menu bar | `tests/shell-chrome-parity.spec.ts` | done |
| PW5 | A rail button opens the shared drawer on its own section | `tests/shell-chrome-parity.spec.ts` | done |
| PW6 | A page of the site carries no menu bar of its own; Start ▸ Open the app is there and inert on the desktop | `tests/shell-chrome-parity.spec.ts` | done |
| PW7 | The showcase drives the page as a window and carries the layout across pages | `tests/showcase-desktop.spec.ts` | done |
| PW8 | Components are navigated through the Components window | `tests/showcase-desktop.spec.ts` | done |
| PW9 | The Start menu is the app's own, with the showcase's windows in it | `tests/showcase-desktop.spec.ts` | done |
| PW10 | Every menu row takes the same highlight | `tests/showcase-desktop.spec.ts` | done |
| PW11 | The nested demo desktop runs beside the shell's own | `tests/showcase-desktop.spec.ts` | done |
| PW12 | With JavaScript disabled the page still reads and links like a document, keeping its canonical URL | `tests/showcase-desktop.spec.ts` | done |
| PW13 | Windows on each landing page are sized by their content (one case per public page) | `tests/desktop-window-sizing.spec.ts` | done |
| PW14 | The showcase component window is sized by its content | `tests/desktop-window-sizing.spec.ts` | done |
| PW15 | From the visitor's bar under the chat, Create an account opens the sign-in window over the chat without a page load, and registering lands in the chat | `tests/sign-in-window.spec.ts` | done |
| PW16 | A page of the site keeps the chat's LiveSocket off for a crawler, which never acts; a reader's starts on the first interaction | `tests/sign-in-window.spec.ts` | done |
| PW17 | A remembered terminal signs back in with one click from the sign-in window | `tests/sign-in-window.spec.ts` | done |
| PW18 | The sign-in window opens fully on screen at every desktop size | `tests/sign-in-window.spec.ts` | done |
| PW19 | The public pages declare an installable web app: a linked manifest whose icons and service worker are actually served | `tests/landing-public.spec.ts` | done |
| PW22 | The public games catalogue leads from a game's page, through the sign-in window over the same desktop, into the game | `tests/games-catalog.spec.ts` | done |
| PW23 | The mIRC commands guide answers a mIRC habit row by row, and its links lead into the matching help topic and the other guides | `tests/irc-guides.spec.ts` | done |
| PW24 | Without an account a channel's address (/c/<name>) opens read-only: a visitor watches it live under a Guest name, members see them under Visitors, and any action opens the sign-in window at /connect | `tests/chat-public-visitor.spec.ts` | done |
| PW25 | A visitor who registers from the chat's Connect window comes back to the channel they were watching, now as a member | `tests/chat-public-visitor.spec.ts` | done |
| PW26 | No link leaves a visitor's chat: a message URL (plain, Ctrl or middle click) and a game in the desktop Games folder open the Connect window naming the feature, and no tab opens | `tests/chat-public-visitor.spec.ts` | done |
| PW27 | A game, the arcade or a call opened by address without an account lands in the chat with the Connect window naming it, and registering there returns to that address | `tests/chat-public-visitor.spec.ts` | done |
| PW28 | The desktop is the home: a visitor at / gets the live #lobby in front with an icon per page on the desk; a page opens as one window over the chat, a tab per section, and closing it goes back to the chat | `tests/desktop-home.spec.ts` | done |
| PW29 | A visitor arriving at / is greeted in #lobby by the system, for their eyes only: their guest name, how to move between channels, what an account opens (Space, Group Call, P2P, Arcade) and where to create one — on a desktop and on a phone | `tests/chat-public-visitor.spec.ts` | done |
| PW30 | A visitor reads on arrival what a member reads: the server's message of the day in the Status window and a channel's own welcome (/setwelcome) when they open it | `tests/chat-public-visitor.spec.ts` | done |
| PW31 | Every step of the sign-in window — nickname, a wrong nickname, registration with Remember this terminal, password, remembered nicknames — fits a 1280x720 desktop and a phone without scrolling or spilling sideways, a visitor's reason included; How sessions work and each thing an account opens open their help topic in a new tab, leaving the window where it was | `tests/sign-in-window-fit.spec.ts` | done |
| PW32 | A trusted terminal set to Auto-login is signed in by the first page it opens after the browser restarts, with no sign-in window or form in between; Log out keeps it out until the browser closes; Log in beside a remembered nickname works before the chat's socket has joined — on a desktop and on a phone | `tests/trusted-terminal-return.spec.ts` | done |
| PW33 | The public Spaces page shows the world in real pictures — the island, the Construct, the Game Room, the Office and the character creator — on a desktop and a phone, and its way in takes a visitor through creating an account straight into the #lobby Space, put in the channel on arrival | `tests/spaces-page.spec.ts` | done |
| PW34 | A member's way in on the Spaces page opens the #lobby Space in a tab of its own, and the features window and the home page lead to the Spaces page | `tests/spaces-page.spec.ts` | done |
| PW40 | /paint, /ascii-art, /radio, /dos, /reactos, /kolibrios, /riscos, /atarist, /dsl and /pdp11 show the program in real pictures, with its own title and share card | `tests/accessory-pages.spec.ts` | done |
| PW41 | A visitor's Open Hex Paint asks for an account; a member's opens Hex Paint on the desktop | `tests/accessory-pages.spec.ts` | done |
| PW42 | /dos, /reactos, /kolibrios, /riscos, /atarist, /dsl and /pdp11 fit a phone: the heading, Open button and pictures in view, with no sideways scroll | `tests/accessory-pages.spec.ts` | done |
| PW43 | A PC's page (/dos, /reactos, /kolibrios, /riscos, /atarist, /dsl, /pdp11) is one window in front of the chat, the PC's own: its tabs and program sheets for anyone, a category's picture at the top of its tab, the PC's help topics in First steps; a visitor's Open the PC opens the sign-in window in the same tab, naming the PC; a member's opens the PC in a tab of its own | `tests/accessory-pages.spec.ts` | done |
| PW44 | /games is one window with a tab per list (intro, Arcade, Retro Games); an Arcade game's or a Retro Game's page is one window whose last tab, More games, links the games beside it; on a phone too | `tests/games-catalog.spec.ts` | done |
| PW45 | The privacy policy is one window of the desktop, every tab readable on a computer and on a phone with no sideways scroll | `tests/landing-public.spec.ts` | done |
| PW46 | /paint, /ascii-art and /radio are one window in front of the chat, the program's sheet: what it is, what else it does and its help, a tab each, on a desktop and a phone, with no sideways scroll | `tests/accessory-pages.spec.ts` | done |
| PW47 | /install explains running your own server: one window with a tab per part (why, requirements with the stack diagram, the four steps with their diagram and commands, settings, updates and backups, other ways to run it, troubleshooting), every tab readable on a computer and on a phone with no sideways scroll | `tests/install-page.spec.ts` | done |

### AC - Accessories: Hex Paint, ASCII Art And Hex Radio

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| AC1 | Hex Paint opens from Start > Accessories, a drag draws a line, Ctrl+Z takes it back | `tests/accessories.spec.ts` | done |
| AC2 | A drawing posted from Hex Paint reaches another member of the channel as a picture with its line of text | `tests/accessories.spec.ts` | done |
| AC3 | ASCII Art turns a word into a banner and posts it as one block that another member sees whole, with no flood ignore | `tests/accessories.spec.ts` | done |
| AC4 | Hex Paint's File > Open in ASCII Art opens ASCII Art on the drawing | `tests/accessories.spec.ts` | done |
| AC5 | A visitor who picks Start > Accessories > Hex Paint is asked to register | `tests/accessories.spec.ts` | done |
| AC6 | Both windows fit a phone, their menus on the rail | `tests/accessories.spec.ts` | done |
| AC7 | Hex Radio opens from Start > Accessories on the most played stations; Play and Next walk the list; a genre from the footer menu and a search list theirs | `tests/hex-radio.spec.ts` | done |
| AC8 | A station that shares its sound plays with the live spectrum; one that does not still plays, with the SIM lamp lit and the equalizer saying it cannot change it; the equalizer switches off and on | `tests/hex-radio.spec.ts` | done |
| AC9 | A starred station is kept in the browser and listed under Favorites after the window is opened again; closing the window stops the music | `tests/hex-radio.spec.ts` | done |
| AC10 | Hex Radio fits a phone, the transport and the stations in view | `tests/hex-radio.spec.ts` | done |
| AC11 | Hex Paint's whole toolbox: a right-click on the palette picks the second colour and the right button paints it, Mirror paints both halves, Fill floods a shape, Pick colour takes a pixel's colour, Redo brings an undone stroke back, View zooms and hides the grid, File > New 64 starts a bigger drawing, File > Save as PNG downloads the picture, and the drawing is still there after the page is reloaded | `tests/accessories.spec.ts` | done |
| AC12 | Hex Paint by touch on a phone: a finger dragged across the grid draws a stroke, Mirror paints it on both halves, and a tap with Fill floods a shape | `tests/accessories.spec.ts` | done |
| AC13 | ASCII Art's banner: Solid blocks, Hash marks and With a shadow draw the letters differently; One colour, On a background, Rainbow and Two tones colour them, the letters in the colour clicked and the background in the one right-clicked; a long text wraps onto another banner; Edit > Copy puts the art on the clipboard with its colour codes | `tests/accessories.spec.ts` | done |
| AC14 | ASCII Art's picture tab: a picture chosen from the computer is drawn in colour blocks or in characters alone, as wide as the Width slider says, and posted as one block another member sees | `tests/accessories.spec.ts` | done |
| AC15 | ASCII Art on a phone: a word typed, Rainbow chosen by touch, File on the window's rail opens Post to channel, and the banner reaches the channel as one block, cut at the screen's edge with no scroll bars | `tests/accessories.spec.ts` | done |
| AC16 | Hex Radio's knobs: the volume slider sets the volume and keeps it, the speaker and M mute the sound without stopping the station, a click on the display turns the bars into the oscilloscope and back, FLAT puts every slider of the equalizer back in the middle, and a minimized window keeps playing | `tests/hex-radio.spec.ts` | done |
| AC17 | The DOS Prompt opens from Start > Accessories, from /dos, from the Accessories folder on the desktop and from a link (?open=dos), with the PC's screen and Open the PC in view | `tests/dos.spec.ts` | done |
| AC20 | Open the PC opens the PC on the static host in a tab of its own (through /play/dos); the PC never runs in the chat's page | `tests/dos.spec.ts` | done |
| AC21 | A visitor who picks Start > Accessories > DOS Prompt is asked to register | `tests/dos.spec.ts` | done |
| AC22 | On a phone the DOS Prompt's window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=dos) leaves it in front of the chat | `tests/dos.spec.ts` | done |
| AC23 | The DOS Prompt explains itself in tabs (FreeDOS, How it works, First steps) and lists the programs by category as cards; a card opens the program's sheet in the same tab (command, keys, how to leave it) and Back returns to the cards; the same on a phone, the tabs in rows | `tests/dos.spec.ts` | done |
| AC24 | ReactOS opens from Start > Accessories, from /reactos, from the Accessories folder on the desktop and from a link (?open=reactos), with the PC's desktop and Open the PC in view | `tests/reactos.spec.ts` | done |
| AC25 | Open the PC opens the ReactOS PC on the static host in a tab of its own (through /play/reactos); the PC never runs in the chat's page | `tests/reactos.spec.ts` | done |
| AC26 | A visitor who picks Start > Accessories > ReactOS is asked to register | `tests/reactos.spec.ts` | done |
| AC27 | On a phone the ReactOS window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=reactos) leaves it in front of the chat | `tests/reactos.spec.ts` | done |
| AC28 | ReactOS explains itself in tabs (ReactOS, How it works, First steps) and lists its programs by category as cards with pictures; a card opens the program's sheet in the same tab (where it is in the Start menu, its Run command, how to close it) and Back returns to the cards; the same on a phone | `tests/reactos.spec.ts` | done |
| AC29 | KolibriOS opens from Start > Accessories, from /kolibrios, from the Accessories folder on the desktop and from a link (?open=kolibrios), with the PC's desktop and Open the PC in view | `tests/kolibrios.spec.ts` | done |
| AC30 | Open the PC opens the KolibriOS PC on the static host in a tab of its own (through /play/kolibrios); the PC never runs in the chat's page | `tests/kolibrios.spec.ts` | done |
| AC31 | A visitor who picks Start > Accessories > KolibriOS is asked to register | `tests/kolibrios.spec.ts` | done |
| AC32 | On a phone the KolibriOS window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=kolibrios) leaves it in front of the chat | `tests/kolibrios.spec.ts` | done |
| AC33 | KolibriOS explains itself in tabs (KolibriOS, How it works, First steps) and lists its programs by category (Games, Demos, Accessories, System) as cards with pictures; a card opens the program's sheet in the same tab (where it is in the menu, its RUN path, how to close it) and Back returns to the cards; the same on a phone | `tests/kolibrios.spec.ts` | done |
| AC34 | RISC OS opens from Start > Accessories, from /riscos, from the Accessories folder on the desktop and from a link (?open=riscos), with the PC's desktop and Open the PC in view | `tests/riscos.spec.ts` | done |
| AC35 | Open the PC opens the RISC OS PC on the static host in a tab of its own (through /play/riscos); the PC never runs in the chat's page | `tests/riscos.spec.ts` | done |
| AC36 | A visitor who picks Start > Accessories > RISC OS is asked to register | `tests/riscos.spec.ts` | done |
| AC37 | On a phone the RISC OS window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=riscos) leaves it in front of the chat | `tests/riscos.spec.ts` | done |
| AC38 | RISC OS explains itself in tabs (RISC OS, How it works, First steps) and lists its programs by category (Games, Accessories, System) as cards with pictures; a card opens the program's sheet in the same tab (where it is from the icon bar, its command line, how to close it) and Back returns to the cards; the same on a phone | `tests/riscos.spec.ts` | done |
| AC39 | Atari ST opens from Start > Accessories, from /atarist, from the Accessories folder on the desktop and from a link (?open=atarist), with the PC's desktop and Open the PC in view | `tests/atarist.spec.ts` | done |
| AC40 | Open the PC opens the Atari ST PC on the static host in a tab of its own (through /play/atarist); the PC never runs in the chat's page | `tests/atarist.spec.ts` | done |
| AC41 | A visitor who picks Start > Accessories > Atari ST is asked to register | `tests/atarist.spec.ts` | done |
| AC42 | On a phone the Atari ST window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=atarist) leaves it in front of the chat | `tests/atarist.spec.ts` | done |
| AC43 | Atari ST explains itself in tabs (Atari ST, How it works, First steps) and lists its programs by category (Games, Demos, System) as cards with pictures; a card opens the program's sheet in the same tab (which disk to pick, its keys, how to leave it) and Back returns to the cards; the same on a phone | `tests/atarist.spec.ts` | done |
| AC44 | Damn Small Linux opens from Start > Accessories, from /dsl, from the Accessories folder on the desktop and from a link (?open=dsl), with the PC's desktop and Open the PC in view | `tests/dsl.spec.ts` | done |
| AC45 | Open the PC opens the Damn Small Linux PC on the static host in a tab of its own (through /play/dsl); the PC never runs in the chat's page | `tests/dsl.spec.ts` | done |
| AC46 | A visitor who picks Start > Accessories > Damn Small Linux is asked to register | `tests/dsl.spec.ts` | done |
| AC47 | On a phone the Damn Small Linux window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=dsl) leaves it in front of the chat | `tests/dsl.spec.ts` | done |
| AC48 | Damn Small Linux explains itself in tabs (DSL, How it works, First steps) and lists its programs by category (Games, Programs, System) as cards with pictures; a card opens the program's sheet in the same tab (where it is in the menu, its keys, how to close it) and Back returns to the cards; the same on a phone | `tests/dsl.spec.ts` | done |
| AC49 | PDP-11 opens from Start > Accessories, from /pdp11, from the Accessories folder on the desktop and from a link (?open=pdp11), with the PC's desktop and Open the PC in view | `tests/pdp11.spec.ts` | done |
| AC50 | Open the PC opens the PDP-11 PC on the static host in a tab of its own (through /play/pdp11); the PC never runs in the chat's page | `tests/pdp11.spec.ts` | done |
| AC51 | A visitor who picks Start > Accessories > PDP-11 is asked to register | `tests/pdp11.spec.ts` | done |
| AC52 | On a phone the PDP-11 window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=pdp11) leaves it in front of the chat | `tests/pdp11.spec.ts` | done |
| AC53 | PDP-11 explains itself in tabs (PDP-11, How it works, First steps) and lists its programs by category (Games, Tools) as cards with pictures; a card opens the program's sheet in the same tab (which system, its command, how to stop it) and Back returns to the cards; the same on a phone | `tests/pdp11.spec.ts` | done |
| AC54 | The DOS Prompt's PC boots to its banner (MENU, GAMES, GEM, HELP, README) and the C:\> prompt; DIR /W lists C:'s folders, CD \GAMES enters the games' folder and DIR /W lists one folder per game, CD \ comes back; TYPE README.TXT prints the PC's own guide | `tests/dos-pc.spec.ts` | done |
| AC55 | HELP opens FreeDOS's help on the PC and Alt+X brings back the prompt; GAMES lists every game with the command that starts it, a screen at a time, and Q leaves it for a clean prompt | `tests/dos-pc.spec.ts` | done |
| AC56 | A game started by its command at the prompt (KEEN1) runs in a graphics mode, and its own way out (Esc, then Y) brings back the text prompt | `tests/dos-pc.spec.ts` | done |
| AC57 | MENU opens the Program Manager with one menu per category of the catalogue (Action games, Adventures, Desktops, Editors, Programming, Puzzles, Tools); a click on a category's name opens it, a click on a program's name and Enter start it (DOS Shell) and its own way out returns to the menu; Alt+Q leaves for the prompt | `tests/dos-pc.spec.ts` | done |
| AC58 | On a phone, a tap on the PC's screen opens its keyboard (the page's own phone field takes the focus), and a command typed on it runs: GAMES lists the games and KEEN1 starts Commander Keen | `tests/dos-pc.spec.ts` | done |
| AC59 | OpenGEM on the DOS Prompt's PC: GEM draws its desktop (drives and wastebasket); after a first click, a double-click on the C drive opens its window, the full box fills the screen, a double-click on README.TXT opens it in the viewer, the close box shuts it, and Ctrl+Q (File, Quit) brings back the prompt | `tests/dos-desktops.spec.ts` | done |
| AC60 | DOS Shell on the PC: its tree and file list; a click on a folder and Enter open it (GAMES, then ZORK and its files); Alt then Enter opens the File menu (Exit, Ctrl+Q); Ctrl+Q brings back the prompt, in the last folder it opened | `tests/dos-desktops.spec.ts` | done |
| AC61 | FreeDOS TUI on the PC: a click on Internal Applications opens its menu (File Manager, Run); Enter opens the File Manager on C:; F6 gives it the keys and G opens its Go menu; F6 hands them back, and E then Enter quit to the prompt | `tests/dos-desktops.spec.ts` | done |
| AC62 | Program Manager Eternity on the PC: MENU opens it; a click on the Eternal Menu lists its own items (the screen saver previews); Alt+F and a word search every menu (chess finds Puzzles, with GNU Chess); Alt+Q leaves for the prompt | `tests/dos-desktops.spec.ts` | done |
| AC63 | On a phone, the desktops by its own keyboard: FDTUI typed after a tap on the PC's screen; I opens Internal Applications, Enter the File Manager, E then Enter quit to the prompt; GEM then draws OpenGEM's desktop | `tests/dos-desktops.spec.ts` | done |
| AC64 | Doszip Commander on the DOS Prompt's PC: DZ opens its two panels and function-key bar; arrows and Enter open a folder in the left panel, Tab moves to the right one; Alt+X and Enter bring back the prompt | `tests/dos-tools.spec.ts` | done |
| AC65 | GrafX2 on the PC: its picture and tool bar after the title; a click on the palette picks a colour and a drag draws freehand; Q asks Stay, Save & quit or Discard, and D discards and brings back the prompt | `tests/dos-tools.spec.ts` | done |
| AC66 | IMGEDIT on the PC opens its editor in a graphics mode and Alt+X brings back the prompt | `tests/dos-tools.spec.ts` | done |
| AC67 | The hex tools on the PC: BIEW on KERNEL.SYS accepts its first setup with Enter, F2 lists its view modes and Hexadecimal shows the bytes, F10 quits; uHex shows hex and text, Tab moves between them, Esc quits | `tests/dos-tools.spec.ts` | done |
| AC68 | FoxCalc on the PC: typed 1234*5678 and Enter show 7,006,652; Esc brings back the prompt | `tests/dos-tools.spec.ts` | done |
| AC69 | FoxType on the PC shows README.TXT a page at a time: Space turns to page 2, Esc brings back the prompt | `tests/dos-tools.spec.ts` | done |
| AC70 | MySysInf on the PC prints the PC's facts beside a logo: FreeDOS's kernel, its DOS version, its disks and 64 MB of memory | `tests/dos-tools.spec.ts` | done |
| AC71 | On a phone, the tools by its own keyboard: MYSYSINF typed after a tap on the PC's screen prints the report; FOXCALC opens the calculator and 22/7 then Enter show 3.1428571428571428571428571428 | `tests/dos-tools.spec.ts` | done |
| AC72 | FreeDOS Edit on the DOS Prompt's PC: EDIT NOTE.TXT opens the file, typed text goes in, Alt+X asks to save and Enter (Yes) saves and leaves; TYPE NOTE.TXT prints what was written | `tests/dos-editors.spec.ts` | done |
| AC73 | MSEdit on the PC: typed text goes in; Alt then Enter opens its File menu, and X leaves without asking | `tests/dos-editors.spec.ts` | done |
| AC74 | Blocek on the PC: from its folder, BLOCEK opens in a graphics mode; F1 makes a new file and typed text is drawn; Esc asks Really quit? and Y leaves | `tests/dos-editors.spec.ts` | done |
| AC75 | Pico on the PC: typed text goes in and its keys are listed at the bottom; Ctrl+X asks to save the modified buffer and N leaves | `tests/dos-editors.spec.ts` | done |
| AC76 | MinEd on the PC: typed text goes straight in; Esc then Q asks to save the modified text and N leaves | `tests/dos-editors.spec.ts` | done |
| AC77 | e3 on the PC: from its folder, E3 shows its keys and asks for a file name; NOTE.TXT opens it, typed text goes in; Ctrl+K Q asks SAVE? and N leaves | `tests/dos-editors.spec.ts` | done |
| AC78 | FED on the PC: from its folder, FED opens a new file, typed text goes in; Ctrl+Q asks to abandon the changes and Y leaves | `tests/dos-editors.spec.ts` | done |
| AC79 | OSPEDIT on the PC: OSPEDIT NOTE.TXT opens a window, typed text goes in; Alt+X asks to save the changed file and N leaves | `tests/dos-editors.spec.ts` | done |
| AC80 | On a phone, writing by its own keyboard: EDIT NOTE.TXT typed after a tap on the PC's screen opens the file and typed words go in; on a fresh PC, PICO opens and typed words go in | `tests/dos-editors.spec.ts` | done |
| AC81 | Vim on the PC: VIM NOTE.TXT opens the file; i starts Insert mode and typed text goes in; Esc, then :q! and Enter leave without saving | `tests/dos-editors.spec.ts` | done |
| AC82 | Elvis on the PC: from its folder, ELVIS opens; i inserts typed text; Esc, then :q! and Enter leave | `tests/dos-editors.spec.ts` | done |
| AC83 | Freemacs on the PC: from its folder, the first EMACS offers to build its .ED files, Y builds them and any key leaves; EMACS again opens the *scratch* buffer and typed text goes in; Ctrl+X Ctrl+C leaves | `tests/dos-editors.spec.ts` | done |
| AC84 | TDE on the PC: TDER NOTE.TXT opens the file, typed text goes in; F3 asks to abandon the changes and Y leaves | `tests/dos-editors.spec.ts` | done |
| AC85 | SETEDIT on the PC: SETEDIT NOTE.TXT opens after its About box and Tip of the day (Enter each); typed text goes in; Alt+X asks to save and N leaves | `tests/dos-editors.spec.ts` | done |
| AC86 | MBEDIT on the PC: from its folder, MBEDIT NOTE.TXT opens in command mode; I inserts typed text, Esc returns; Q then A asks to abort and Y leaves | `tests/dos-editors.spec.ts` | done |
| AC87 | On a phone, Vim by its own keyboard: VIM typed after a tap on the PC's screen opens it, i starts Insert mode and typed words go in | `tests/dos-editors.spec.ts` | done |
| AC88 | A real keyboard types into Vim one letter per key: the browser's key events, not scancodes, reach the PC a byte at a time, so a program reading the keyboard port itself takes no key twice | `tests/dos-editors.spec.ts` | done |
| AC89 | GW-BASIC on the DOS Prompt's PC: GWBASIC shows Ok; 10 PRINT and RUN print the line; SCREEN 1 and CIRCLE draw in a graphics mode; SYSTEM leaves for the prompt | `tests/dos-programming.spec.ts` | done |
| AC90 | Bywater BASIC on the PC: three numbered lines make a FOR loop, RUN prints 1 to 5, SYSTEM leaves | `tests/dos-programming.spec.ts` | done |
| AC91 | FreeBASIC on the PC: a one-line HELLO.BAS written with ECHO, FBC HELLO.BAS compiles it, HELLO runs it and prints its line | `tests/dos-programming.spec.ts` | done |
| AC92 | Berkeley Logo on the PC: LOGO shows its ? prompt; REPEAT 36 [RT 10 REPEAT 4 [FD 90 RT 90]] draws in a graphics mode; BYE leaves | `tests/dos-programming.spec.ts` | done |
| AC93 | Lua on the PC: LUA's prompt runs print(...) and shows 2 + 3 as 5; os.exit() leaves | `tests/dos-programming.spec.ts` | done |
| AC94 | Euphoria on the PC: a one-line HELLO.EX written with ECHO runs with EX HELLO.EX and prints its line | `tests/dos-programming.spec.ts` | done |
| AC95 | Regina REXX on the PC: a one-line HELLO.REX written with ECHO runs with REXX HELLO.REX and prints its line | `tests/dos-programming.spec.ts` | done |
| AC96 | On a phone, Logo by its own keyboard: LOGO typed after a tap on the PC's screen, then repeat 36 [rt 10 repeat 4 [fd 90 rt 90]] draws the flower in a graphics mode | `tests/dos-programming.spec.ts` | done |
| AC97 | GCC (DJGPP) on the PC: a one-line hello.c written with ECHO, GCC -o hello.exe hello.c compiles it as C (small letters: a capital .C is C++ to GCC), hello prints its line | `tests/dos-programming.spec.ts` | done |
| AC98 | Free Pascal on the PC: a one-line HELLO.PAS written with ECHO, FPC HELLO.PAS compiles it, HELLO prints its line | `tests/dos-programming.spec.ts` | done |
| AC99 | The Free Pascal IDE on the PC: FP HELLO.PAS shows the program in its editor; Ctrl+F9 compiles and runs it; Alt+F5 shows its line on the program's screen; Alt+X leaves | `tests/dos-programming.spec.ts` | done |
| AC100 | RHIDE on the PC: RHIDE hello.c shows the program in its editor; F9 compiles and links it; Ctrl+F9 runs it, then a box shows the exit code; Enter closes it; Alt+F5 shows the program's line; Alt+X leaves | `tests/dos-programming.spec.ts` | done |
| AC101 | Bruce's C Compiler on the PC: a one-line hello.c, BCC -Md -o hello.com hello.c makes a .COM program, hello prints its line | `tests/dos-programming.spec.ts` | done |
| AC102 | NASM on the PC: a seven-line HELLO.ASM written with ECHO, NASM -f bin -o HELLO.COM HELLO.ASM assembles it, HELLO prints its line | `tests/dos-programming.spec.ts` | done |
| AC103 | The flat assembler on the PC: the same seven lines, FASM HELLO.ASM HELLO.COM, HELLO prints its line | `tests/dos-programming.spec.ts` | done |
| AC104 | JWasm on the PC: a MASM-style HELLO.ASM, JWASM -bin -FoHELLO.COM HELLO.ASM, HELLO prints its line | `tests/dos-programming.spec.ts` | done |
| AC105 | TinyASM on the PC: NASM-style lines with 0x numbers and text in double quotes, TINYASM -f bin HELLO.ASM -o HELLO.COM, HELLO prints its line | `tests/dos-programming.spec.ts` | done |
| AC106 | TinyASM's TEST folder: INVADERS.ASM and PILLMAN.ASM assembled with -dcom_file=1 into .COM programs that start their games in a graphics mode | `tests/dos-programming.spec.ts` | done |
| AC107 | SQLite on the PC: SQLITE3's prompt; CREATE TABLE, INSERT of two rows, SELECT lists them; .quit leaves | `tests/dos-programming.spec.ts` | done |
| AC108 | On a phone, TinyASM by its own keyboard: cd to the TEST folder, tinyasm assembles invaders.asm into a .COM, inv starts the game in a graphics mode | `tests/dos-programming.spec.ts` | done |
| AC109 | Zork I on the DOS Prompt's PC: ZORK1 starts west of the white house; open mailbox and read leaflet print the leaflet; north, east, through the window, the rug moved and the trap door opened, down without a light warns of a grue; Zork II and III start too | `tests/dos-adventures.spec.ts` | done |
| AC110 | Beyond the Titanic on the PC: TITANIC, Y for colour, 1 for one drive and two keys reach the deck; L, I and EX answer; within a few moves the ship strikes the iceberg; DIAGNOSE reports your condition | `tests/dos-adventures.spec.ts` | done |
| AC111 | Supernova on the PC: NOVA, C for colour, two keys and a code name reach the game; I lists a rusty key; CLUE answers that a clue costs points | `tests/dos-adventures.spec.ts` | done |
| AC112 | The Mistral Report on the PC: MISTRAL, 4 for no sound, the main menu; Agent log in shows the turn's cities; Investigate opens the 3D view of a hideout, and the arrow keys walk and turn in it | `tests/dos-adventures.spec.ts` | done |
| AC113 | IVAN on the PC: IVAN's menu, 1 starts a game, a hero's name and the story's pages lead to New Attnam, drawn in graphics; the arrow keys walk the hero | `tests/dos-adventures.spec.ts` | done |
| AC114 | On a phone, Zork by its own keyboard: zork1 typed after a tap on the PC's screen, open mailbox and read leaflet answered with the leaflet | `tests/dos-adventures.spec.ts` | done |
| AC115 | Eliza on the DOS Prompt's PC: ELIZA greets as a therapist; I feel, I want, why and dream each get an answer that turns the sentence back; QUIT leaves for the prompt | `tests/dos-classics.spec.ts` | done |
| AC116 | ZZT on the PC: K for the keyboard, C for colour, Esc closes the About box, P plays the Town of ZZT; the arrow keys walk the smiley face over the board | `tests/dos-classics.spec.ts` | done |
| AC117 | Super ZZT on the PC: K, C and P start Monster Zoo; Enter turns the story's pages; the arrow keys walk the board | `tests/dos-classics.spec.ts` | done |
| AC118 | Lure of the Temptress on the PC: LURE plays Revolution's opening story in graphics; Esc skips it to Diermot's cell, and a click walks him across it | `tests/dos-classics.spec.ts` | done |
| AC119 | On a phone, Eliza by its own keyboard: eliza typed after a tap on the PC's screen, then a sentence about how you feel, and Eliza answers it | `tests/dos-classics.spec.ts` | done |
| AC120 | NetHack on the DOS Prompt's PC: NETHACK asks a name, y lets the game pick a character and y accepts it, Enter passes each --More-- of the story; the first level is drawn with @ for you and a status line; the arrow keys and the digits walk (the number pad is on) | `tests/dos-roguelikes.spec.ts` | done |
| AC121 | Umoria on the PC: MORIA, Esc past the news, a for Human, m, a for Warrior, Esc to accept, a name; the town level with its numbered shops; h j k l and the arrow keys walk (the digits start a repeat count) | `tests/dos-roguelikes.spec.ts` | done |
| AC122 | Linley's Dungeon Crawl on the PC: LINCRAWL, a name, a for Human, a for Fighter, a for a short sword; Welcome, the first level drawn with @; j walks down | `tests/dos-roguelikes.spec.ts` | done |
| AC123 | Dungeons of Noudar 3D on the PC: NOUDAR, 4 for no sound, Enter past the title and the story; the citadel in a 3D view, and the arrow keys walk and turn | `tests/dos-roguelikes.spec.ts` | done |
| AC124 | On a phone, NetHack by its own keyboard: nethack, a name, y and y typed after a tap on the PC's screen; the first level, walked with the digits | `tests/dos-roguelikes.spec.ts` | done |
| AC125 | Commander Keen 1 on the DOS Prompt's PC: KEEN1, Enter held past the title and the menu's New Game; the map of Mars, and a held arrow walks Keen | `tests/dos-shareware.spec.ts` | done |
| AC126 | Commander Keen 4 on the PC: KEEN4, Enter and Space held past the title, New Game, Begin Normal Game; the Shadowlands map, and a held arrow walks Keen | `tests/dos-shareware.spec.ts` | done |
| AC127 | Kingdom of Kroz on the PC: KINGDOM, C for colour, N twice, Space past the story; the first level drawn in text, and the arrow keys walk | `tests/dos-shareware.spec.ts` | done |
| AC128 | Cosmo's Cosmic Adventure on the PC: COSMO, Enter, B for a new game, Enter past the story; the first level, and a held arrow walks Cosmo | `tests/dos-shareware.spec.ts` | done |
| AC129 | Crystal Caves on the PC: CRYSTAL, Enter, B for a new game, Enter past the ship's log; the first cave, and a held arrow walks Mylo | `tests/dos-shareware.spec.ts` | done |
| AC130 | Secret Agent on the PC: SECRETAG, Enter, B for a new game, Enter; the island map, and a held arrow walks the agent | `tests/dos-shareware.spec.ts` | done |
| AC131 | Duke Nukem II on the PC: DUKE2, Enter held past the title, Start a New Game, the first episode and a skill; the first level, and a held arrow walks Duke | `tests/dos-shareware.spec.ts` | done |
| AC132 | Hocus Pocus on the PC: HOCUS, the setup's Save and Exit, Enter held past the title, a new game, the first episode and a skill; the first level, and a held arrow walks Hocus | `tests/dos-shareware.spec.ts` | done |
| AC133 | Major Stryker on the PC: STRYKER, Enter held past the title, Begin New Game, the Lava Planet and a skill; the first stage scrolls, and a held arrow flies the ship | `tests/dos-shareware.spec.ts` | done |
| AC134 | On a phone, Kroz by its own keyboard: kingdom, c, n, n and spaces typed after a tap on the PC's screen reach the first level; I, J, K and M walk the smiley face up, left, right and down | `tests/dos-shareware.spec.ts` | done |
| AC135 | Sopwith on the DOS Prompt's PC: SOPWITH, S for one player, N for novice; X held speeds the plane down the runway and a comma held pulls its nose up into the sky | `tests/dos-action.spec.ts` | done |
| AC136 | Ken's Labyrinth on the PC: KENLAB, Enter past the introduction and into the first episode; the 3D maze, and a held arrow walks and turns | `tests/dos-action.spec.ts` | done |
| AC137 | Empong on the PC: EMPONG, Enter on Play vs CPU; the ball in play, and a held arrow moves the paddle | `tests/dos-action.spec.ts` | done |
| AC138 | Smiley on the PC: SMILEY, Space launches the smiley; a held arrow moves the paddle | `tests/dos-action.spec.ts` | done |
| AC139 | Zmiy on the PC: ZMIY starts the snake; the arrow keys turn it | `tests/dos-action.spec.ts` | done |
| AC140 | On a phone, Sopwith by its own keyboard: sopwith, s and n typed after a tap on the PC's screen; eight taps of x, a comma and a slash fly the plane off the runway and level it | `tests/dos-action.spec.ts` | done |
| AC141 | GNU Chess on the DOS Prompt's PC: GNUCHESS, level 1; e2e4 is played on the text board and the computer answers with its move; hint suggests one | `tests/dos-puzzles.spec.ts` | done |
| AC142 | Four in a Row on the PC: ROW4, 1 to play the computer; 4 drops an X into column 4 and the computer answers with an O | `tests/dos-puzzles.spec.ts` | done |
| AC143 | Senet on the PC: SENET's board of three rows and its throwing sticks; Space moves the selected piece | `tests/dos-puzzles.spec.ts` | done |
| AC144 | Vitetris on the PC: VITETRIS, Enter through the menu into a game; a piece falls, the arrows move and turn it, Space drops it | `tests/dos-puzzles.spec.ts` | done |
| AC146 | SaysWho on the PC: SAYSWHO, Space past the opening; the four blocks light a sequence and the arrow keys answer it | `tests/dos-puzzles.spec.ts` | done |
| AC147 | On a phone, GNU Chess by its own keyboard: gnuchess, 1 and e2e4 typed after a tap on the PC's screen, and the computer answers | `tests/dos-puzzles.spec.ts` | done |
| AC148 | Hex Paint's and ASCII Art's Help > About and Hex Radio's ? key open the program's sheet in a window over the chat: what it is, a picture, what else it does and its help topics, the same sheet its public page shows | `tests/accessories.spec.ts` | done |
| AC149 | The ReactOS PC opens at its desktop; a click on Start opens its menu, Programs then a click on Games opens the games, and Solitaire opens dealt; Alt+F4 closes it and its button leaves the taskbar | `tests/reactos-pc.spec.ts` | done |
| AC150 | The ReactOS PC's games: a click on Solitaire's deck turns a card, and a click on WineMine's field uncovers squares | `tests/reactos-pc.spec.ts` | done |
| AC151 | The ReactOS PC's accessories from the Run box (Win+R): a drag in Paint draws a line, text typed in WordPad appears on its page, and 12*12= typed in the Calculator shows its answer | `tests/reactos-pc.spec.ts` | done |
| AC152 | The ReactOS PC's system: VER typed in the Command Prompt prints ReactOS's version, a double-click on My Computer opens its window, and the page's Ctrl+Alt+Del button opens the Security window, whose Task Manager button opens the Task Manager, listing the processes | `tests/reactos-pc.spec.ts` | done |
| AC153 | The ReactOS PC's screen savers run from the Run box: the Matrix one fills the screen with green characters, and a key brings the desktop back | `tests/reactos-pc.spec.ts` | done |
| AC154 | Restart on the ReactOS PC's page asks once, and a second click brings back the desktop as it was saved, with no program open | `tests/reactos-pc.spec.ts` | done |
| AC155 | On a phone the ReactOS PC's page tells a finger how to drive it (drag to move the pointer, tap to click) instead of the mouse's hint; a finger dragged across the screen takes the pointer to Start, and a tap opens the Start menu; drags and taps go on through Programs and Games to Solitaire, which opens | `tests/reactos-pc.spec.ts` | done |
| AC156 | The KolibriOS PC boots from its floppy to its desktop; a click on Menu opens it, a click on 3D Demos opens its programs, and Gears opens and turns | `tests/kolibrios-pc.spec.ts` | done |
| AC157 | KolibriOS's games from the desktop: one click on Tetris's icon opens it and Left and Right move the falling piece sideways; Dino starts running on Space; Alt+F4 closes a game; the Menu's Game Center lists the games | `tests/kolibrios-pc.spec.ts` | done |
| AC158 | KolibriOS's accessories and system from the desktop: Animage opens, text typed in Tinypad appears, the Eolite file manager lists the floppy's folders, and HELP typed in the Shell lists its commands | `tests/kolibrios-pc.spec.ts` | done |
| AC159 | Restart on the KolibriOS PC's page asks once, and a second click boots the floppy again to a desktop with no program open | `tests/kolibrios-pc.spec.ts` | done |
| AC160 | On a phone the KolibriOS PC's page tells a finger how to drive it; a finger dragged across the screen takes the pointer to Menu, and a tap opens it | `tests/kolibrios-pc.spec.ts` | done |
| AC161 | KolibriOS's 2D demos: Menu, then 2D Demos, then FireWork opens and its fireworks burst across its window | `tests/kolibrios-pc.spec.ts` | done |
| AC162 | The RISC OS PC starts from its ROM to its desktop and icon bar; a click on HostFS opens the disc's Filer window, a double click on Diversions opens the folder of games, and the middle button on a Filer window opens the Filer's menu | `tests/riscos-pc.spec.ts` | done |
| AC163 | RISC OS's games from the Filer: a double click on Meteors opens its game, where Return fires and Z turns until a meteor hit adds to the score; Blocks waits on the icon bar and a click there opens its board, where 1 moves the piece left and 3 right; Patience deals its cards | `tests/riscos-pc.spec.ts` | done |
| AC164 | RISC OS's menus and tasks: the middle button on the RISC OS logo opens its menu, and a click on the logo opens the Tasks window with the memory each task holds | `tests/riscos-pc.spec.ts` | done |
| AC165 | RISC OS's documents: Documents, UserGuide and DrawTutor open from the Filer, and a double click on Map opens it in Draw | `tests/riscos-pc.spec.ts` | done |
| AC166 | On a phone the RISC OS PC's page shows the whole screen and tells a finger how to drive it; a tap on HostFS opens its Filer window, two taps open a folder, and a finger held still opens a menu | `tests/riscos-pc.spec.ts` | done |
| AC167 | Restart on the RISC OS PC's page asks once, and a second click starts RISC OS again from its ROM to a desktop with no window open | `tests/riscos-pc.spec.ts` | done |
| AC168 | The Atari ST PC with no disk starts EmuTOS at its green desktop; the pointer follows the mouse, so resting on Desk, then File, drops their menus; Desktop info names EmuTOS 1.4 and its sources; a double click on Disk A, empty, brings EmuTOS's alert, which Cancel closes; Sound off switches the sound on | `tests/atarist-pc.spec.ts` | done |
| AC169 | Each game on the Atari ST PC's Disk list starts by itself as the ST boots its floppy; Uranus Lander burns fuel on Space, Nova Defense scores with Space and the arrows, CORE enters its grid on Space, Rayoïd's menus walk on the arrows and its ship scores with the right Shift; Frank the Frog hops on the arrows, Escape quits it to the desktop, and a double click on Disk A opens its window with the AUTO folder | `tests/atarist-pc.spec.ts` | done |
| AC170 | The Atari ST PC's demos, Stepping Back and TSTD0HMG, play by themselves | `tests/atarist-pc.spec.ts` | done |
| AC171 | On a phone the Atari ST PC's page shows a pad under the ST's screen, inside the page's bars: FIRE starts Frank the Frog and the disc's up hops it; Rayoïd's pad has its own buttons (Fire, Motor, Turn, Undo, Hyper) and its Fire scores; on the desktop two taps on Disk A open it | `tests/atarist-pc.spec.ts` | done |
| AC172 | Restart on the Atari ST PC's page asks once, and a second click starts the ST again with the same disk | `tests/atarist-pc.spec.ts` | done |
| AC173 | The DSL PC boots Damn Small Linux's own CD: its boot prompt waits and Enter skips it; the session opens Dillo on Getting Started, which Alt+F4 closes, leaving the desktop's icons; the DSL button raises the menu, and Alt+F1 raises it at the top left | `tests/dsl-pc.spec.ts` | done |
| AC174 | DSL's games open from Menu ▸ Games: Minesweeper's 1 picks the easy field (its mine counter changes), a left click uncovers a square and a right click flags one (the counter drops); Mastermind's O Y G B fill the guess with orange, yellow, green and blue, and Enter scores it | `tests/dsl-pc.spec.ts` | done |
| AC175 | DSL's apps open from their menus: Ted's File ▸ New starts a document and Ctrl+B writes in bold; Siag works out =A1+A2; Control Panel's Backgrounds puts a new picture on the desktop | `tests/dsl-pc.spec.ts` | done |
| AC176 | DSL's sound: XMMS cannot open the sound card until a terminal (Ctrl+Alt+Enter) loads its driver with the command its sheet gives; then X plays its test tone, C pauses it and V stops it, measured as sound reaching the PC's Sound Blaster | `tests/dsl-pc.spec.ts` | done |
| AC177 | On a phone the DSL PC's screen is a touchpad: a tap on the desktop opens the menu where the pointer is, and a finger dragged across the screen moves the pointer (the next tap opens the menu further along); Restart on the page asks once, then boots the CD again | `tests/dsl-pc.spec.ts` | done |
| AC178 | The PDP-11 PC boots the system its System list names and logs in as root: 2.11BSD's uname names 2.11 BSD UNIX on a pdp11, and Unix V5's date is in 1975; Restart asks once, then boots the system again | `tests/pdp11-pc.spec.ts` | done |
| AC179 | 2.11BSD's word games answer their sheets: Adventure's lamp is taken inside the building, Zork's score is out of 560, and Star Trek starts after Enter, s, n and a password, lists its commands on ? and scans the sector on srscan; Ctrl+C brings back the shell | `tests/pdp11-pc.spec.ts` | done |
| AC180 | 2.11BSD's screen and card games answer their sheets: Robots' l steps the player right and two robots that collide leave a junk heap and score 10; Sail lists 32 scenarios numbered 0 to 31 and takes a ship, a name and the first broadsides; Mille Bornes wants p before a card is used; Backgammon asks for rules, instructions and a colour, then rolls on Enter; banner -w fits 80 columns; quiz runs by its full path | `tests/pdp11-pc.spec.ts` | done |
| AC181 | Unix V5's keys: the Backspace key sends DEL and stops Moo (Ctrl+C does not), # rubs out a letter and @ the whole line; Cubic answers a move of three digits; ed prints lines 1 to 3 | `tests/pdp11-pc.spec.ts` | done |
| AC182 | 2.11BSD's tools answer their sheets: cc compiles and runs /hello.c, bc works out 2^64, vi saves a file, man pages and quits on q, cal prints 1975 | `tests/pdp11-pc.spec.ts` | done |
| AC183 | On a phone held upright the PDP-11's console keeps readable letters and says to turn the phone for full-screen games; its keyboard types into a field of the page's own: a word sent whole, a word composed letter by letter with one taken back, and Enter all reach Unix; on Unix V5 the phone's Backspace stops a program | `tests/pdp11-pc.spec.ts` | done |

### Dialog Gallery

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| DG1 | Every reworked dialog body opens and is photographed into e2e/screenshots/dialog-gallery for visual audit | `tests/dialog-gallery.spec.ts` | done |
| DG2 | Every list dialog is photographed empty, on a desktop and on a phone, so its empty state is judged by eye | `tests/dialog-gallery.spec.ts` | done |
| DG3 | The confirmations are photographed on a phone as well as on a desktop | `tests/dialog-gallery.spec.ts` | done |
| DG4 | Mentions, Pinned and Saved, which share one message row, are photographed filled on a phone too | `tests/dialog-gallery.spec.ts` | done |

### P - Performance Budgets

| # | Flow | Spec file | Status |
| --- | --- | --- | --- |
| PF1 | /connect stays inside its document-size and DOM-node budget | `tests/perf-payload.spec.ts` | done |
| PF2 | A help topic stays inside its document-size and DOM-node budget | `tests/perf-payload.spec.ts` | done |
| PF3 | Every icon is a sprite reference and none draws its art inline | `tests/perf-payload.spec.ts` | done |
| PF4 | The sprite really resolves — a referenced icon has painted pixels | `tests/perf-payload.spec.ts` | done |
| PF5 | The second page pays nothing for the sprite | `tests/perf-payload.spec.ts` | done |
| PF6 | The sprite is preloaded in the head, not discovered mid-body | `tests/perf-payload.spec.ts` | done |
| PF7 | With RUM off, the Faro SDK is never downloaded | `tests/perf-critical-path.spec.ts` | done |
| PF8 | The RUM entrypoint stays a gate and never carries the SDK | `tests/perf-critical-path.spec.ts` | done |
| PF9 | No third-party stylesheet blocks the first paint | `tests/perf-critical-path.spec.ts` | done |
| PF10 | /connect paints inside its FCP and LCP budget | `tests/perf-critical-path.spec.ts` | done |
| PF11 | Every content-addressed asset is cached immutably, never revalidated | `tests/perf-critical-path.spec.ts` | done |

## Spec files with no documented flows

None. Every spec documents its own flows.

<!-- END GENERATED INDEX -->
