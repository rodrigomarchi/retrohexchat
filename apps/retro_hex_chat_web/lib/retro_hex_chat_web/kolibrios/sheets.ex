defmodule RetroHexChatWeb.Kolibrios.Sheets do
  @moduledoc """
  The KolibriOS PC's programs (`RetroHexChat.Kolibrios.Catalog`) as the arcade's
  card and sheet draw them, with their pictures from `make kolibrios.shots`
  (`RetroHexChatWeb.Pcs.Sheets`).
  """

  use RetroHexChatWeb.Pcs.Sheets,
    pc: :kolibrios,
    catalog: RetroHexChat.Kolibrios.Catalog,
    content: RetroHexChatWeb.Components.UI.KolibriosCatalog,
    dir: "kolibrios"
end
