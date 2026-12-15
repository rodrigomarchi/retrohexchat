defmodule RetroHexChat.Repo.Migrations.AddOriginToMessages do
  use Ecto.Migration

  # What produced a channel line, when that decides how long it is kept: a feed
  # bot's card is `"rss"`, everything else is nil. Nullable without a default,
  # so adding it rewrites nothing; the partial index holds only the cards the
  # daily prune walks.
  def change do
    alter table(:messages) do
      add :origin, :string, size: 16
    end

    create index(:messages, [:inserted_at],
             where: "origin = 'rss'",
             name: :messages_rss_inserted_at_index
           )
  end
end
