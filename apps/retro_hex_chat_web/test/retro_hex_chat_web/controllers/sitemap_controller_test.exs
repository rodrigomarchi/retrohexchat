defmodule RetroHexChatWeb.SitemapControllerTest do
  use RetroHexChatWeb.ConnCase, async: false

  @moduletag :unit

  alias RetroHexChatWeb.SitemapController

  @cache_key {SitemapController, :sitemaps}

  # Building the sitemaps takes seconds in production; the first request after
  # a deploy paid for it until they were built at boot.
  test "warm/0 builds the sitemaps before anyone asks, and serves what it built", %{conn: conn} do
    :persistent_term.erase(@cache_key)

    assert :ok = SitemapController.warm()
    assert %{index: %{body: index}} = :persistent_term.get(@cache_key)

    assert conn |> get("/sitemap.xml") |> response(200) == index
  end

  test "is switched on in production only" do
    refute Application.get_env(:retro_hex_chat_web, :warm_caches_on_boot, false)

    prod =
      "../../../../../config/prod.exs" |> Path.expand(__DIR__) |> Config.Reader.read!(env: :prod)

    assert get_in(prod, [:retro_hex_chat_web, :warm_caches_on_boot]) == true
  end
end
