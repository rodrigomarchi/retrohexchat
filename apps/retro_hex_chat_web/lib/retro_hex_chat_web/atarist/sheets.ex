defmodule RetroHexChatWeb.Atarist.Sheets do
  @moduledoc """
  The Atari ST PC's programs (`RetroHexChat.Atarist.Catalog`) as the arcade's
  card and sheet draw them, with their pictures from `make atarist.shots`
  (`RetroHexChatWeb.Pcs.Sheets`).
  """

  use RetroHexChatWeb.Pcs.Sheets,
    pc: :atarist,
    catalog: RetroHexChat.Atarist.Catalog,
    content: RetroHexChatWeb.Components.UI.AtaristCatalog,
    dir: "atarist"
end
