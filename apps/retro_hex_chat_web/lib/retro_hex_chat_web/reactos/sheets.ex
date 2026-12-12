defmodule RetroHexChatWeb.Reactos.Sheets do
  @moduledoc """
  The ReactOS PC's programs (`RetroHexChat.Reactos.Catalog`) as the arcade's
  card and sheet draw them, with their pictures from `make reactos.shots`
  (`RetroHexChatWeb.Pcs.Sheets`).
  """

  use RetroHexChatWeb.Pcs.Sheets,
    pc: :reactos,
    catalog: RetroHexChat.Reactos.Catalog,
    content: RetroHexChatWeb.Components.UI.ReactosCatalog,
    dir: "reactos"
end
