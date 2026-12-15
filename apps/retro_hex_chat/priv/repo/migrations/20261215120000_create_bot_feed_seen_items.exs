defmodule RetroHexChat.Repo.Migrations.CreateBotFeedSeenItems do
  use Ecto.Migration

  def up do
    # What an RSS feed has already shown, one row per item: the identity is
    # hashed because a guid can run to kilobytes, more than a btree key holds.
    # `seen_at` is the last time the item was on the feed's page, which is what
    # lets the daily sweep forget items that left it.
    create table(:bot_feed_seen_items, primary_key: false) do
      add :bot_id, references(:bots, on_delete: :delete_all), null: false, primary_key: true
      add :feed_id, :string, size: 32, null: false, primary_key: true
      add :identity_hash, :binary, null: false, primary_key: true
      add :seen_at, :utc_datetime_usec, null: false
    end

    create index(:bot_feed_seen_items, [:bot_id, :feed_id, :seen_at])
    create index(:bot_feed_seen_items, [:seen_at])

    # The lists that lived inside each bot's capabilities, newest first. Their
    # order survives as microseconds apart. The lists themselves stay in the
    # JSONB: a node of the previous release still reads them while this one
    # starts, and each feed's next poll moves what is left and drops the key.
    execute """
    INSERT INTO bot_feed_seen_items (bot_id, feed_id, identity_hash, seen_at)
    SELECT b.id,
           f->>'id',
           sha256(convert_to(s.identity, 'UTF8')),
           now() - (s.position * interval '1 microsecond')
    FROM bots b
    CROSS JOIN LATERAL jsonb_array_elements(
      CASE WHEN jsonb_typeof(b.capabilities->'rss'->'feeds') = 'array'
           THEN b.capabilities->'rss'->'feeds' ELSE '[]'::jsonb END
    ) AS f
    CROSS JOIN LATERAL jsonb_array_elements_text(
      CASE WHEN jsonb_typeof(f->'seen') = 'array' THEN f->'seen' ELSE '[]'::jsonb END
    ) WITH ORDINALITY AS s(identity, position)
    WHERE f->>'id' IS NOT NULL
    ON CONFLICT DO NOTHING
    """
  end

  def down do
    drop table(:bot_feed_seen_items)
  end
end
