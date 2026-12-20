defmodule RetroHexChat.GroupCall.Queries do
  @moduledoc """
  Database queries for persisted group call lifecycle records.
  """

  alias RetroHexChat.Nickname

  import Ecto.Query

  alias RetroHexChat.GroupCall.Schema.{Participant, Room, Track}
  alias RetroHexChat.Repo
  alias RetroHexChat.StaleRecords

  @room_terminal_statuses Room.terminal_statuses()
  @participant_terminal_statuses Participant.terminal_statuses()
  @track_terminal_statuses Track.terminal_statuses()

  @stale_rooms StaleRecords.new(Room, @room_terminal_statuses)

  @spec insert_room(map()) :: {:ok, Room.t()} | {:error, Ecto.Changeset.t()}
  def insert_room(attrs) do
    %Room{}
    |> Room.changeset(attrs)
    |> Repo.insert()
  end

  @spec get_room(integer()) :: Room.t() | nil
  def get_room(id), do: Repo.get(Room, id)

  @spec get_room_by_token(String.t()) :: Room.t() | nil
  def get_room_by_token(token), do: Repo.get_by(Room, token: token)

  @spec update_room_status(Room.t(), String.t(), map()) ::
          {:ok, Room.t()} | {:error, Ecto.Changeset.t()}
  # ex_dna:disable-for-next-line each context's own schema, key and terminal states
  def update_room_status(room, new_status, extra_attrs \\ %{}) do
    attrs = Map.merge(extra_attrs, %{status: new_status})

    room
    |> Room.status_changeset(attrs)
    |> Repo.update()
  end

  @spec active_room_exists?(String.t()) :: boolean()
  def active_room_exists?(channel_name) do
    Room
    |> where([r], r.channel_name == ^channel_name)
    |> where([r], r.status not in ^@room_terminal_statuses)
    |> Repo.exists?()
  end

  @spec get_active_room_for_channel(String.t()) :: Room.t() | nil
  def get_active_room_for_channel(channel_name) do
    Room
    |> where([r], r.channel_name == ^channel_name)
    |> where([r], r.status not in ^@room_terminal_statuses)
    |> order_by([r], desc: r.inserted_at)
    |> limit(1)
    |> Repo.one()
  end

  @doc """
  The live room of each of these channels, keyed by channel, in one query:
  the latest room that has not ended, for every channel that has one.
  """
  @spec active_rooms_for_channels([String.t()]) :: %{String.t() => Room.t()}
  def active_rooms_for_channels([]), do: %{}

  def active_rooms_for_channels(channel_names) do
    Room
    |> where([r], r.channel_name in ^channel_names)
    |> where([r], r.status not in ^@room_terminal_statuses)
    |> order_by([r], asc: r.channel_name, desc: r.inserted_at)
    |> distinct([r], r.channel_name)
    |> Repo.all()
    |> Map.new(&{&1.channel_name, &1})
  end

  @spec list_stale_rooms(DateTime.t(), keyword()) :: [Room.t()]
  def list_stale_rooms(before_datetime, opts \\ []),
    do: StaleRecords.list(@stale_rooms, before_datetime, opts)

  @spec stale_room_count(DateTime.t()) :: non_neg_integer()
  def stale_room_count(before_datetime), do: StaleRecords.count(@stale_rooms, before_datetime)

  @spec expire_stale_room(Room.t(), DateTime.t()) ::
          {:ok, :expired | :skipped} | {:error, term()}
  def expire_stale_room(%Room{id: id}, before_datetime),
    do: StaleRecords.expire(@stale_rooms, id, before_datetime)

  @spec insert_participant(map()) :: {:ok, Participant.t()} | {:error, Ecto.Changeset.t()}
  def insert_participant(attrs) do
    %Participant{}
    |> Participant.changeset(attrs)
    |> Repo.insert()
  end

  @spec get_participant(integer()) :: Participant.t() | nil
  def get_participant(id), do: Repo.get(Participant, id)

  @spec get_active_participant(integer(), String.t()) :: Participant.t() | nil
  def get_active_participant(room_id, nickname) do
    normalized_nickname = Nickname.key(nickname)

    Participant
    |> where([p], p.room_id == ^room_id)
    |> where([p], p.normalized_nickname == ^normalized_nickname)
    |> where([p], p.status not in ^@participant_terminal_statuses)
    |> order_by([p], desc: p.inserted_at)
    |> limit(1)
    |> Repo.one()
  end

  @spec list_active_participants(integer()) :: [Participant.t()]
  def list_active_participants(room_id) do
    Participant
    |> where([p], p.room_id == ^room_id)
    |> where([p], p.status not in ^@participant_terminal_statuses)
    |> order_by([p], asc: p.inserted_at)
    |> Repo.all()
  end

  @doc """
  How many different people were ever in this room.

  Counted by normalized nickname and not by row: one person who dropped and
  came back is one participant of the conference, and counting the rows would
  turn a bad connection into a busier room than it was.
  """
  @spec count_visitors(integer()) :: non_neg_integer()
  def count_visitors(room_id) do
    Participant
    |> where([p], p.room_id == ^room_id)
    |> select([p], count(p.normalized_nickname, :distinct))
    |> Repo.one()
    |> Kernel.||(0)
  end

  @spec update_participant_status(Participant.t(), String.t(), map()) ::
          {:ok, Participant.t()} | {:error, Ecto.Changeset.t()}
  def update_participant_status(participant, new_status, extra_attrs \\ %{}) do
    attrs = Map.merge(extra_attrs, %{status: new_status})

    participant
    |> Participant.status_changeset(attrs)
    |> Repo.update()
  end

  @spec insert_track(map()) :: {:ok, Track.t()} | {:error, Ecto.Changeset.t()}
  def insert_track(attrs) do
    %Track{}
    |> Track.changeset(attrs)
    |> Repo.insert()
  end

  @spec get_track(integer()) :: Track.t() | nil
  def get_track(id), do: Repo.get(Track, id)

  @spec get_track_by_webrtc_id(integer(), String.t()) :: Track.t() | nil
  def get_track_by_webrtc_id(room_id, webrtc_track_id) do
    Repo.get_by(Track, room_id: room_id, webrtc_track_id: webrtc_track_id)
  end

  @spec get_active_track_by_source(integer(), integer(), String.t(), String.t()) ::
          Track.t() | nil
  def get_active_track_by_source(room_id, participant_id, kind, source) do
    Track
    |> where([t], t.room_id == ^room_id)
    |> where([t], t.participant_id == ^participant_id)
    |> where([t], t.kind == ^kind)
    |> where([t], t.source == ^source)
    |> where([t], t.status not in ^@track_terminal_statuses)
    |> order_by([t], desc: t.inserted_at)
    |> limit(1)
    |> Repo.one()
  end

  @spec list_tracks(integer()) :: [Track.t()]
  def list_tracks(room_id) do
    Track
    |> where([t], t.room_id == ^room_id)
    |> order_by([t], asc: t.inserted_at)
    |> Repo.all()
  end

  @spec list_active_tracks(integer()) :: [Track.t()]
  def list_active_tracks(room_id) do
    Track
    |> where([t], t.room_id == ^room_id)
    |> where([t], t.status not in ^@track_terminal_statuses)
    |> order_by([t], asc: t.inserted_at)
    |> Repo.all()
  end

  @spec update_track_status(Track.t(), String.t(), map()) ::
          {:ok, Track.t()} | {:error, Ecto.Changeset.t()}
  def update_track_status(track, new_status, extra_attrs \\ %{}) do
    attrs = Map.merge(extra_attrs, %{status: new_status})

    track
    |> Track.status_changeset(attrs)
    |> Repo.update()
  end

  @spec update_track(Track.t(), map()) :: {:ok, Track.t()} | {:error, Ecto.Changeset.t()}
  def update_track(track, attrs) do
    track
    |> Track.changeset(attrs)
    |> Repo.update()
  end
end
