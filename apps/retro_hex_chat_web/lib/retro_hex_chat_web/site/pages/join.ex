defmodule RetroHexChatWeb.Site.Pages.Join do
  @moduledoc """
  The public card a shared link resolves to.

  It opens as a card in a document window over the chat, so a stranger who
  follows one meets the product itself, live, behind the invitation. It works
  with no session at all, and it is never indexed: an invitation in a search
  index is an invitation nobody extended.

  The card resolves the link and then says one of four things. It never says
  whether the person may enter — that is the surface's question, asked with the
  surface's own policy. What it does decide is where the way in points and
  whether there is one.

  A link is dead far more of its life than it is alive, because a call lasts
  minutes and a link lasts forever. So the dead card is not an error page: it
  says what happened and offers the next plausible thing.
  """
  use RetroHexChatWeb.Site.Page

  use Phoenix.VerifiedRoutes,
    endpoint: RetroHexChatWeb.Endpoint,
    router: RetroHexChatWeb.Router,
    statics: RetroHexChatWeb.static_paths()

  import Phoenix.Component, except: [assign: 2]
  import RetroHexChatWeb.Components.UI.JoinCard

  alias RetroHexChatWeb.Components.UI.JoinCard

  alias Phoenix.LiveView.Socket
  alias RetroHexChat.Accounts.NickLocales
  alias RetroHexChat.Channels
  alias RetroHexChat.Channels.Visibility
  alias RetroHexChat.Chat.Queries
  alias RetroHexChat.Games.Catalog
  alias RetroHexChat.GroupCall
  alias RetroHexChat.Lobby
  alias RetroHexChat.Lobby.Schema.Session, as: LobbySession
  alias RetroHexChat.ShareLinks
  alias RetroHexChat.VirtualSpace
  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.App.SessionHelpers
  alias RetroHexChatWeb.SEO

  @impl RetroHexChatWeb.Site.Page
  def slot, do: :join

  # The card's logic reads and writes a socket's assigns, so it runs over a
  # bare one and the page is what it assigned.
  @impl RetroHexChatWeb.Site.Page
  def load(%{"slug" => slug}, ctx) do
    nickname = ctx[:nickname]

    card =
      %Socket{}
      |> assign(
        slug: slug,
        page_title: dgettext("share", "Join - RetroHexChat"),
        robots: SEO.noindex_content(),
        canonical_path: join_path(slug),
        hreflang_alternates: false,
        chat_path: Paths.chat_path()
      )
      |> assign_card(slug, nickname)
      |> assign_preview_lines()
      |> assign_preview()
      |> Map.fetch!(:assigns)
      |> Map.drop([:__changed__, :flash])

    window =
      Window.new("join", JoinCard.title(card.state, card.kind), JoinCard.icon(card.kind),
        meta: JoinCard.from(card),
        body: &invitation/1
      )

    {:ok, Map.put(card, :windows, [window])}
  end

  defp assign(socket, values), do: Phoenix.Component.assign(socket, values)

  # The address is rebuilt only from a slug this app could have minted. Anything
  # else names no link — the card says it is gone — and may not even be a valid
  # path segment, so its canonical address is the chat it falls back to.
  defp join_path(slug) do
    if ShareLinks.valid_slug?(slug), do: ~p"/join/#{slug}", else: Paths.chat_path()
  end

  # The card's own words, lifted into the tags a link preview reads.
  #
  # `subject/1` is where the privacy rule lives — a channel is named only when a
  # stranger could have listed it anyway — and the rule was written *for* this
  # surface: the social preview is the place a channel name reaches people who
  # were never sent the link. Until now it fed the card body and stopped there,
  # so every share unfurled as the site's generic blurb. It is the same sentence
  # in both places on purpose; a second phrasing here would be a second rule.
  defp assign_preview(%{assigns: %{subject: %{name: name} = subject}} = socket)
       when is_binary(name) do
    assign(socket,
      page_title: name,
      page_description: subject[:tagline] || dgettext("share", "Somebody shared this with you.")
    )
  end

  defp assign_preview(socket), do: socket

  @doc "The invitation window's body: the card."
  @spec invitation(map()) :: Phoenix.LiveView.Rendered.t()
  def invitation(assigns) do
    ~H"""
    <.join_card
      state={@state}
      kind={@kind}
      creator_nick={@creator_nick}
      subject={@subject}
      preview={@preview}
      enter_path={@enter_path}
      enter_patch?={@enter_patch?}
      chat_path={@chat_path}
      watch_path={@watch_path}
      game_path={@game_path}
    />
    """
  end

  defp assign_card(socket, slug, nickname) do
    signed_in? = is_binary(nickname)

    case ShareLinks.resolve(slug) do
      {:ok, %{live?: true} = resolution} ->
        live_card(socket, resolution, signed_in?, slug)

      # A match whose seat is taken is not a dead link and must not read like
      # one: it stopped working because it *worked*, and "already full" is the
      # answer most late clicks on a 1v1 link will get. Whoever is already in
      # it still gets the way in — telling the host their own match is full
      # would be the card contradicting the room.
      {:ok, %{kind: "play", target: %{"session_token" => token}} = resolution} ->
        match_card(socket, resolution, token, nickname, signed_in?, slug)

      # A resolved-but-dead link and a link that never existed read the same on
      # purpose: telling them apart is an oracle for whether a room exists.
      _gone ->
        gone_card(socket)
    end
  end

  defp live_card(socket, resolution, signed_in?, slug) do
    assign(socket,
      state: if(signed_in?, do: :ready, else: :needs_session),
      kind: resolution.kind,
      creator_nick: resolution.creator_nick,
      subject: subject(resolution),
      enter_path: enter_path(resolution, signed_in?, slug),
      watch_path: nil,
      game_path: nil,
      # A channel and the sign-in window are addresses of this desktop; a
      # call, a game, a space and a P2P session are screens of their own.
      enter_patch?: resolution.kind == "channel" or not signed_in?
    )
  end

  # Three answers, and the order is what keeps them honest: a match that is
  # over is a dead link like any other — including for the person who made it —
  # a match that is running is still the way in for the two people in it, and
  # for everybody else it is full.
  defp match_card(socket, resolution, token, nickname, signed_in?, slug) do
    case Lobby.get_session(token) do
      {:ok, %LobbySession{} = db_session} ->
        cond do
          LobbySession.terminal?(db_session.status) -> gone_card(socket)
          participant?(db_session, nickname) -> live_card(socket, resolution, signed_in?, slug)
          true -> full_card(socket, resolution, db_session)
        end

      {:error, :not_found} ->
        gone_card(socket)
    end
  end

  # A seat that was offered to everybody is a match anybody may watch, so the
  # late click still gets to see it.
  defp full_card(socket, resolution, db_session) do
    assign(socket,
      state: :filled,
      kind: resolution.kind,
      creator_nick: resolution.creator_nick,
      subject: subject(resolution),
      enter_path: nil,
      enter_patch?: false,
      watch_path: if(Lobby.watchable?(db_session), do: Paths.watch_path(db_session.token)),
      game_path: game_path(resolution)
    )
  end

  defp gone_card(socket) do
    assign(socket,
      state: :gone,
      kind: nil,
      creator_nick: nil,
      subject: nil,
      enter_path: nil,
      enter_patch?: false,
      watch_path: nil,
      game_path: nil
    )
  end

  defp game_path(%{target: %{"game_id" => game_id}}) when is_binary(game_id),
    do: Paths.game_page_path(game_id)

  defp game_path(_resolution), do: nil

  # Asked of the session and never of the link: a link says which room, and who
  # is in the room is the room's own answer.
  defp participant?(%LobbySession{} = db_session, nickname) when is_binary(nickname) do
    case SessionHelpers.resolve_user_id(nickname) do
      {:ok, user_id} -> user_id in [db_session.creator_id, db_session.peer_id]
      _stranger -> false
    end
  end

  defp participant?(_db_session, _nickname), do: false

  # What was shared, drawn rather than described. Resolved here because the card
  # is presentational and the catalogue is a domain read.
  defp subject(%{kind: "play", target: %{"game_id" => game_id} = target}) do
    case Catalog.get_game(game_id) do
      {:ok, game} ->
        game
        |> Map.take([:name, :tagline, :icon])
        |> Map.put(:tagline, match_tagline(target) || game.tagline)

      {:error, :not_found} ->
        nil
    end
  end

  # A channel names itself only when a stranger could have listed it anyway —
  # the same rule a call and a space follow, for the same reason: the card is
  # read by people who are not in the channel and may not be in the product.
  # One read of the room answers both whether it may be named and its topic; a
  # registered room with no process is asked of its row and has no topic yet.
  defp subject(%{kind: "channel", target: %{"channel" => name}}) when is_binary(name) do
    case Channels.Server.get_state(name) do
      {:ok, state} ->
        if Visibility.nameable_state?(state),
          do: %{name: name, tagline: topic_of(state), icon: "channels"}

      {:error, :not_found} ->
        if Visibility.nameable?(name), do: %{name: name, tagline: nil, icon: "channels"}
    end
  end

  # A call names its channel only when the channel is one a stranger could have
  # found anyway. "A call in #board" in a social-media preview leaks the
  # existence of a channel the reader could not have listed.
  defp subject(%{kind: "call", target: %{"room_token" => room_token}}) do
    case GroupCall.get_room(room_token) do
      {:ok, room} ->
        %{
          name: call_name(room.channel_name),
          tagline: call_tagline(room_token),
          icon: "protocol_conference"
        }

      {:error, :not_found} ->
        nil
    end
  end

  # A space names its channel under the same rule a call does, and for the same
  # reason: a preview that says "the space of #board" leaks the existence of a
  # channel the reader could not have listed. A private space names nobody at
  # all — its id *is* its two participants.
  defp subject(%{kind: "space", target: %{"space_id" => space_id, "mode" => "channel"}}) do
    %{
      name: space_name(space_id),
      tagline: space_tagline(space_id),
      icon: "community"
    }
  end

  defp subject(%{kind: "space"}) do
    %{
      name: dgettext("share", "A private space on RetroHexChat"),
      tagline: nil,
      icon: "community"
    }
  end

  # A P2P session names the two people in it and nothing else — it has no
  # channel to leak, and its whole subject *is* who is in it. Only the person
  # who shared it is named: the other half is whoever is reading, or somebody
  # who is not in it at all and will be refused anyway.
  defp subject(%{kind: "p2p", creator_nick: creator_nick}) when is_binary(creator_nick) do
    %{
      name: dgettext("share", "A P2P session with %{nick}", nick: creator_nick),
      tagline: dgettext("share", "One to one, browser to browser."),
      icon: "protocol_p2p"
    }
  end

  defp subject(%{kind: "p2p"}) do
    %{
      name: dgettext("share", "A P2P session on RetroHexChat"),
      tagline: dgettext("share", "One to one, browser to browser."),
      icon: "protocol_p2p"
    }
  end

  defp subject(_resolution), do: nil

  # A match says how many ways in are left, because that is the one fact that
  # decides whether following it does anything. A solo link has no seats and
  # keeps the game's own tagline.
  defp match_tagline(%{"session_token" => token}) do
    case Lobby.get_session(token) do
      {:ok, %LobbySession{status: "open", peer_id: nil}} ->
        dgettext("share", "1 seat open")

      {:ok, %LobbySession{}} ->
        dgettext("share", "No seats left")

      _absent ->
        nil
    end
  end

  defp match_tagline(_target), do: nil

  defp topic_of(%{topic: topic}) when is_binary(topic) and topic != "", do: topic
  defp topic_of(_state), do: nil

  # The preview is the difference between "somebody sent you a link" and "look
  # what they are talking about", and it is the whole reason this card is worth
  # following. It exists only where the channel's own name does: a room a
  # stranger could not have listed does not get to leak its conversation either.
  defp assign_preview_lines(%{assigns: %{kind: "channel", subject: %{name: name}}} = socket)
       when is_binary(name) do
    assign(socket, preview: name |> Queries.preview_messages() |> put_author_locales())
  end

  defp assign_preview_lines(socket), do: assign(socket, preview: [])

  # The flag before each author, for every line in one lookup.
  defp put_author_locales(lines) do
    locales = lines |> Enum.map(& &1.author) |> NickLocales.for_nicks()
    Enum.map(lines, &Map.put(&1, :author_locale, Map.get(locales, &1.author)))
  end

  defp space_name(channel_name) do
    if Visibility.nameable?(channel_name) do
      dgettext("share", "The space of %{channel}", channel: channel_name)
    else
      dgettext("share", "A space on RetroHexChat")
    end
  end

  defp space_tagline(space_id) do
    case VirtualSpace.roster(space_id) do
      [] ->
        nil

      roster ->
        dngettext(
          "share",
          "%{count} person inside now",
          "%{count} people inside now",
          length(roster)
        )
    end
  end

  defp call_name(channel_name) do
    if Visibility.nameable?(channel_name) do
      dgettext("share", "A call in %{channel}", channel: channel_name)
    else
      dgettext("share", "A call on RetroHexChat")
    end
  end

  defp call_tagline(room_token) do
    case GroupCall.get_summary(room_token) do
      {:ok, %{participants: participants}} ->
        dngettext(
          "share",
          "%{count} person inside now",
          "%{count} people inside now",
          length(participants)
        )

      {:error, _reason} ->
        nil
    end
  end

  # Without an account a channel can still be watched, so its card opens it in
  # the chat as a visitor. Everything else needs an account: the chat opens with
  # the sign-in window naming the feature, and returns here once signed in.
  defp enter_path(%{kind: "channel"} = resolution, false, _slug), do: surface_path(resolution)

  defp enter_path(resolution, false, slug),
    do: Paths.visitor_sign_in_path(visitor_feature(resolution), join_path(slug))

  defp enter_path(resolution, true, _slug), do: surface_path(resolution)

  defp visitor_feature(%{kind: "play"}), do: :games
  defp visitor_feature(%{kind: "call"}), do: :calls
  defp visitor_feature(%{kind: "space"}), do: :space
  defp visitor_feature(%{kind: "p2p"}), do: :p2p
  defp visitor_feature(_resolution), do: :feature

  defp surface_path(%{kind: "play", target: %{"game_id" => game_id, "session_token" => token}}),
    do: Paths.play_match_path(game_id, token)

  defp surface_path(%{kind: "play", target: %{"game_id" => game_id}}), do: ~p"/play/#{game_id}"
  defp surface_path(%{kind: "play"}), do: Paths.localized("/games")

  defp surface_path(%{kind: "call", target: %{"room_token" => room_token}}),
    do: Paths.call_path(room_token)

  defp surface_path(%{kind: "space", target: %{"space_id" => space_id}}),
    do: Paths.space_path(space_id)

  defp surface_path(%{kind: "p2p", target: %{"session_token" => session_token}}),
    do: Paths.p2p_path(session_token)

  # A channel has no surface of its own: it is a conversation inside the chat,
  # and the chat already knows how to open one on arrival.
  defp surface_path(%{kind: "channel", target: %{"channel" => name}}) when is_binary(name),
    do: Paths.chat_path(name)

  defp surface_path(_resolution), do: Paths.chat_path()
end
