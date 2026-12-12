defmodule RetroHexChatWeb.Dsl.Sheets do
  @moduledoc """
  The DSL PC's programs (`RetroHexChat.Dsl.Catalog`) as the arcade's
  card and sheet draw them, with their pictures from `make dsl.shots`
  (`RetroHexChatWeb.Pcs.Sheets`).
  """

  use RetroHexChatWeb.Pcs.Sheets,
    pc: :dsl,
    catalog: RetroHexChat.Dsl.Catalog,
    content: RetroHexChatWeb.Components.UI.DslCatalog,
    dir: "dsl"
end
