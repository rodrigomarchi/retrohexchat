defmodule RetroHexChat.Chat.MessageFacts do
  @moduledoc """
  What every reader of an arriving line would otherwise look up for itself,
  looked up once where the line is broadcast.

  A line said in a busy room reaches every screen in it, and each screen used
  to decorate it on its own: the author's character and flag, the flag of the
  person answered, the cards a line can carry. The same answers, asked by every
  reader at once. They travel with the line instead (`:facts` in the payload):

    * `avatars` and `locales` — for the author and the person answered;
    * `cards?` — whether anything hangs a card off the line. A card is attached
      only through the sender's `:before_broadcast` hook, before anybody hears
      the line, so a line sent without one has no card to look for;
    * `root` — for an answer, the row of the line it answers, whose counter
      moves (`row/1`).

  The line's links are asked of the scraper here as well, once, so the readers
  only ever read what the archive already holds.
  """

  alias RetroHexChat.Accounts.Avatars
  alias RetroHexChat.Accounts.NickLocales
  alias RetroHexChat.Arcade.Plays
  alias RetroHexChat.Channels.ScheduledEvents
  alias RetroHexChat.Chat.{Content, Highlight, Message, PrivateMessage, Queries, Reactions}
  alias RetroHexChat.Games.Results
  alias RetroHexChat.Scraper

  @type t :: %{
          avatars: %{String.t() => term()},
          locales: %{String.t() => String.t()},
          cards?: boolean()
        }

  @doc """
  `payload` with `:facts` added, for a line by `author` answering
  `reply_to_author`, sent with `opts`.
  """
  @spec put(map(), keyword()) :: map()
  def put(payload, opts) do
    author = Map.get(payload, :author) || Map.get(payload, :sender)
    nicknames = Enum.filter([author, Map.get(payload, :reply_to_author)], &is_binary/1)

    request_previews(Map.get(payload, :content), Map.get(payload, :content_format))

    Map.put(payload, :facts, %{
      avatars: Avatars.for_nicks(nicknames),
      locales: NickLocales.for_nicks(nicknames),
      cards?: Keyword.has_key?(opts, :before_broadcast),
      root: root_row(payload),
      highlight_text: highlight_text(payload)
    })
  end

  # What every reader's highlight check reads: the line's visible text, links
  # blanked out — rendered from the line once, here.
  defp highlight_text(%{content: content} = payload) when is_binary(content),
    do: Highlight.visible(content, Map.get(payload, :content_format, "irc"))

  defp highlight_text(_payload), do: nil

  # An answer moves its thread's counter on the line it answers, which every
  # reader redraws: that line travels with the answer, read once.
  defp root_row(%{reply_to_id: root_id} = payload) when is_integer(root_id) do
    kind = if Map.has_key?(payload, :sender), do: :private_message, else: :message
    kind |> rows([root_id]) |> List.first()
  end

  defp root_row(_payload), do: nil

  @doc """
  A line already on screen changed — an edit, a delete, a reaction — and every
  reader redraws it. The whole row, read once here: the stored line with its
  attachments, its reactions, its reply count and its facts. `nil` when the
  line is gone.
  """
  @spec row(Message.t() | PrivateMessage.t()) :: map() | nil
  def row(%Message{id: id}), do: :message |> rows([id]) |> List.first()
  def row(%PrivateMessage{id: id}), do: :private_message |> rows([id]) |> List.first()

  @doc """
  The rows of several lines of one kind, for one redraw of all of them: one
  read per kind of fact for the whole batch.
  """
  @spec rows(:message | :private_message, [integer()]) :: [map()]
  def rows(_kind, []), do: []

  def rows(kind, ids) do
    messages = ids |> Enum.map(&fetch(kind, &1)) |> Enum.reject(&is_nil/1)
    found = Enum.map(messages, & &1.id)
    reactions = Reactions.summary_for_many(kind, found)
    counts = Queries.thread_counts_for_many(kind, found)
    events = if kind == :message, do: ScheduledEvents.cards_for_messages(found), else: %{}
    carded = kind |> carded(found, events)

    nicknames =
      messages
      |> Enum.flat_map(&[author(&1), &1.reply_to_author])
      |> Enum.filter(&is_binary/1)
      |> Enum.uniq()

    avatars = Avatars.for_nicks(nicknames)
    locales = NickLocales.for_nicks(nicknames)

    Enum.map(messages, fn message ->
      own = Enum.filter([author(message), message.reply_to_author], &is_binary/1)

      %{
        message: message,
        reactions: Map.get(reactions, message.id),
        reply_count: Map.get(counts, message.id),
        facts:
          %{
            avatars: Map.take(avatars, own),
            locales: Map.take(locales, own),
            cards?: MapSet.member?(carded, message.id)
          }
          |> put_event(Map.get(events, message.id))
      }
    end)
  end

  defp fetch(:message, id), do: Queries.get_message(id)
  defp fetch(:private_message, id), do: Queries.get_private_message(id)

  defp author(message),
    do: Map.get(message, :author_nickname) || Map.get(message, :sender_nickname)

  # Which of these lines carry a card: one look per kind of card, for all of them.
  # An event's card is resolved outright (`event_card`); `cards?` is left for the
  # kinds a reader still decorates itself.
  defp carded(:message, ids, _events) do
    [Results.cards_for_messages(:channel, ids), Plays.cards_for_messages(ids)]
    |> Enum.flat_map(&Map.keys/1)
    |> MapSet.new()
  end

  defp carded(:private_message, ids, _events),
    do: :private |> Results.cards_for_messages(ids) |> Map.keys() |> MapSet.new()

  # An event's card and who is going: each reader then tells whether it is one
  # of them without asking.
  defp put_event(facts, nil), do: facts

  defp put_event(facts, card),
    do: Map.merge(facts, %{event_card: card, attendees: ScheduledEvents.attendees(card.event_id)})

  defp request_previews(content, format) when is_binary(content) do
    format =
      case Content.normalize_format(format || "irc") do
        {:ok, normalized} -> normalized
        :error -> :irc
      end

    urls = Content.extract_urls(content, format)
    Enum.each(urls, &Scraper.preview/1)
    Scraper.record_access(urls)
  end

  defp request_previews(_content, _format), do: :ok
end
