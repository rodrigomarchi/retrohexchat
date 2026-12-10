defmodule RetroHexChat.Repo.Migrations.CreateDosBoots do
  use Ecto.Migration

  def change do
    create table(:dos_boots) do
      add :user_id, references(:registered_nicks, on_delete: :delete_all), null: false
      add :inserted_at, :utc_datetime_usec, null: false, default: fragment("now()")
      # When `#dos` heard about it; nil when it was not said (too soon, or no bot).
      add :announced_at, :utc_datetime_usec
    end

    # The announcement's "not again within minutes" and the day's digest.
    create index(:dos_boots, [:user_id, :announced_at])
    create index(:dos_boots, [:inserted_at])
  end
end
