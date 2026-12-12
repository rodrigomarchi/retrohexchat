defmodule RetroHexChat.Pcs.Schema.Boot do
  @moduledoc """
  A time somebody switched one of the desktop's PCs on. The PC itself runs in
  their browser and tells the server nothing more; this row is what the
  announcement in the PC's channel and the day's digest count.
  """
  use Ecto.Schema

  @type t :: %__MODULE__{}

  schema "pc_boots" do
    field :pc, Ecto.Enum, values: [:dos, :reactos, :kolibrios, :riscos, :atarist, :dsl, :pdp11]
    field :user_id, :integer
    field :inserted_at, :utc_datetime_usec
    field :announced_at, :utc_datetime_usec
  end
end
