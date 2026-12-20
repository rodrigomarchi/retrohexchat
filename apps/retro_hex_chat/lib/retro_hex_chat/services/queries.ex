defmodule RetroHexChat.Services.Queries do
  @moduledoc "Database queries for NickServ and ChanServ services."
  use Gettext, backend: RetroHexChat.Gettext

  import Ecto.Query
  import RetroHexChat.Nickname, only: [key_of: 1, matches: 2]

  alias RetroHexChat.Nickname
  alias RetroHexChat.Page
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.AccessListEntry
  alias RetroHexChat.Services.Ban
  alias RetroHexChat.Services.BanException
  alias RetroHexChat.Services.ChannelWelcomeMessage
  alias RetroHexChat.Services.InviteException
  alias RetroHexChat.Services.RegisteredChannel
  alias RetroHexChat.Services.RegisteredNick
  alias RetroHexChat.Services.ServerSetting
  alias RetroHexChat.Services.SettingsCache

  # Curated lists grow only when an operator adds an entry, never from traffic.
  # The bound exists so the query cannot be unbounded, not to stop anyone.
  @max_curated 500

  # ── Nick functions ──────────────────────────────────────────

  @spec insert_registered_nick(String.t(), String.t()) ::
          {:ok, RegisteredNick.t()} | {:error, Ecto.Changeset.t()}
  def insert_registered_nick(nickname, password) do
    %RegisteredNick{}
    |> RegisteredNick.registration_changeset(%{nickname: nickname, password: password})
    |> Repo.insert()
  end

  @spec find_by_nickname(String.t()) :: RegisteredNick.t() | nil
  def find_by_nickname(nickname) do
    Repo.one(from n in RegisteredNick, where: matches(n.nickname, nickname))
  end

  @spec get_nickname_by_id(integer() | nil) :: String.t() | nil
  def get_nickname_by_id(nil), do: nil

  def get_nickname_by_id(id) do
    from(n in RegisteredNick, where: n.id == ^id, select: n.nickname)
    |> Repo.one()
  end

  @doc "The nicknames of these registered ids, keyed by id, in one query."
  @spec nicknames_by_ids([integer()]) :: %{integer() => String.t()}
  def nicknames_by_ids([]), do: %{}

  def nicknames_by_ids(ids) do
    from(n in RegisteredNick, where: n.id in ^ids, select: {n.id, n.nickname})
    |> Repo.all()
    |> Map.new()
  end

  @doc "Whether `id` is a registered nickname's (nil never is)."
  @spec registered_id?(integer() | nil) :: boolean()
  def registered_id?(nil), do: false
  def registered_id?(id), do: Repo.exists?(from(n in RegisteredNick, where: n.id == ^id))

  @spec delete_registered_nick(RegisteredNick.t()) ::
          {:ok, RegisteredNick.t()} | {:error, Ecto.Changeset.t()}
  def delete_registered_nick(%RegisteredNick{} = nick) do
    Repo.delete(nick)
  end

  @spec update_last_seen(RegisteredNick.t()) ::
          {:ok, RegisteredNick.t()} | {:error, Ecto.Changeset.t()}
  def update_last_seen(%RegisteredNick{} = nick) do
    nick
    |> RegisteredNick.changeset(%{last_seen_at: DateTime.utc_now()})
    |> Repo.update()
  end

  @spec update_last_seen_by_nickname(String.t()) :: :ok
  def update_last_seen_by_nickname(nickname) do
    case find_by_nickname(nickname) do
      nil -> :ok
      nick -> update_last_seen(nick)
    end

    :ok
  end

  @spec expired_nick_count(pos_integer()) :: non_neg_integer()
  def expired_nick_count(days), do: expired_nick_count(days, DateTime.utc_now())

  @spec expired_nick_count(pos_integer(), DateTime.t()) :: non_neg_integer()
  def expired_nick_count(days, %DateTime{} = now), do: expired_nick_count(days, now, [])

  @spec expired_nick_count(pos_integer(), DateTime.t(), [String.t()]) :: non_neg_integer()
  def expired_nick_count(days, %DateTime{} = now, protected_nicks) do
    days
    |> expired_nick_query(now)
    |> exclude_protected_nicks(protected_nicks)
    |> select([n], count(n.id))
    |> Repo.one()
  end

  @spec list_expired_nicknames(pos_integer()) :: [String.t()]
  def list_expired_nicknames(days), do: list_expired_nicknames(days, DateTime.utc_now())

  @spec list_expired_nicknames(pos_integer(), DateTime.t()) :: [String.t()]
  def list_expired_nicknames(days, %DateTime{} = now), do: list_expired_nicknames(days, now, [])

  @spec list_expired_nicknames(pos_integer(), DateTime.t(), [String.t()]) :: [String.t()]
  def list_expired_nicknames(days, %DateTime{} = now, protected_nicks) do
    days
    |> expired_nick_query(now)
    |> exclude_protected_nicks(protected_nicks)
    |> select([n], n.nickname)
    |> Repo.all()
  end

  @spec purge_expired_nicks(pos_integer(), [String.t()]) :: {non_neg_integer(), [String.t()]}
  def purge_expired_nicks(days, protected_nicks) do
    purge_expired_nicks(days, protected_nicks, DateTime.utc_now())
  end

  @spec purge_expired_nicks(pos_integer(), [String.t()], DateTime.t()) ::
          {non_neg_integer(), [String.t()]}
  def purge_expired_nicks(days, protected_nicks, %DateTime{} = now) do
    purge_expired_nicks(days, protected_nicks, now, nil)
  end

  @spec purge_expired_nicks(pos_integer(), [String.t()], DateTime.t(), [String.t()] | nil) ::
          {non_neg_integer(), [String.t()]}
  def purge_expired_nicks(days, protected_nicks, %DateTime{} = now, nicknames) do
    nicknames = nicknames || list_expired_nicknames(days, now, protected_nicks)

    {count, _} =
      days
      |> expired_nick_query(now)
      |> exclude_protected_nicks(protected_nicks)
      |> where([n], n.nickname in ^nicknames)
      |> Repo.delete_all()

    {count, nicknames}
  end

  defp expired_nick_query(days, now) do
    cutoff = DateTime.add(now, -days, :day)

    from(n in RegisteredNick,
      where: n.last_seen_at < ^cutoff
    )
  end

  defp exclude_protected_nicks(query, []), do: query

  defp exclude_protected_nicks(query, protected_nicks) do
    keys = Enum.map(protected_nicks, &Nickname.key/1)
    where(query, [n], key_of(n.nickname) not in ^keys)
  end

  # ── Channel registration ────────────────────────────────────

  @spec insert_registered_channel(String.t(), String.t()) ::
          {:ok, RegisteredChannel.t()} | {:error, Ecto.Changeset.t()}
  def insert_registered_channel(name, founder_nickname) do
    %RegisteredChannel{}
    |> RegisteredChannel.changeset(%{name: name, founder_nickname: founder_nickname})
    |> Repo.insert()
  end

  @spec find_registered_channel(String.t()) :: RegisteredChannel.t() | nil
  def find_registered_channel(name) do
    Repo.get_by(RegisteredChannel, name: name)
  end

  @spec delete_registered_channel(RegisteredChannel.t()) ::
          {:ok, RegisteredChannel.t()} | {:error, Ecto.Changeset.t()}
  def delete_registered_channel(%RegisteredChannel{} = channel) do
    Repo.delete(channel)
  end

  @doc """
  Writes back the settings a registered channel is expected to keep.

  Registration stores who founded the room; what the room *is* — its topic and
  its modes — changes afterwards, and `Channels.Queries.load_persisted_state/1`
  reads all of it back when the channel's process starts again. Without this
  write that read finds the columns as the insert left them, and a registered
  channel comes back with no topic and no modes.
  """
  @spec update_registered_channel_settings(String.t(), keyword()) :: :ok
  def update_registered_channel_settings(channel_name, settings) do
    from(c in RegisteredChannel, where: c.name == ^channel_name)
    |> Repo.update_all(set: settings)

    :ok
  end

  @spec touch_channel_activity(String.t()) :: :ok
  def touch_channel_activity(channel_name) do
    from(c in RegisteredChannel, where: c.name == ^channel_name)
    |> Repo.update_all(set: [last_activity_at: DateTime.utc_now()])

    :ok
  end

  @spec expired_channel_count(pos_integer()) :: non_neg_integer()
  @spec expired_channel_count(pos_integer(), DateTime.t()) :: non_neg_integer()
  def expired_channel_count(days, now \\ DateTime.utc_now()) do
    days
    |> expired_channel_query(now)
    |> select([c], count(c.id))
    |> Repo.one()
  end

  @spec list_expired_channel_names(pos_integer()) :: [String.t()]
  @spec list_expired_channel_names(pos_integer(), DateTime.t()) :: [String.t()]
  def list_expired_channel_names(days, now \\ DateTime.utc_now()) do
    days
    |> expired_channel_query(now)
    |> select([c], c.name)
    |> Repo.all()
  end

  @spec purge_expired_channels(pos_integer()) :: {non_neg_integer(), [String.t()]}
  def purge_expired_channels(days), do: purge_expired_channels(days, DateTime.utc_now())

  @spec purge_expired_channels(pos_integer(), DateTime.t()) :: {non_neg_integer(), [String.t()]}
  def purge_expired_channels(days, %DateTime{} = now), do: purge_expired_channels(days, now, nil)

  @spec purge_expired_channels(pos_integer(), DateTime.t(), [String.t()] | nil) ::
          {non_neg_integer(), [String.t()]}
  def purge_expired_channels(days, %DateTime{} = now, names) do
    names = names || list_expired_channel_names(days, now)

    {count, _} =
      days
      |> expired_channel_query(now)
      |> where([c], c.name in ^names)
      |> Repo.delete_all()

    {count, names}
  end

  defp expired_channel_query(days, now) do
    cutoff = DateTime.add(now, -days, :day)

    from(c in RegisteredChannel,
      where: c.last_activity_at < ^cutoff and not c.system
    )
  end

  @doc """
  Every registered channel, newest activity first.

  The directory is built from the running channels, so a room nobody has joined
  since the node started does not exist for whoever arrives next — and a node
  restarts on every deploy. This is the other half: what the server knows about
  a channel when nothing is holding it open, plus the one fact a running
  channel does not keep in memory, which is when it was last used.

  The filter runs in the database rather than over a materialised list: this
  table can be large while the live directory is small.
  """
  @spec list_registered_channels(keyword()) :: [
          %{
            name: String.t(),
            topic: String.t() | nil,
            locale: String.t() | nil,
            category: String.t() | nil,
            modes: String.t(),
            last_activity_at: DateTime.t()
          }
        ]
  def list_registered_channels(opts \\ []) do
    RegisteredChannel
    |> match_search(Keyword.get(opts, :search))
    |> only_names(Keyword.get(opts, :only))
    |> exclude_names(Keyword.get(opts, :exclude))
    |> order_by([c], desc: c.last_activity_at, asc: c.name)
    |> limit(^Keyword.get(opts, :limit, 500))
    |> select([c], %{
      name: c.name,
      topic: c.topic,
      locale: c.locale,
      category: c.category,
      modes: c.modes,
      last_activity_at: c.last_activity_at
    })
    |> Repo.all()
  end

  # The names to leave out travel into the WHERE rather than being dropped
  # afterwards: a row removed after `limit` has already spent a slot, so the
  # caller asks for 500 and is handed fewer with no way to tell why.
  @doc """
  The registered rows for exactly these names, however many there are.

  Its caller already knows the names and wants what only the table can answer,
  so this takes no limit: capping a lookup by name would silently drop rows the
  caller is holding.
  """
  @spec list_registered_channels_by_name([String.t()]) :: [
          %{
            name: String.t(),
            topic: String.t() | nil,
            modes: String.t(),
            last_activity_at: DateTime.t()
          }
        ]
  def list_registered_channels_by_name([]), do: []

  def list_registered_channels_by_name(names) when is_list(names) do
    from(c in RegisteredChannel,
      where: c.name in ^names,
      select: %{
        name: c.name,
        topic: c.topic,
        modes: c.modes,
        last_activity_at: c.last_activity_at
      }
    )
    |> Repo.all()
  end

  defp only_names(queryable, nil), do: queryable

  defp only_names(queryable, names) when is_list(names),
    do: where(queryable, [c], c.name in ^names)

  defp exclude_names(queryable, nil), do: queryable
  defp exclude_names(queryable, []), do: queryable

  defp exclude_names(queryable, names) when is_list(names),
    do: where(queryable, [c], c.name not in ^names)

  defp match_search(queryable, nil), do: queryable

  defp match_search(queryable, term) when is_binary(term) do
    case String.trim(term) do
      "" ->
        queryable

      trimmed ->
        pattern = Repo.contains_pattern(trimmed)

        where(
          queryable,
          [c],
          ilike(c.name, ^pattern) or ilike(coalesce(c.topic, ""), ^pattern)
        )
    end
  end

  @spec list_channels_for_founder(String.t()) :: [String.t()]
  def list_channels_for_founder(nickname) do
    from(c in RegisteredChannel,
      where: matches(c.founder_nickname, nickname),
      select: c.name
    )
    |> Repo.all()
  end

  @spec update_channel_founder(String.t(), String.t()) :: :ok
  def update_channel_founder(channel_name, new_founder) do
    from(c in RegisteredChannel, where: c.name == ^channel_name)
    |> Repo.update_all(set: [founder_nickname: new_founder])

    :ok
  end

  @spec find_next_successor(String.t()) :: AccessListEntry.t() | nil
  def find_next_successor(channel_name) do
    rank_order = ["sop", "aop", "vop"]

    from(a in AccessListEntry,
      where: a.channel_name == ^channel_name and a.level != "founder",
      where: a.level in ^rank_order,
      order_by: [asc: fragment("array_position(ARRAY['sop','aop','vop'], ?)", a.level)],
      order_by: [asc: a.inserted_at],
      limit: 1
    )
    |> Repo.one()
  end

  @spec remove_access_for_nick(String.t()) :: non_neg_integer()
  def remove_access_for_nick(nickname) do
    {count, _} =
      from(a in AccessListEntry, where: matches(a.nickname, nickname))
      |> Repo.delete_all()

    count
  end

  # ── Access list ─────────────────────────────────────────────

  @spec add_access(String.t(), String.t(), String.t(), String.t()) ::
          {:ok, AccessListEntry.t()} | {:error, Ecto.Changeset.t()}
  def add_access(channel_name, nickname, level, added_by) do
    %AccessListEntry{}
    |> AccessListEntry.changeset(%{
      channel_name: channel_name,
      nickname: nickname,
      level: level,
      added_by: added_by
    })
    |> Repo.insert()
  end

  @spec remove_access(String.t(), String.t()) :: :ok | {:error, :not_found}
  def remove_access(channel_name, nickname),
    do: remove_for_nick(AccessListEntry, :nickname, channel_name, nickname)

  @doc """
  A channel's access list, by level.

  Bounded rather than paginated: the sort key is `level`, which changes whenever
  an operator promotes or demotes someone, and a keyset cursor over a mutable
  sort key lets rows move between pages — an entry could be skipped entirely
  while paging. The list is also curated, entry by entry, by operators.
  """
  @spec list_access(String.t()) :: [AccessListEntry.t()]
  def list_access(channel_name) do
    from(a in AccessListEntry,
      where: a.channel_name == ^channel_name,
      order_by: a.level,
      limit: @max_curated
    )
    |> Repo.all()
  end

  @spec find_access(String.t(), String.t()) :: AccessListEntry.t() | nil
  def find_access(channel_name, nickname) do
    from(a in AccessListEntry,
      where: a.channel_name == ^channel_name and matches(a.nickname, nickname)
    )
    |> Repo.one()
  end

  # ── Bans ────────────────────────────────────────────────────

  @spec add_ban(String.t(), String.t(), String.t(), String.t() | nil) ::
          {:ok, Ban.t()} | {:error, Ecto.Changeset.t()}
  def add_ban(channel_name, nickname, banned_by, reason \\ nil) do
    %Ban{}
    |> Ban.changeset(%{
      channel_name: channel_name,
      banned_nickname: nickname,
      banned_by: banned_by,
      reason: reason
    })
    |> Repo.insert(
      on_conflict: :nothing,
      conflict_target: {:unsafe_fragment, "(channel_name, lower(banned_nickname))"}
    )
  end

  @spec remove_ban(String.t(), String.t()) :: :ok | {:error, :not_found}
  def remove_ban(channel_name, nickname),
    do: remove_for_nick(Ban, :banned_nickname, channel_name, nickname)

  @doc """
  **Every** ban on a channel, for enforcement and cleanup.

  Not paginated: this feeds the channel server's state, which decides who is
  refused at join, and the expiry routines, which must see every row to clean
  up. A page here would silently stop enforcing every ban past the page size.

  There is deliberately no paginated sibling for a screen to call. Bans are only
  written here for **registered** channels, so this table is a partial record and
  the channel process's own set of masks is the authority for what a moderator
  sees. Channel Central renders that set, capped and disclosed — a paginated
  query over these rows would show nothing at all on an unregistered channel.
  """
  @spec all_bans(String.t()) :: [Ban.t()]
  def all_bans(channel_name) do
    from(b in Ban, where: b.channel_name == ^channel_name, order_by: [desc: b.id])
    |> Repo.all()
  end

  @doc """
  Every access entry on a channel, for enforcement and cleanup. See `all_bans/1`.
  """
  @spec all_access(String.t()) :: [AccessListEntry.t()]
  def all_access(channel_name) do
    from(a in AccessListEntry, where: a.channel_name == ^channel_name, order_by: a.level)
    |> Repo.all()
  end

  @doc "Every ban exception on a channel, for enforcement and cleanup. See `all_bans/1`."
  @spec all_ban_exceptions(String.t()) :: [BanException.t()]
  def all_ban_exceptions(channel_name) do
    from(e in BanException, where: e.channel_name == ^channel_name, order_by: e.inserted_at)
    |> Repo.all()
  end

  @doc "Every invite exception on a channel, for enforcement and cleanup. See `all_bans/1`."
  @spec all_invite_exceptions(String.t()) :: [InviteException.t()]
  def all_invite_exceptions(channel_name) do
    from(e in InviteException, where: e.channel_name == ^channel_name, order_by: e.inserted_at)
    |> Repo.all()
  end

  # ── Ban exceptions ────────────────────────────────────────

  @spec add_ban_exception(String.t(), String.t(), String.t()) ::
          {:ok, BanException.t()} | {:error, Ecto.Changeset.t()}
  def add_ban_exception(channel_name, nickname, added_by) do
    %BanException{}
    |> BanException.changeset(%{
      channel_name: channel_name,
      nickname: nickname,
      added_by: added_by
    })
    |> Repo.insert()
  end

  @spec remove_ban_exception(String.t(), String.t()) :: :ok | {:error, :not_found}
  def remove_ban_exception(channel_name, nickname),
    do: remove_for_nick(BanException, :nickname, channel_name, nickname)

  @doc "A channel's ban exceptions. Curated by operators, so bounded."
  @spec list_ban_exceptions(String.t()) :: [BanException.t()]
  def list_ban_exceptions(channel_name), do: list_curated(BanException, channel_name)

  # ── Invite exceptions ─────────────────────────────────────

  @spec add_invite_exception(String.t(), String.t(), String.t()) ::
          {:ok, InviteException.t()} | {:error, Ecto.Changeset.t()}
  def add_invite_exception(channel_name, nickname, added_by) do
    %InviteException{}
    |> InviteException.changeset(%{
      channel_name: channel_name,
      nickname: nickname,
      added_by: added_by
    })
    |> Repo.insert()
  end

  @spec remove_invite_exception(String.t(), String.t()) :: :ok | {:error, :not_found}
  def remove_invite_exception(channel_name, nickname),
    do: remove_for_nick(InviteException, :nickname, channel_name, nickname)

  @doc "A channel's invite exceptions. Curated by operators, so bounded."
  @spec list_invite_exceptions(String.t()) :: [InviteException.t()]
  def list_invite_exceptions(channel_name), do: list_curated(InviteException, channel_name)

  # One person's row on one channel's list, gone; `:not_found` when they had none.
  defp remove_for_nick(schema, field, channel_name, nickname) do
    from(r in schema,
      where: r.channel_name == ^channel_name and matches(field(r, ^field), nickname)
    )
    |> Repo.delete_all()
    |> case do
      {1, _} -> :ok
      {0, _} -> {:error, :not_found}
    end
  end

  # A list operators curate by hand, oldest entry first, bounded.
  defp list_curated(schema, channel_name) do
    from(r in schema,
      where: r.channel_name == ^channel_name,
      order_by: r.inserted_at,
      limit: @max_curated
    )
    |> Repo.all()
  end

  # ── Admin queries ────────────────────────────────────────

  @doc """
  One page of registered nicks, alphabetical.

  Carries the total matching the same filter, so a caller that shows a count
  reports how many exist rather than how many happened to fit on the page — the
  admin user list used to print the page size as if it were the total.
  """
  @spec list_registered_nicks(keyword()) :: Page.t()
  def list_registered_nicks(opts \\ []) do
    search = Keyword.get(opts, :search)
    limit = Keyword.get(opts, :limit, 100)

    query = maybe_search_nick(RegisteredNick, search)

    page =
      query
      |> maybe_after_nick(Keyword.get(opts, :cursor))
      |> order_by([n], asc: n.nickname)
      |> limit(^Page.limit_with_lookahead(limit))
      |> Repo.all()
      |> Page.new(limit, & &1.nickname)

    Page.with_total(page, Repo.aggregate(query, :count))
  end

  @spec count_registered_nicks() :: non_neg_integer()
  def count_registered_nicks do
    Repo.aggregate(RegisteredNick, :count)
  end

  @spec update_password_hash(String.t(), String.t()) ::
          {:ok, RegisteredNick.t()} | {:error, :not_found}
  def update_password_hash(nickname, new_hash) do
    case find_by_nickname(nickname) do
      nil ->
        {:error, :not_found}

      nick ->
        nick
        |> Ecto.Changeset.change(password_hash: new_hash)
        |> Repo.update()
    end
  end

  # Alphabetical keyset: the cursor is the last nickname on the page.
  defp maybe_after_nick(query, nil), do: query
  defp maybe_after_nick(query, cursor), do: where(query, [n], n.nickname > ^cursor)

  defp maybe_search_nick(query, nil), do: query

  defp maybe_search_nick(query, search) do
    pattern = Repo.contains_pattern(search)
    where(query, [n], ilike(n.nickname, ^pattern))
  end

  # ── Server settings ──────────────────────────────────────

  @spec get_setting(String.t()) :: String.t() | nil
  def get_setting(key) do
    SettingsCache.fetch(key, fn ->
      case Repo.get_by(ServerSetting, key: key) do
        nil -> nil
        setting -> setting.value
      end
    end)
  end

  @spec upsert_setting(String.t(), String.t() | nil, String.t()) ::
          {:ok, ServerSetting.t()} | {:error, Ecto.Changeset.t()}
  def upsert_setting(key, value, updated_by) do
    written =
      case Repo.get_by(ServerSetting, key: key) do
        nil ->
          %ServerSetting{}
          |> ServerSetting.changeset(%{key: key, value: value, updated_by: updated_by})
          |> Repo.insert()

        existing ->
          existing
          |> ServerSetting.changeset(%{value: value, updated_by: updated_by})
          |> Repo.update()
      end

    with {:ok, setting} <- written, do: SettingsCache.put(key, setting.value)
    written
  end

  @doc "Every server setting, by key. Curated by admins, so bounded."
  @spec list_settings() :: [ServerSetting.t()]
  def list_settings do
    from(s in ServerSetting, order_by: s.key, limit: @max_curated) |> Repo.all()
  end

  @spec delete_setting(String.t()) :: :ok
  def delete_setting(key) do
    from(s in ServerSetting, where: s.key == ^key)
    |> Repo.delete_all()

    :ok
  end

  # ── Channel welcome messages ─────────────────────────────

  @spec get_welcome_message(String.t()) :: ChannelWelcomeMessage.t() | nil
  def get_welcome_message(channel_name) do
    Repo.get_by(ChannelWelcomeMessage, channel_name: channel_name)
  end

  @spec upsert_welcome_message(String.t(), String.t(), String.t()) ::
          {:ok, ChannelWelcomeMessage.t()} | {:error, Ecto.Changeset.t()}
  def upsert_welcome_message(channel_name, message, set_by) do
    case Repo.get_by(ChannelWelcomeMessage, channel_name: channel_name) do
      nil ->
        %ChannelWelcomeMessage{}
        |> ChannelWelcomeMessage.changeset(%{
          channel_name: channel_name,
          message: message,
          set_by: set_by
        })
        |> Repo.insert()

      existing ->
        existing
        |> ChannelWelcomeMessage.changeset(%{message: message, set_by: set_by})
        |> Repo.update()
    end
  end

  @spec delete_welcome_message(String.t()) :: :ok
  def delete_welcome_message(channel_name) do
    from(w in ChannelWelcomeMessage, where: w.channel_name == ^channel_name)
    |> Repo.delete_all()

    :ok
  end

  # ── Channel records ──────────────────────────────────────

  @type purged_channel_records :: %{
          access_removed: non_neg_integer(),
          bans_removed: non_neg_integer(),
          ban_exceptions_removed: non_neg_integer(),
          invite_exceptions_removed: non_neg_integer(),
          welcome_messages_removed: non_neg_integer()
        }

  @doc """
  Deletes every row a registration kept for a channel: access entries, bans,
  ban and invite exceptions, and the welcome message. Every way a registration
  ends (a founder's drop, an admin's drop, an expiry) goes through here, so
  none of them leaves rows behind. The registered channel row itself is left
  to the caller.
  """
  @spec purge_channel_records(String.t()) :: purged_channel_records()
  def purge_channel_records(channel_name) do
    %{
      access_removed: delete_for_channel(AccessListEntry, channel_name),
      bans_removed: delete_for_channel(Ban, channel_name),
      ban_exceptions_removed: delete_for_channel(BanException, channel_name),
      invite_exceptions_removed: delete_for_channel(InviteException, channel_name),
      welcome_messages_removed: delete_for_channel(ChannelWelcomeMessage, channel_name)
    }
  end

  defp delete_for_channel(schema, channel_name) do
    {count, _} =
      from(r in schema, where: r.channel_name == ^channel_name)
      |> Repo.delete_all()

    count
  end
end
