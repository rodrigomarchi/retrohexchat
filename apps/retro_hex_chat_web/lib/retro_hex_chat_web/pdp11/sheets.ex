defmodule RetroHexChatWeb.Pdp11.Sheets do
  @moduledoc """
  The PDP-11 PC's programs (`RetroHexChat.Pdp11.Catalog`) as the arcade's
  card and sheet draw them, with their pictures from `make pdp11.shots`
  (`RetroHexChatWeb.Pcs.Sheets`).
  """

  use RetroHexChatWeb.Pcs.Sheets,
    pc: :pdp11,
    catalog: RetroHexChat.Pdp11.Catalog,
    content: RetroHexChatWeb.Components.UI.Pdp11Catalog,
    dir: "pdp11"
end
