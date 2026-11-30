defmodule RetroHexChat.Repo.Migrations.AddEndedEarlyToGameResults do
  use Ecto.Migration

  # A game ended with End before it played out: a run played alone keeps its
  # points and stays ranked, so `ranked` alone cannot say it; its cards can.
  def change do
    alter table(:game_results) do
      add :ended_early, :boolean, null: false, default: false
    end
  end
end
