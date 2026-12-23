defmodule RetroHexChatWeb.DotSegmentRoutesTest do
  @moduledoc """
  A path parameter that is only a dot segment (`.` or `..`, sent encoded so the
  client does not resolve it) reaches the router as that literal value, and
  verified routes refuse to build a path from it. Every public address with a
  parameter has to answer such a request as an address that names nothing —
  never with a server error.
  """
  use RetroHexChatWeb.ConnCase, async: false

  @moduletag :integration

  # Every GET route with a path parameter, outside the dev-only dashboard. The
  # locale-prefixed copies share their handlers with these.
  @routes [
    "/c/:x",
    "/call/:x",
    "/character-portrait/:x/:x",
    "/character-still/:x/:x/:x",
    "/chat/attachments/:x",
    "/chat/attachments/:x/preview",
    "/chat/emoji/:x",
    "/chat/help/:x",
    "/chat/scraped-pages/:x/thumbnail",
    "/games/:x",
    "/join/:x",
    "/lobby/:x",
    "/locale/:x",
    "/p2p/:x",
    "/play/:x",
    "/play/:x/:x",
    "/play/arcade/:x",
    "/sitemaps/:x",
    "/space/:x",
    "/watch/:x",
    "/pt-BR/games/:x",
    "/pt-BR/join/:x"
  ]

  for route <- @routes, segment <- ["%2E", "%2E%2E"] do
    path = String.replace(route, ":x", segment)

    test "#{path} answers without a server error", %{conn: conn} do
      assert status_of(conn, unquote(path)) < 500
    end

    test "#{path} answers a signed-in reader without a server error", %{conn: conn} do
      assert conn |> chat_conn("Dots#{uid()}") |> status_of(unquote(path)) < 500
    end
  end

  defp status_of(conn, path) do
    conn |> get(path) |> Map.fetch!(:status)
  rescue
    error -> error |> unwrap() |> Plug.Exception.status()
  end

  defp unwrap(%Plug.Conn.WrapperError{reason: reason}), do: unwrap(reason)
  defp unwrap(error), do: error
end
