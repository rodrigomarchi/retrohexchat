defmodule RetroHexChat.Repo.Migrations.AddFromFeedToScrapedPages do
  @moduledoc """
  Whether a scraped page came from a feed item, as a column of its own.

  The prune keeps a feed item's preview for a week and a pasted link for a month.
  It used to tell them apart by looking inside `raw_metadata`, which meant
  reading and decompressing that JSON for every row of the table on every run.
  Rows already stored are marked from the two ways the metadata has said it,
  and keep only the metadata keys the archive reads back. `down` restores the
  marker; the trimmed keys were never read and are not brought back.
  """
  use Ecto.Migration

  def up do
    alter table(:scraped_pages) do
      add :from_feed, :boolean, null: false, default: false
    end

    execute """
    UPDATE scraped_pages
       SET from_feed = true
     WHERE raw_metadata->>'origin' = 'feed'
        OR jsonb_exists(raw_metadata, 'feed_item')
    """

    # Rows stored before the archive kept only the provenance and the quality
    # verdict still carry everything the scrape saw; they get the same two keys
    # every row written since has.
    execute """
    UPDATE scraped_pages
       SET raw_metadata = (
             SELECT coalesce(jsonb_object_agg(key, value), '{}'::jsonb)
               FROM jsonb_each(raw_metadata)
              WHERE key IN ('sources', 'quality')
           )
     WHERE raw_metadata - 'sources' - 'quality' <> '{}'::jsonb
    """
  end

  def down do
    execute """
    UPDATE scraped_pages
       SET raw_metadata = raw_metadata || '{"origin": "feed"}'::jsonb
     WHERE from_feed
    """

    alter table(:scraped_pages) do
      remove :from_feed
    end
  end
end
