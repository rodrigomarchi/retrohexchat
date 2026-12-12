defmodule RetroHexChatWeb.Dos.Sheets do
  @moduledoc """
  The DOS PC's programs (`RetroHexChat.Dos.Catalog`) as the arcade's card and
  sheet draw them, with their pictures from `make dos.shots`
  (`RetroHexChatWeb.Pcs.Sheets`).
  """

  use RetroHexChatWeb.Pcs.Sheets,
    pc: :dos,
    catalog: RetroHexChat.Dos.Catalog,
    content: RetroHexChatWeb.Components.UI.DosCatalog,
    dir: "dos"
end
