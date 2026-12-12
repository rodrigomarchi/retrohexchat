defmodule RetroHexChatWeb.Riscos.Sheets do
  @moduledoc """
  The RISC OS PC's programs (`RetroHexChat.Riscos.Catalog`) as the arcade's
  card and sheet draw them, with their pictures from `make riscos.shots`
  (`RetroHexChatWeb.Pcs.Sheets`).
  """

  use RetroHexChatWeb.Pcs.Sheets,
    pc: :riscos,
    catalog: RetroHexChat.Riscos.Catalog,
    content: RetroHexChatWeb.Components.UI.RiscosCatalog,
    dir: "riscos"
end
