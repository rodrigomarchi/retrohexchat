defmodule RetroHexChatWeb.ChatLive.ArcadeSessionEvents do
  @moduledoc """
  Host-side state machine and event adapters for the in-chat solo arcade session.

  The chat holds at most ONE arcade session, in the `@arcade_session` assign:

      nil → "lobby" → preview → "playing" → "finished" → nil

  The games are picked in the Arcade's category folders, which anyone may
  browse (`DesktopLaunchers`). A card there is the Arcade's own address on its
  game (`/?arcade=<id>`): for an identified nickname it creates a solo session
  (`Arcade.create_session` + `join_session`), subscribes to
  `"arcade:\#{token}"` and opens the managed "arcade-games" window on that
  game's sheet; anyone else is asked to sign in first. Starting from the sheet
  drives the domain (`Arcade.select_game`) and, in the same click, follows an
  anchor to `/play/arcade/:game` — the game's own address — in a tab of its
  own. Back, from the sheet or after a game, ends the session and returns to
  the game's category folder.

  **The server no longer opens or closes that tab.** It is an anchor with
  `rel="noopener"`, which is what buys the game its own event loop, and the
  price of that is having no handle to poll: nothing here learns that the tab
  was closed. So the session ends the way a session ends — End Session, or the
  inactivity timeout the `SoloSessionServer` already keeps — and never because
  a window vanished. Cross-tab coordination is wave 6's.

  Unlike the P2P console islands, the arcade content is a pure read-model of
  this assign, rendered inline (`solo_lobby`) with no island LiveComponent and no
  `send_update`, so there is no mount-patch race to work around.
  """

  import Phoenix.Component, only: [assign: 2]
  import Phoenix.LiveView, only: [push_patch: 2]

  use Gettext, backend: RetroHexChatWeb.Gettext

  alias Phoenix.LiveView.Socket
  alias RetroHexChat.Arcade
  alias RetroHexChat.Arcade.Schema.SoloSession
  alias RetroHexChat.Topics
  alias RetroHexChatWeb.Analytics
  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.App.SessionHelpers
  alias RetroHexChatWeb.ChatLive.Helpers.Messages
  alias RetroHexChatWeb.ChatLive.Visitor
  alias RetroHexChatWeb.ChatLive.Windows
  alias RetroHexChatWeb.Components.UI.DesktopLaunchers
  alias RetroHexChatWeb.GameCatalog
  alias RetroHexChatWeb.Site.Address

  @pubsub RetroHexChat.PubSub
  @window "arcade-games"

  # ── Client events ─────────────────────────────────────────────

  @spec handle_event(String.t(), map(), Socket.t()) :: {:cont | :halt, Socket.t()}
  def handle_event("open_arcade", params, socket) do
    socket =
      socket
      |> open_arcade(game_id_of(params))
      |> maybe_preview_game(params)

    {:halt, socket}
  end

  def handle_event(
        "arcade_back",
        _params,
        %{assigns: %{arcade_session: %{previewed_game: %{id: game_id}}}} = socket
      ) do
    {:halt, socket |> close_arcade("user_closed") |> open_category(game_id)}
  end

  def handle_event(
        "arcade_select_game",
        %{"game-id" => game_id},
        %{assigns: %{arcade_session: %{status: "lobby", previewed_game: %{id: previewed_id}} = s}} =
          socket
      ) do
    if previewed_id == game_id do
      _ = Arcade.select_game(s.token, s.user_id, game_id)
    end

    {:halt, socket}
  end

  def handle_event("arcade_select_game", _params, socket), do: {:halt, socket}

  def handle_event("arcade_leave", _params, %{assigns: %{arcade_session: %{}}} = socket) do
    {:halt, close_arcade(socket, "user_closed")}
  end

  def handle_event(
        "arcade_back_to_launcher",
        _params,
        %{assigns: %{arcade_session: %{game_id: game_id}}} = socket
      ) do
    {:halt, socket |> close_arcade("user_returned_to_launcher") |> open_category(game_id)}
  end

  # X on the picker: while a game is running keep the session alive (the popup
  # keeps playing, the hook anchor keeps polling) and only hide the window;
  # otherwise end the session.
  def handle_event(
        "arcade_window_close",
        _params,
        %{assigns: %{arcade_session: %{status: "playing"}}} = socket
      ) do
    {:halt, Windows.close_window(socket, @window)}
  end

  def handle_event("arcade_window_close", _params, %{assigns: %{arcade_session: %{}}} = socket) do
    {:halt, close_arcade(socket, "user_closed")}
  end

  def handle_event(_event, _params, socket), do: {:cont, socket}

  # ── PubSub events (`Topics.arcade/1`) ───────────────────

  @spec handle_info(term(), Socket.t()) :: {:cont | :halt, Socket.t()}
  # A link that named an arcade game — the public game page's way in — opens
  # the arcade on that game once the chat is up, as its card would; one that
  # names none (`?arcade=`) opens the Arcade's folder. The parameter is
  # dropped from the address first: left there, every reconnect would mount
  # on it again and open a new arcade session. The
  # window opens on the next message, after the patch has brought the chat
  # forward, so the arcade ends up in front of it rather than behind.
  def handle_info({:open_arcade_link, game_id}, socket) do
    send(self(), {:open_arcade_game, game_id})
    {:halt, push_patch(socket, to: Address.chat_address(socket.assigns), replace: true)}
  end

  def handle_info({:open_arcade_game, game_id}, socket) do
    case Arcade.get_game(game_id) do
      {:ok, _game} ->
        {:halt, socket |> open_arcade(game_id) |> maybe_preview_game(%{"game-id" => game_id})}

      {:error, :not_found} when game_id == "" ->
        {:halt, open_arcade(socket)}

      {:error, :not_found} ->
        {:halt, socket}
    end
  end

  def handle_info(
        %{payload: %{token: token}},
        %{assigns: %{arcade_session: %{token: current_token}}} = socket
      )
      when is_binary(token) and token != current_token do
    {:halt, socket}
  end

  def handle_info(
        %{
          event: "arcade_status_changed",
          payload: %{status: "playing", game_id: game_id} = payload
        },
        %{assigns: %{arcade_session: %{} = s}} = socket
      ) do
    game = resolve_game(game_id)

    socket =
      socket
      |> put_arcade(%{
        s
        | status: "playing",
          game_id: game_id,
          game_name: game.name,
          game_started_at: Map.get(payload, :started_at),
          inactivity_warning: false,
          previewed_game: nil
      })
      |> Windows.open(@window)

    {:halt, socket}
  end

  def handle_info(
        %{event: "arcade_status_changed", payload: %{status: "finished"} = payload},
        %{assigns: %{arcade_session: %{} = s}} = socket
      ) do
    duration = Map.get(payload, :duration_seconds, 0)
    {:halt, put_arcade(socket, %{s | status: "finished", game_duration: duration})}
  end

  def handle_info(
        %{event: "arcade_status_changed", payload: %{status: status}},
        %{assigns: %{arcade_session: %{} = s}} = socket
      ) do
    if SoloSession.terminal?(status) do
      {:halt, clear_arcade(socket, s)}
    else
      {:halt, put_arcade(socket, %{s | status: status})}
    end
  end

  def handle_info(
        %{event: "arcade_session_closed"},
        %{assigns: %{arcade_session: %{} = s}} = socket
      ) do
    {:halt, clear_arcade(socket, s)}
  end

  def handle_info(
        %{event: "arcade_inactivity_warning"},
        %{assigns: %{arcade_session: %{} = s}} = socket
      ) do
    {:halt, put_arcade(socket, %{s | inactivity_warning: true})}
  end

  # A session this page closed itself: `Arcade.close_session/3` announces the
  # close before it returns, so the announcement is already in the mailbox when
  # the topic is unsubscribed and the session dropped. Nothing is left to clear.
  def handle_info(%{event: "arcade_" <> _event}, %{assigns: %{arcade_session: nil}} = socket),
    do: {:halt, socket}

  def handle_info(_msg, socket), do: {:cont, socket}

  # ── Lifecycle ─────────────────────────────────────────────────

  @doc "Close any active arcade session when the chat LiveView terminates."
  @spec close_on_terminate(Socket.t()) :: :ok
  def close_on_terminate(%{assigns: %{arcade_session: %{token: token, user_id: user_id}}}) do
    Arcade.close_session(token, user_id, "disconnected")
    :ok
  rescue
    _ -> :ok
  end

  def close_on_terminate(_socket), do: :ok

  # ── Internal ──────────────────────────────────────────────────

  # A Play that named a game — in a game's channel, on a card about it —
  # comes back to that game once the nickname is identified.
  defp game_id_of(%{"game-id" => game_id}) when is_binary(game_id), do: game_id
  defp game_id_of(_params), do: ""

  # The arcade keeps scores against a nickname, so one that is not identified
  # is sent to the sign-in window, which comes back to the game it picked.
  # Without a game — or with one the arcade does not have — there is nothing
  # to start: the Arcade's folder opens, and anyone may browse it. A game
  # picked after the last one finished starts afresh; one picked while a game
  # is running brings that game's window forward, where End Session is.
  @spec open_arcade(Socket.t(), String.t()) :: Socket.t()
  defp open_arcade(socket, game_id \\ "") do
    cond do
      game_id != "" and GameCatalog.get_arcade(game_id) == :error ->
        open_arcade(socket, "")

      match?(%{status: "finished"}, socket.assigns[:arcade_session]) and game_id != "" ->
        socket
        |> close_current_arcade(socket.assigns.arcade_session, "user_returned_to_launcher")
        |> start_session()

      socket.assigns[:arcade_session] ->
        Windows.open(socket, @window)

      game_id == "" ->
        Windows.open(socket, DesktopLaunchers.catalogue_window_id(:arcade))

      not identified?(socket) ->
        Visitor.ask_to_sign_in(socket, :games, Paths.chat_arcade_path(game_id))

      true ->
        start_session(socket)
    end
  end

  # The category folder `game_id` was picked from, in front again.
  @spec open_category(Socket.t(), String.t() | nil) :: Socket.t()
  defp open_category(socket, game_id) do
    case GameCatalog.get_arcade(game_id || "") do
      {:ok, game} ->
        Windows.open(socket, DesktopLaunchers.category_window_id(:arcade, game.category))

      :error ->
        Windows.open(socket, DesktopLaunchers.catalogue_window_id(:arcade))
    end
  end

  @spec start_session(Socket.t()) :: Socket.t()
  defp start_session(socket) do
    nickname = socket.assigns.session.nickname

    with {:ok, user_id} <- SessionHelpers.resolve_user_id(nickname),
         {:ok, %{token: token}} <- Arcade.create_session(user_id) do
      Phoenix.PubSub.subscribe(@pubsub, Topics.arcade(token))
      Arcade.join_session(token, user_id)

      socket
      |> assign(arcade_session: new_session(token, user_id))
      |> Analytics.track("arcade_start")
      |> Windows.open(@window)
    else
      _ ->
        Messages.system_event(
          socket,
          dgettext("chat", "Could not start the arcade session. Please try again.")
        )
    end
  end

  @spec new_session(String.t(), integer()) :: map()
  defp new_session(token, user_id) do
    %{
      token: token,
      user_id: user_id,
      status: "lobby",
      game_id: nil,
      game_name: nil,
      game_started_at: nil,
      game_duration: nil,
      previewed_game: nil,
      inactivity_warning: false
    }
  end

  @spec maybe_preview_game(Socket.t(), map()) :: Socket.t()
  defp maybe_preview_game(socket, %{"game-id" => game_id}) when is_binary(game_id) do
    case socket.assigns[:arcade_session] do
      %{status: "lobby"} ->
        preview_game(socket, game_id)

      _ ->
        socket
    end
  end

  defp maybe_preview_game(socket, _params), do: socket

  @spec preview_game(Socket.t(), String.t()) :: Socket.t()
  defp preview_game(socket, game_id) do
    case preview_for_game(game_id) do
      nil ->
        socket

      previewed ->
        put_arcade(socket, %{socket.assigns.arcade_session | previewed_game: previewed})
    end
  end

  # The preview is the game's sheet, the same one its public page shows.
  @spec preview_for_game(String.t()) :: GameCatalog.game() | nil
  defp preview_for_game(game_id) do
    case GameCatalog.get_arcade(game_id) do
      {:ok, game} -> game
      :error -> nil
    end
  end

  @spec close_arcade(Socket.t(), String.t()) :: Socket.t()
  defp close_arcade(socket, reason) do
    s = socket.assigns.arcade_session

    socket
    |> close_current_arcade(s, reason)
    |> Windows.close_window(@window)
  end

  @spec close_current_arcade(Socket.t(), map(), String.t()) :: Socket.t()
  defp close_current_arcade(socket, s, reason) do
    _ = Arcade.close_session(s.token, s.user_id, reason)
    Phoenix.PubSub.unsubscribe(@pubsub, Topics.arcade(s.token))
    assign(socket, arcade_session: nil)
  end

  # Domain-driven teardown (terminal status / session_closed broadcast): the
  # session is already closed server-side — just unsubscribe, drop the assign
  # and unmount the window.
  @spec clear_arcade(Socket.t(), map()) :: Socket.t()
  defp clear_arcade(socket, s) do
    Phoenix.PubSub.unsubscribe(@pubsub, Topics.arcade(s.token))

    socket
    |> Messages.system_event(dgettext("chat", "Arcade session ended."))
    |> assign(arcade_session: nil)
    |> Windows.close_window(@window)
  end

  @spec put_arcade(Socket.t(), map()) :: Socket.t()
  defp put_arcade(socket, session), do: assign(socket, arcade_session: session)

  @spec identified?(Socket.t()) :: boolean()
  defp identified?(socket), do: socket.assigns.session.identified == true

  @spec resolve_game(String.t()) :: map()
  defp resolve_game(game_id) do
    case Arcade.get_game(game_id) do
      {:ok, game} -> game
      _ -> %{id: game_id, name: game_id, engine: :doom}
    end
  end
end
