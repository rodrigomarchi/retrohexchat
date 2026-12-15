defmodule RetroHexChat.Bots.Capabilities.RSS.SeenItem do
  @moduledoc """
  One item an RSS feed has already shown, by the hash of its identity.

  `seen_at` is the last time the item was on the feed's page — or the last time
  the feed could not be read to tell — so an item that has left the page ages
  out, and one still on it never does.
  """
  use Ecto.Schema

  alias RetroHexChat.Bots.Bot

  @type t :: %__MODULE__{}

  @primary_key false
  schema "bot_feed_seen_items" do
    belongs_to :bot, Bot, primary_key: true
    field :feed_id, :string, primary_key: true
    field :identity_hash, :binary, primary_key: true
    field :seen_at, :utc_datetime_usec
  end
end
