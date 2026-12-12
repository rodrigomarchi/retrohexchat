defmodule RetroHexChat.Repo.Migrations.RenameDosBootsToPcBoots do
  use Ecto.Migration

  def up do
    rename table(:dos_boots), to: table(:pc_boots)
    execute "ALTER INDEX dos_boots_pkey RENAME TO pc_boots_pkey"
    execute "ALTER SEQUENCE dos_boots_id_seq RENAME TO pc_boots_id_seq"

    execute "ALTER TABLE pc_boots RENAME CONSTRAINT dos_boots_user_id_fkey TO pc_boots_user_id_fkey"

    drop index(:pc_boots, [:user_id, :announced_at], name: :dos_boots_user_id_announced_at_index)
    drop index(:pc_boots, [:inserted_at], name: :dos_boots_inserted_at_index)

    # Which PC was switched on; every boot before ReactOS was the DOS PC's.
    alter table(:pc_boots) do
      add :pc, :string, null: false, default: "dos"
    end

    execute "ALTER TABLE pc_boots ALTER COLUMN pc DROP DEFAULT"

    # The announcement's "not again within minutes" (per PC) and the day's digest.
    create index(:pc_boots, [:pc, :user_id, :announced_at])
    create index(:pc_boots, [:inserted_at])
  end

  def down do
    drop index(:pc_boots, [:pc, :user_id, :announced_at])
    drop index(:pc_boots, [:inserted_at])
    execute "DELETE FROM pc_boots WHERE pc <> 'dos'"

    alter table(:pc_boots) do
      remove :pc
    end

    execute "ALTER TABLE pc_boots RENAME CONSTRAINT pc_boots_user_id_fkey TO dos_boots_user_id_fkey"
    execute "ALTER SEQUENCE pc_boots_id_seq RENAME TO dos_boots_id_seq"
    execute "ALTER INDEX pc_boots_pkey RENAME TO dos_boots_pkey"
    rename table(:pc_boots), to: table(:dos_boots)
    create index(:dos_boots, [:user_id, :announced_at])
    create index(:dos_boots, [:inserted_at])
  end
end
