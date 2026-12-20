defmodule RetroHexChatWeb.ChatLive.Components.Nicklist do
  @moduledoc """
  The conversation's user list sidebar. Owns the role-grouped member streams, so
  the roster updates on membership/role/away/mute deltas, not on every chat
  re-render of the parent LiveView.

  It describes whichever conversation is on screen. A channel is its members,
  grouped by role; a private conversation is its two participants, the other
  person first. `RetroHexChat.Chat.Roster` decides who those are and in what
  order — this renders whatever it is handed, so the two kinds cannot drift into
  two lists.

  The parent stays the canonical owner of `conversation_members`: the tab-complete
  (`MenuToolbarEvents`), the nicklist context menu and several PubSub handlers read
  the materialized list. The parent keeps that list and feeds this component the
  matching delta via `send_update/2`:

    * `{:reset, users}` — conversation switch or bulk change (mode, away, rename)
    * `{:upsert, user}` — a single user joined or changed
    * `{:remove, nick}` — a single user left or was kicked

  `show_nicklist` stays on the parent (toggled from the menu/toolbar and read by
  the sidebar visibility gate); it arrives here as `visible`. The container is kept
  mounted while hidden (via a CSS class, not `:if`) so the stream is never torn
  down and rebuilt on toggle. The right-click/double-click `NicklistHook` pushes to
  the parent, which owns the context menu and reads `conversation_members` there.
  """

  alias RetroHexChat.Accounts.NickLocales
  alias RetroHexChat.Nickname
  use RetroHexChatWeb, :live_component

  import RetroHexChatWeb.Components.UI.ListStates
  import RetroHexChatWeb.Components.UI.Nicklist

  alias RetroHexChatWeb.ChatLive.Components.DialogIsland
  alias RetroHexChatWeb.Components.UI.Chat.Role

  use RetroHexChatWeb.ChatLive.Components.DialogIsland, id: "nicklist"

  # A busy channel can hold more members than anyone scrolls through, and every
  # one of them would be a DOM row. Rendering is bounded and the total is shown,
  # so a capped list never presents itself as the whole membership.
  @max_rendered 500

  @role_sections [
    %{key: :owner, stream: :owners},
    %{key: :operator, stream: :operators},
    %{key: :half_operator, stream: :half_operators},
    %{key: :voiced, stream: :voiced},
    %{key: :regular, stream: :regulars},
    %{key: :bot, stream: :bots}
  ]

  @doc "Stable DOM id for a user's stream row, keyed by the normalized nick."
  @spec dom_id(String.t()) :: String.t()
  def dom_id(nick), do: "nick-" <> Nickname.key(nick)

  @doc "Replaces the whole list (channel switch or bulk change). Returns the socket."
  @spec reset(Phoenix.LiveView.Socket.t(), [map()]) :: Phoenix.LiveView.Socket.t()
  def reset(socket, users) do
    send_update(__MODULE__, id: @id, action: {:reset, users})
    socket
  end

  @doc "Inserts or updates a single user row. Returns the socket."
  @spec upsert(Phoenix.LiveView.Socket.t(), map()) :: Phoenix.LiveView.Socket.t()
  def upsert(socket, user) do
    send_update(__MODULE__, id: @id, action: {:upsert, user})
    socket
  end

  @doc """
  Marks who is in the channel's conference. Returns the socket.

  Takes the nicknames rather than reading the summary here: the chat already
  holds it for the tab badge and the card in the conversation, and a second
  reader of the same room is how two parts of one screen come to disagree
  about it.
  """
  @spec mark_in_call(Phoenix.LiveView.Socket.t(), [String.t()]) :: Phoenix.LiveView.Socket.t()
  def mark_in_call(socket, nicks) when is_list(nicks) do
    send_update(__MODULE__, id: @id, action: {:in_call, nicks})
    socket
  end

  @doc """
  Marks who is in the middle of a Retro Games match, and which game. Returns
  the socket.

  Takes everybody playing anywhere, keyed by `Nickname.key/1`; only the people
  in the list on screen change what it draws.
  """
  @spec mark_playing(Phoenix.LiveView.Socket.t(), %{String.t() => String.t()}) ::
          Phoenix.LiveView.Socket.t()
  def mark_playing(socket, games_by_key) when is_map(games_by_key) do
    send_update(__MODULE__, id: @id, action: {:playing, games_by_key})
    socket
  end

  @doc "Removes a single user row by nick. Returns the socket."
  @spec remove(Phoenix.LiveView.Socket.t(), String.t()) :: Phoenix.LiveView.Socket.t()
  def remove(socket, nick) do
    send_update(__MODULE__, id: @id, action: {:remove, nick})
    socket
  end

  @impl true
  @spec mount(Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def mount(socket) do
    socket =
      socket
      |> assign(
        id: @id,
        available: true,
        visible: false,
        conversation_kind: :channel,
        conversation_label: nil,
        current_modes: nil,
        current_nick: nil,
        users: [],
        sections: [],
        total: 0,
        online_count: 0,
        away_count: 0,
        muted_count: 0,
        guests: [],
        guest_count: 0,
        guest_locales: %{},
        rendered_rows: [],
        row_memo: %{},
        row_context: nil,
        call_nicks: MapSet.new(),
        playing: %{},
        show_avatars: true,
        nick_color_fn: fn _nick -> nil end
      )

    socket = Enum.reduce(@role_sections, socket, &stream_role_section(&2, &1, []))
    {:ok, stream(socket, :guest_rows, [], dom_id: &guest_dom_id/1)}
  end

  # Every way the list changes ends in `sync_rows/1`: the rows are worked out
  # from the members and the markers around them, and only the rows that
  # differ from the ones on screen are streamed. One person joining a busy
  # room sends that person's row, not every row.
  @impl true
  @spec update(map(), Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def update(%{action: {:reset, users}} = assigns, socket) do
    {:ok, socket |> assign_context(assigns) |> put_users(users)}
  end

  def update(%{action: {:upsert, user}} = assigns, socket) do
    users = upsert_user(socket.assigns.users, keyed(user))
    {:ok, socket |> assign_context(assigns) |> put_sorted_users(users)}
  end

  def update(%{action: {:remove, nick}} = assigns, socket) do
    key = Nickname.key(nick)
    users = Enum.reject(socket.assigns.users, &(&1.nick_key == key))
    {:ok, socket |> assign_context(assigns) |> put_sorted_users(users)}
  end

  # Who is in the channel's conference, from the summary the chat already keeps
  # for the badge and the card.
  def update(%{action: {:in_call, nicks}} = assigns, socket) do
    wanted = MapSet.new(nicks, &Nickname.key/1)
    {:ok, socket |> assign_context(Map.put(assigns, :call_nicks, wanted)) |> sync_rows()}
  end

  # Who is playing what, from presence. A match starting anywhere on the server
  # arrives here; only a row whose marker changed is streamed again.
  def update(%{action: {:playing, games_by_key}} = assigns, socket) do
    {:ok, socket |> assign_context(Map.put(assigns, :playing, games_by_key)) |> sync_rows()}
  end

  # Portraits, colours and the viewer's own nick are drawn into each row, so a
  # change to any of them restyles the rows it touches.
  def update(assigns, socket) do
    {:ok, socket |> assign_context(assigns) |> sync_rows()}
  end

  # A list handed over whole: each member's key is worked out once, here, and
  # carried on the member from then on.
  defp put_users(socket, users) do
    put_sorted_users(socket, users |> Enum.map(&keyed/1) |> sort_users())
  end

  defp put_sorted_users(socket, users) do
    socket
    |> assign_roster(users)
    |> sync_rows()
  end

  defp keyed(user), do: Map.put(user, :nick_key, Nickname.key(user.nickname))

  # The rows on screen are the first `@max_rendered` members in roster order,
  # each grouped under its role and carrying exactly what its line draws.
  defp sync_rows(socket) do
    socket = put_row_memo(socket)
    rows = socket.assigns.rendered_rows_next
    shown = socket.assigns.rendered_rows

    cond do
      rows == shown ->
        socket

      shown == [] or disjoint?(rows, shown) ->
        socket |> reset_role_streams(rows) |> assign(rendered_rows: rows)

      true ->
        socket |> stream_row_changes(shown, rows) |> assign(rendered_rows: rows)
    end
  end

  # Each member's row is kept, by the member, for as long as what every row
  # draws from — the reader's own nick, who is in the call, who is playing,
  # the colours, the portraits — stays the same: a member arriving builds one
  # row, not the whole list's.
  defp put_row_memo(socket) do
    assigns = socket.assigns

    context =
      {assigns.current_nick, assigns.call_nicks, assigns.playing, assigns.nick_color_fn,
       assigns.show_avatars}

    memo = if context == assigns.row_context, do: assigns.row_memo, else: %{}
    current_key = if is_binary(assigns.current_nick), do: Nickname.key(assigns.current_nick)

    rows =
      assigns.users
      |> Enum.take(@max_rendered)
      |> Enum.map(fn user ->
        {user, Map.get_lazy(memo, user, fn -> row(user, assigns, current_key) end)}
      end)

    assign(socket,
      row_memo: Map.new(rows),
      row_context: context,
      rendered_rows_next: Enum.map(rows, &elem(&1, 1))
    )
  end

  defp row(user, assigns, current_key) do
    key = user.nick_key

    %{
      id: "nick-" <> key,
      section: Role.key(Map.get(user, :role, :regular)),
      nickname: user.nickname,
      role: Map.get(user, :role, :normal),
      status: row_status(user),
      muted: Map.get(user, :muted, false),
      current: key == current_key,
      in_call: MapSet.member?(assigns.call_nicks, key),
      playing_game: Map.get(assigns.playing, key),
      nick_color: assigns.nick_color_fn.(user.nickname),
      avatar: assigns.show_avatars && Map.get(user, :avatar),
      locale: Map.get(user, :locale)
    }
  end

  defp disjoint?(rows, shown) do
    ids = MapSet.new(shown, & &1.id)
    not Enum.any?(rows, &MapSet.member?(ids, &1.id))
  end

  # Rows that left (or moved to another role) are deleted first; then the new
  # and moved rows are inserted at their place in their section, in order, and
  # a row that only changed is replaced where it stands.
  defp stream_row_changes(socket, shown, rows) do
    before = Map.new(shown, &{&1.id, &1})
    now = Map.new(rows, &{&1.id, &1})

    socket =
      Enum.reduce(shown, socket, fn old, acc ->
        case Map.get(now, old.id) do
          %{section: section} when section == old.section ->
            acc

          _gone_or_moved ->
            stream_delete_by_dom_id(acc, section_stream(old.section), old.id)
        end
      end)

    rows
    |> Enum.group_by(& &1.section)
    |> Enum.reduce(socket, fn {section, section_rows}, acc ->
      section_rows
      |> Enum.with_index()
      |> Enum.reduce(acc, &stream_row(&2, &1, section, before))
    end)
  end

  # A row unchanged is left alone; changed in its section, replaced where it
  # stands; new or come from another section, inserted at its place.
  defp stream_row(socket, {row, at}, section, before) do
    case Map.get(before, row.id) do
      ^row -> socket
      %{section: ^section} -> stream_insert(socket, section_stream(section), row)
      _new_or_moved -> stream_insert(socket, section_stream(section), row, at: at)
    end
  end

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    assigns =
      assign(assigns,
        max_rendered: @max_rendered,
        variant: if(assigns.conversation_kind == :private, do: "pm", else: "channel")
      )

    ~H"""
    <div id={"#{@id}-mount"} class="flex h-full shrink-0">
      <.nicklist_sidebar
        available={@available}
        visible={@visible}
        on_backdrop="toggle_nicklist"
        on_toggle="toggle_nicklist"
        id="nicklist-users"
        phx-hook="NicklistHook"
      >
        <:rail>
          <.nicklist_rail
            expanded={@visible}
            variant={@variant}
            label={@conversation_label}
            total={@total}
            online_count={@online_count}
            away_count={@away_count}
            muted_count={@muted_count}
            sections={@sections}
            on_toggle="toggle_nicklist"
          />
        </:rail>
        <.nicklist_header
          variant={@variant}
          label={@conversation_label}
          total={@total}
          modes={@current_modes}
          on_close="toggle_nicklist"
        />
        <.nicklist_status_strip
          online_count={@online_count}
          away_count={@away_count}
          muted_count={@muted_count}
        />
        <.nicklist_body>
          <.nicklist_section
            :for={section <- @sections}
            role={section.key}
            label={section.label}
            count={section.count}
          >
            <div
              id={"nicklist-users-#{Role.slug(section.key)}"}
              class="contents"
              phx-update="stream"
            >
              <.nicklist_item
                :for={{dom_id, row} <- stream_rows(@streams, section.stream)}
                id={dom_id}
                nick={row.nickname}
                role={row.role}
                status={row.status}
                muted={row.muted}
                current={row.current}
                in_call={row.in_call}
                playing_game={row.playing_game}
                nick_color={row.nick_color}
                avatar={row.avatar}
                locale={row.locale}
                data-nick={row.nickname}
              />
            </div>
          </.nicklist_section>
          <.list_count_strip shown={min(@total, @max_rendered)} total={@total} />
          <.nicklist_guests
            :if={@variant == "channel"}
            rows={@streams.guest_rows}
            count={@guest_count}
            current={@current_nick}
          />
          <.list_count_strip
            :if={@variant == "channel"}
            shown={min(@guest_count, @max_rendered)}
            total={@guest_count}
          />
        </.nicklist_body>
      </.nicklist_sidebar>
    </div>
    """
  end

  # What the parent sent, else what was there; the two derived keys are worked
  # out against what was there before.
  defp assign_context(socket, assigns) do
    socket = sync_guests(socket, assigns)
    derived = %{call_nicks: normalize_call_nicks(assigns, socket)}

    known =
      DialogIsland.known(socket, assigns, [
        :available,
        :visible,
        :conversation_kind,
        :conversation_label,
        :current_modes,
        :current_nick,
        :nick_color_fn,
        :show_avatars
      ])

    assign(socket, Map.merge(known, derived))
  end

  # The visitors arrive one at a time and the rows follow them: only the guest
  # names that came or went are streamed, and only a newcomer's flag is asked
  # of the guest registry. A room switch is a new list, drawn whole. Like the
  # members, at most `@max_rendered` of them are rows — the first in name
  # order — and the count says how many there are.
  defp sync_guests(socket, %{guests: all}) when is_list(all) do
    socket = assign(socket, guest_count: length(all))
    guests = Enum.take(all, @max_rendered)
    known = socket.assigns.guests

    if guests == known do
      socket
    else
      before = MapSet.new(known)
      now = MapSet.new(guests)
      arrived = Enum.reject(guests, &MapSet.member?(before, &1))
      left = Enum.reject(known, &MapSet.member?(now, &1))

      locales =
        socket.assigns.guest_locales
        |> Map.drop(left)
        |> Map.merge(NickLocales.for_nicks(arrived))

      socket = assign(socket, guests: guests, guest_locales: locales)

      if known == [] or MapSet.disjoint?(before, now),
        do: stream(socket, :guest_rows, Enum.map(guests, &guest_row(&1, locales)), reset: true),
        else: stream_guest_changes(socket, guests, arrived, left, locales)
    end
  end

  defp sync_guests(socket, _assigns), do: socket

  defp stream_guest_changes(socket, guests, arrived, left, locales) do
    socket =
      Enum.reduce(left, socket, &stream_delete_by_dom_id(&2, :guest_rows, guest_dom_id(&1)))

    at = guests |> Enum.with_index() |> Map.new()

    arrived
    |> Enum.sort_by(&Map.fetch!(at, &1))
    |> Enum.reduce(socket, fn guest, acc ->
      stream_insert(acc, :guest_rows, guest_row(guest, locales), at: Map.fetch!(at, guest))
    end)
  end

  defp guest_row(guest, locales), do: %{nickname: guest, locale: Map.get(locales, guest)}

  defp guest_dom_id(%{nickname: guest}), do: guest_dom_id(guest)
  defp guest_dom_id(guest) when is_binary(guest), do: "guest-" <> Nickname.key(guest)

  # Normalised on the way in, once. The summary spells a nickname the way its
  # owner typed it and the rows are keyed by the downcased form; matching them
  # at render time is how the marker comes to be right for `bob` and wrong for
  # `Bob`.
  defp normalize_call_nicks(assigns, socket) do
    case Map.get(assigns, :call_nicks) do
      nil -> socket.assigns.call_nicks
      nicks -> MapSet.new(nicks, &Nickname.key/1)
    end
  end

  defp assign_roster(socket, users) do
    section_counts = section_counts(users)
    kind = socket.assigns.conversation_kind

    sections =
      @role_sections
      |> Enum.map(fn section ->
        section
        |> Map.put(:label, section_label(section.key, kind))
        |> Map.put(:count, Map.get(section_counts, section.key, 0))
      end)

    # Every section, every time. The empty ones hide themselves; dropping
    # them here would take their stream containers out of the DOM.

    assign(socket,
      users: users,
      sections: sections,
      total: length(users),
      online_count: Enum.count(users, &online?/1),
      away_count: Enum.count(users, &Map.get(&1, :away, false)),
      muted_count: Enum.count(users, &Map.get(&1, :muted, false))
    )
  end

  # A channel member is present by virtue of being in the channel; the other
  # person in a private conversation may simply not be connected.
  defp online?(user), do: Map.get(user, :online, true) and not Map.get(user, :away, false)

  defp row_status(user) do
    cond do
      not Map.get(user, :online, true) -> "offline"
      Map.get(user, :away, false) -> "away"
      true -> "online"
    end
  end

  defp reset_role_streams(socket, rows) do
    by_section = Enum.group_by(rows, & &1.section)

    Enum.reduce(@role_sections, socket, fn section, acc ->
      stream_role_section(acc, section, Map.get(by_section, section.key, []), reset: true)
    end)
  end

  defp stream_role_section(socket, section, rows, opts \\ []) do
    stream(socket, section.stream, rows, Keyword.merge([dom_id: & &1.id], opts))
  end

  defp section_stream(key) do
    Enum.find_value(@role_sections, fn section -> section.key == key && section.stream end)
  end

  defp section_counts(users) do
    Enum.reduce(users, %{}, fn user, acc ->
      Map.update(acc, Role.key(Map.get(user, :role, :regular)), 1, &(&1 + 1))
    end)
  end

  defp stream_rows(streams, stream_name), do: Map.get(streams, stream_name, [])

  # The member's place in the order, among members already in it: by rank,
  # then name, as `sort_users/1` puts them.
  defp upsert_user(users, user) do
    others = Enum.reject(users, &(&1.nick_key == user.nick_key))
    {before, rest} = Enum.split_while(others, &(sort_key(&1) <= sort_key(user)))
    before ++ [user | rest]
  end

  # The roster ranks its members — by role in a channel, by who the conversation
  # is with in a private one — and a single-row upsert has to land in the same
  # order the full load produced.
  defp sort_users(users), do: Enum.sort_by(users, &sort_key/1)

  defp sort_key(user),
    do: {Map.get(user, :rank) || role_rank(Map.get(user, :role, :regular)), user.nick_key}

  defp role_rank(:owner), do: 0
  defp role_rank(:operator), do: 1
  defp role_rank(:half_operator), do: 2
  defp role_rank(:voiced), do: 3
  defp role_rank(:regular), do: 4
  defp role_rank(:bot), do: 5
  defp role_rank(role), do: role |> Role.key() |> role_rank()

  # A private conversation has no channel roles to group by: everyone in it is
  # simply one of the two people talking.
  defp section_label(:regular, :private), do: dgettext("chat", "Participants")
  defp section_label(role, _kind), do: section_label(role)

  defp section_label(:owner), do: dgettext("chat", "Owner")
  defp section_label(:operator), do: dgettext("chat", "Operator")
  defp section_label(:half_operator), do: dgettext("chat", "Half-Op")
  defp section_label(:voiced), do: dgettext("chat", "Voiced")
  defp section_label(:bot), do: dgettext("chat", "Bot")
  defp section_label(:regular), do: dgettext("chat", "Users")
end
