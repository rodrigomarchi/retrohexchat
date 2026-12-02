# WebRTC / P2P

Read when touching calls, signaling, TURN, file transfer, or call recovery.

Part of the [Agent Guide](../AGENT-GUIDE.md) (§8). Section numbers there are stable — `§8` still means this file.

---

**Naming policy — "lobby" is the DOMAIN, not a page.** `RetroHexChat.Lobby` is the
P2P-session bounded context; the PubSub topic `"lobby:#{token}"`, the `lobby_*`
events, the `lobby-*` DOM ids and the `Lobby*` module names all refer to that
domain concept. `/lobby/:token` is still only a redirect and there is still no
lobby LiveView — do not invent or search for one.

**A session does have an address, and it is `/p2p/:token`.**
`RetroHexChatWeb.App.P2PLive` serves it and nothing else — the chat has no
window for a session any more. It is not the old lobby page coming back: that
one had a chat of its own, which is the fork this repository refuses. What
stayed in the chat is the **invite**, because creating a session *is* sending a
private message, and conversation is the chat's. The card that invite draws is
the door, for both people.

### 8.1 Session model

- **Session status is a state machine:** `open → pending → lobby → connecting → active` plus
  terminal `closed / expired / failed`. Enforced as a DB `status` string column with changeset
  validation; `closed_at` and `closed_reason` are required whenever terminal. Any non-terminal
  state can jump to `closed`. Terminal sessions are retained indefinitely for audit (no purge).
- **`open` is a session with no peer yet — the match link.** It is the one status in which
  `peer_id` is null, so the changeset requires a peer from `pending` onwards and not before.
  An open lobby has **no GenServer**: it is a row and an `expires_at`, and the process starts
  on the claim. Everything downstream keeps assuming two participants and is right to —
  `active_sessions_between/2` cannot match a null peer, so an unclaimed lobby is invisible to
  the duplicate check, the PM badge and the block sweep, which is exactly what it should be.
- **Taking the empty seat is one conditional write**, never a read that checks and a write that
  trusts the check:

  ```sql
  UPDATE lobby_sessions SET peer_id = $claimer, status = 'pending', accepted_at = now()
   WHERE token = $token AND peer_id IS NULL AND status = 'open'
  ```

  Zero rows affected is `:already_claimed`, and from the claimer's side "somebody was faster",
  "it expired" and "it was never open" are the same fact. `Lobby.Policy.can_claim?/2` is the
  door in front of that write and never decides the race: between its answer and the write the
  seat may be gone. Two concurrent claimers is the test that holds this
  (`lobby/open_session_test.exs`) — it goes red on `read → check → write`, verified.
- **An unclaimed match link dies on its own.** `Jobs.OpenLobbyExpiryWorker` sweeps every five
  minutes, re-stating the condition inside the write so a lobby claimed between the listing and
  the update is skipped rather than closed. The deadline is a security property, not
  housekeeping: it is how long anybody holding the address can walk in.
- **Duplicate-session prevention is a DB query, not a Registry check**
  (`WHERE (creator=A AND peer=B) OR (creator=B AND peer=A)` filtered to non-terminal). The DB
  is authoritative because a crashed-but-not-yet-restarted GenServer would make a Registry
  check lie.
- **A session token is a stored identifier, not a signed claim.** It names the row and
  nothing else, so every question about it is a DB question. What *is* signed is the
  channel join: `RetroHexChat.Lobby.JoinToken` binds one browser to one session token and
  one user, under its own salt so a token minted for a conference or a space cannot be
  spent on a P2P door. It is an identity binding and never an authorization — whether this
  user may signal here is `Lobby.Policy.can_join?/2`, asked on every join, which is why the
  token is allowed to outlive an hour.
- **`create_open_session` IS the match link.** It names nobody, so nothing is sent: the link is
  the invitation and posting it is the delivery. The direct invite still exists unchanged — two
  ways into one session, never two kinds of session.
- **`create_session` IS the invite.** No separate invite action; creating a session broadcasts
  `p2p_invite`, delivered by reusing `send_private_message` (persisted, appears in PM history).
  A single session-creation rate limit (5/10min) subsumes the invite limit. P2P rate limiting is
  its own ETS sliding-window (minutes-scale), deliberately NOT the message `RateLimit.Limiter`.
- **Block/ignore reuse:** P2P policy checks blocks by querying the existing
  `ignore_list_entries` table directly (type `:all`) rather than depending on Chat runtime
  state — self-contained, one source of truth.

### 8.2 Signaling & TURN

- **Self-hosted STUN/TURN runs inside the BEAM.** The `elixir-webrtc/rel` TURN server was
  *extracted* into `RetroHexChat.P2P.Turn.*` rather than added as a dep (`rel` is a standalone
  OTP app that collides with Phoenix — own Application, port 4000). Only new dep is `ex_stun`,
  pinned `~> 0.1` (0.2.x has breaking API changes). A Docker sidecar was rejected (violates
  "same BEAM VM"). TURN credentials are RFC 5766 HMAC-SHA1, generated in Phoenix.
- **The server is a blind signaling relay, and the relay is a channel of its own.** Signaling
  is stateless server-side: JS pushes on `p2p:<session_token>` (`RetroHexChatWeb.P2PChannel`,
  joined with `Lobby.JoinToken`) → `PubSub.broadcast("lobby:<token>")` → the peer's channel →
  peer JS. The server never inspects SDP; the SessionServer only learns of
  `connecting → active` transitions.
- **What travels on the wire, and what does not.** The channel carries only what goes *between
  the two peers*: offers, answers, candidates, the answerer's renegotiation request, and the
  replay that fills a reconnect's gap. Starting signaling (`lobby_start_offer` /
  `lobby_start_answer`), restarting it, and the session lifecycle stay with the surface,
  because they carry state it owns — `ice_servers`, `role` and `turn_only` are transport
  policy, and the surface is what persists it. Both listen on the same `"lobby:<token>"`, so
  who publishes what did not change.
- **Why the wire left the LiveView socket.** A negotiation carried by the page hosting it is a
  negotiation the page can take with it. On its own channel it survives a LiveView reconnect,
  and the same wire can be shared by more than one host — which is what a P2P surface with an
  address of its own needs.
- **Blind is not unchecked, and the checks live in one module.** The server refuses payloads of
  the wrong shape or size — `RetroHexChat.Calls.SignalValidation` owns every bound (SDP, ICE
  candidate, media-section id, offer id) and both signaling paths validate through it: the 1:1
  session via `P2P.validate_signal/1` and the SFU group call via `GroupCallChannel`. Relaxing a
  bound is a one-file change on purpose; a third copy is how one path silently gets a wider
  attack surface than the other.
- **The session creator is always the offer initiator** — server sends `lobby_start_offer` only to
  the creator on `connecting`, preventing simultaneous-offer glare.
- **Both hooks ready, then the host starts, and the starting room is that rule with a face.**
  The domain gate has not moved: `lobby_start_signaling` is broadcast only once both sides have
  reported `webrtc_ready` on a session in `lobby`/`connected`. What changed is that the wait is
  now visible. `[Ready]` means devices chosen *and* the hook mounted — the WebRTC anchor is not
  rendered before it, so a hook cannot report readiness for devices nobody picked. `[Start]`
  belongs to the creator alone and is the only thing that releases the first offer. The answerer
  still prepares itself the moment the gate opens (`lobby_start_answer` builds the peer
  connection and waits), because the first offer is dropped if it is not listening yet — it just
  stays on the room's screen until the host's `lobby_session_start` says otherwise.
- **Each side enters by its own card, and nothing orders the two.** The creator of an invite takes
  its seat on `lobby_peer_joined`, but a page only hears what is broadcast after it subscribes —
  and on two phones the guest often sits down first. So the creator's page subscribes, then asks
  `Lobby.peer_seated?/1` once (`SessionEvents.take_seat_if_peer_waiting/1`), and the joining side
  subscribes before it takes its seat. An announcement that lands between the two is a rejoin,
  which changes nothing.
- **Two windows of the same person: the second takes the seat.** `Lobby.join_session/3` accepts
  `takeover: true`, and every `P2PLive` mount asks for it. The `SessionServer` treats a takeover
  exactly as a disconnect followed by a join — the seat is released, that side's readiness is
  reset, the replay is dropped and the peer is told — so the gate that rebuilds media after a
  dropped socket rebuilds it here too. Without that reset the new page would join a session
  whose signalling had already run and sit there with no media at all. The displaced page is
  sent `{:lobby_slot_taken, token}`, stops rendering the anchor (so its hook is destroyed) and
  offers to take the session back. The old backoff-and-give-up path (`reattach_pending`) is
  gone: it existed only because a second window was refused.
- **TURN-only privacy mode** = pass `{iceTransportPolicy: "relay"}` to the browser
  `RTCPeerConnection`; server sends a `turn_only` flag alongside `ice_servers`.

### 8.3 JS architecture (hook = wiring, lib = logic)

This separation is Principle IV and is enforced.

- **`lib/p2p/lobby_connection.js` owns the single `RTCPeerConnection`** multiplexing all data
  channels (file transfer, game data) — shared by media+file+game, living in the host backbone,
  **never** in an island, and the one source of PC truth. `webrtc.js` holds the pure helpers it
  calls (createOffer/Answer, ICE, data channels).
- **Sibling hooks never touch the PC directly.** The connection dispatches the PC and each open
  channel on the `#lobby-webrtc` element as a `CustomEvent` (`lobby_media_pc_ready`,
  `ft_channel_ready`, `game_channel_ready`); the media, file-transfer and game hooks listen. New
  media/data logic goes in its own lib module (`media.js`), never bloating the connection or a
  hook.
- Audio→video upgrade rides the native `negotiationneeded` event through the existing
  `lobby_signal` channel event — no custom upgrade protocol. Device switching uses
  `replaceTrack()` (no renegotiation). Codec ordering via `setCodecPreferences()`, never SDP munging.
- **Single-offerer negotiation** (only the initiator emits offers) is host/backbone logic — an
  island only *requests* media via push_events to its hook. Do not move this into an island.
- **Bidirectional video** (both enable at once, real RTP `track.muted === false`) is the scenario
  that most regresses — always run it after touching media.
- **There are two keyboard-shortcut systems and they look like one.** The conference's five live in
  `Chat.KeyBindings` as `group_call_*`, travel through `ShortcutDispatcherHook`, and are answered by
  `CallLive`'s `@call_actions` — nowhere else. The P2P session's six are not in that table at all:
  they are handled inside `rtc_media_hook_factory.js`, gated on the call window being the active
  one, which is why they reach only the page whose window id is `p2p-call`. So the absence of the
  dispatcher on a page proves nothing about whether that page has shortcuts, and a binding table
  that lists no P2P action is not evidence that P2P lost its own.

### 8.3.1 Adding a feature over the P2P session or the group call

**A new data channel on the 1:1 session** (a whiteboard, a shared cursor):

| Step | Where | Caught by |
|---|---|---|
| An entry: label, `RTCDataChannelInit`, element key, ready/closed events, stats key | `js/lib/p2p/data_channels.js` (`DATA_CHANNELS`) | `data_channels.test.js` (every field unique) |
| The feature follows it — never the peer connection | `subscribeDataChannel(el, label, { onOpen, onClose })` in its `lib/` controller; call the returned function on destroy | `subscribeDataChannel` throws on an undeclared label |
| Its hook, lazily loaded | `hooks/lazy_feature_hooks.js` | `make lint.hooks` |
| Its island and the events it sends | `p2p_live/components/`, a prefix route in `p2p_live/events.ex` like `"ft_" <> _` | — |
| Console section and status summary, if it has one | `@sections` in `p2p_session_console.ex`, `summary_key/1` in `p2p_live/events.ex` | — |
| Help topic and strings | `HelpTopics`, `make i18n.gettext.merge` | `help_content_coverage_test.exs`, `make i18n.gettext.check` |

Creation, label routing on the answering side, teardown and the per-feature stats all read
`DATA_CHANNELS`; an inbound label not in it is logged and closed. Unit-test the controller with
`test/helpers/rtc_peer_connection.js` and a `CustomEvent` on a detached element.

**A new capability in the group call** (a shared timer, "watch together" sync — reactions are the
existing example to copy): the SFU has no data channels, so it travels over the Phoenix channel —
`handle_in` in `group_call_channel.ex`, the API in `group_call.ex`, the room's `handle_call` in
`group_call/room_server.ex` and its broadcast through `RoomFanout` (server→client pushes go through
the generic `{:group_call_push, event, payload}`), `push`/`channel.on` in `conference_connection.js`,
then `call_live/events.ex`, `group_call_shape.ex` and the panel. A second
video track per participant (camera and screen at once) needs `PeerServer` work: `inbound_tracks`
holds one track per kind.

### 8.4 File transfer protocol

- **Custom binary protocol over one ordered RTCDataChannel** (`arraybuffer`, named
  `"filetransfer"`, created by the initiator during the offer phase). Byte 0 = message type;
  chunk messages carry a 4-byte big-endian Uint32 index then ≤64 KB payload. JSON-only rejected
  (base64 +33%); multiple channels rejected (lifecycle complexity).
- **Chunk size 64 KB.** Backpressure via `bufferedAmount`: pause above 256 KB, resume below 64 KB.
  ACK-per-chunk rejected — SCTP already guarantees ordered reliable delivery.
- **Resume uses a `have-chunks` index array** (Uint32Array), not a byte offset, because
  disconnection leaves non-contiguous gaps. Receiver stores chunks index-keyed (O(1) out-of-order
  insert), assembles a Blob at the end.
- **SHA-256 integrity is mandatory** (sender hashes before, receiver hashes assembled buffer).
- **File metadata flows over the DataChannel, never to the server** — the offer, with the name and
  size, arrives over the channel; the hook tells the island only that an offer exists
  (`ft_offer_received` → `ft_respond`), and the answer goes back over the channel. The island
  draws the card with empty slots (`data-ft-file-name`, `data-ft-file-size`, `phx-update="ignore"`)
  that `lib/p2p/file_label.js` fills in the browser; the completion line in the private chat names
  no file. A name a client sends anyway is dropped, and tests assert it never renders. Extension blocklist is env-configurable; MIME checking rejected (browser MIME is
  extension-derived).

### 8.5 Failure & recovery

Calls fail constantly in the field; the recovery protocol is part of the feature, not polish.

- **`disconnected` is not `failed`.** ICE `disconnected` is often transient and returns to
  `connected` on its own. Never restart on it: start a grace period, show feedback immediately
  (`lobby_recovery_pending` → recovery state `:reconnecting`), and consult `getStats()` before
  escalating — if packets are still moving, defer. Only `failed` earns an ICE restart.
- **The answerer never recovers by itself.** P2P is single-offerer, so an answerer-initiated
  recovery must become an explicit request to the initiator (`lobby_renegotiate` carrying
  `connection_reset`), not a local PC recreation that then waits for an offer that never comes.
  This is what makes two simultaneous manual `Retry` clicks idempotent.
- **Signaling carries an epoch.** Signals ship `signalingEpoch`, `offer_id` and `connection_reset`;
  answers and candidates from an old epoch are discarded, and a recovery offer with a new epoch +
  `connection_reset` is the answerer's licence to recreate its PC. `validate_signal/1` checks SDP /
  ICE-candidate shape and size and preserves recovery metadata; `lobby_renegotiate` goes through
  the signaling rate limit like any other signal.
- **Renegotiation ≠ rejoin.** Conference must distinguish renegotiating inside the same
  `PeerServer` from a full rejoin against a new WebRTC endpoint. When the participant's SFU peer
  died, `request_offer` answers `rejoin_required`; the hook then closes the local PC, drops pending
  candidates/offers and stale remote tiles, stops screen share, and re-runs `group_call_join` with
  `previous_participant_id` + `rejoin_epoch`. Republish local tracks whenever the PC changes.
- **`PeerServer` monitors the channel, never links to it.** A link made an SFU endpoint crash take
  down the very signaling channel needed to retry — recovery became unreachable. Same shape as
  [`liveview-islands.md` §6.6](liveview-islands.md): a supervision edge that kills your escape hatch.
- **A hook `destroyed()` is not a voluntary leave.** `GroupCallWebRTCHook.destroyed()` sending
  `group_call_leave` turned every reload/deploy into a terminal exit. Unexpected teardown must go
  through `disconnect_call/4` (status `disconnected`, reconnect window preserved); only the explicit
  LiveView/confirmation path is terminal. `terminate/2` marks unexpected closes accordingly.
- **Closing a tab is now the ordinary case, not the edge one.** A call, a space and a P2P session
  each have an address of their own, so people close one of them the way they close any tab —
  and the *chat* is now something that can close while a call keeps running. Three consequences
  that are already load-bearing: a surface's `terminate/2` never ends a session (asserted); the
  channel membership a call stands on is released only when the person's **last** surface goes,
  through `RetroHexChat.Surfaces`; and a second tab of the same P2P session is a **takeover**,
  not a second seat — the seat moves, the displaced page says so and offers to take it back.
  See [`surfaces.md` §19.4](surfaces.md).
- **Reconnect needs an application-level rehydrate.** Phoenix rejoins channels automatically, but
  call state living outside the channel does not come back. `GroupCallEvents.rehydrate/1` rebuilds
  `@group_call` for a non-terminal participant in an already-rejoined channel; background/restore
  channel joins must call it *after* updating `session.channels`, so channels restored after mount
  are covered. Rehydrate requires an identified session.
- **Fault injection is E2E-only and flag-compiled.** The destructive path (`chat-call-fault-injection.spec.ts`)
  uses a real in-browser delay injected into `setRemoteDescription` and a
  `POST /api/e2e/group-call-peer/terminate` route that is only *compiled* under
  `config :retro_hex_chat, e2e_fault_injection?: true` and 404s at runtime otherwise. Don't mock the
  Phoenix protocol. Injected failure must wait for the `:DOWN` to be processed by `RoomServer`
  before the test clicks `Retry`, or the click races the async state update.
- **Don't chase real packet loss locally.** CDP `Network.emulateNetworkConditions` documents
  packet loss, but local Chromium will not transition ICE deterministically within a test budget.
  That scenario belongs in a netem / Network Link Conditioner lab, not the local suite.

### 8.6 Browser-specific signaling

- **An empty candidate string is a signal, not a malformed payload.** `candidate: ""` is
  end-of-candidates. `ExWebRTC.PeerConnection.add_ice_candidate/2` matches it explicitly and
  calls `end_of_candidates/1` on the ICE agent; `Calls.SignalValidation.validate_candidate/1`
  relays it for exactly that reason. Refuse it and the receiving agent never learns remote
  gathering ended, keeps its checklist running, and concludes only when an internal timer
  expires.
- **Only Firefox sends it.** Firefox fires `onicecandidate` once per media section with
  `candidate: ""` before the final `null` event; Chrome signals end-of-candidates with the
  `null` event alone, which the client drops before it reaches the wire. A rule that looks
  browser-neutral can therefore be exercised by one engine only.
- **On the SFU that gap is fatal, not slow.** Measured on loopback: Firefox reached
  `iceConnectionState: connected` at 13.2s without the signal and 2.1s with it, against a
  `GROUP_CALL_READY_TIMEOUT_MS` of 10s that kills the participant first — so the symptom is
  "Firefox never connects" while Chrome↔Chrome is untouched and every server-side check
  (firewall, `SFU_PUBLIC_IP`, ICE gathering, `/api/calls/healthz`) reads healthy.
- **The Playwright suite is Chromium-only.** `playwright.config.ts` declares `chromium` and
  `mobile-chrome`; nothing runs Firefox or WebKit. Any engine-specific signaling defect is
  invisible to `make ci`. Reproduce one with a disposable spec that launches
  `firefox.launch({ firefoxUserPrefs: { "media.navigator.streams.fake": true } })` directly
  and reads `pc.getStats()` — a candidate pair stuck at `nominated: false` is the tell.
