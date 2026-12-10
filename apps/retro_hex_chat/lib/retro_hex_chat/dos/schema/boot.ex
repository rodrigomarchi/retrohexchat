defmodule RetroHexChat.Dos.Schema.Boot do
  @moduledoc """
  A time somebody switched the DOS PC on. The PC itself runs in their browser
  and tells the server nothing more; this row is what the announcement in
  `#dos` and the day's digest count.
  """
  use Ecto.Schema

  @type t :: %__MODULE__{}

  schema "dos_boots" do
    field :user_id, :integer
    field :inserted_at, :utc_datetime_usec
    field :announced_at, :utc_datetime_usec
  end
end
