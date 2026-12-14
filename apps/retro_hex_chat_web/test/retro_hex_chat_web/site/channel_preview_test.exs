defmodule RetroHexChatWeb.Site.ChannelPreviewTest do
  @moduledoc """
  What a shared link to a channel unfurls into: the channel's name and what
  it is, in the link's language, and never indexed. A channel that may not be
  named to a stranger is not described either.
  """
  use RetroHexChatWeb.ConnCase, async: false

  alias RetroHexChat.Services.Queries, as: ServiceQueries

  @moduletag :liveview

  setup do
    slug = "preview#{System.unique_integer([:positive])}"
    name = "#" <> slug
    {:ok, _} = ServiceQueries.insert_registered_channel(name, "Founder")

    on_exit(fn ->
      case ServiceQueries.find_registered_channel(name) do
        nil -> :ok
        channel -> ServiceQueries.delete_registered_channel(channel)
      end
    end)

    %{name: name, slug: slug}
  end

  defp meta(conn, path, property) do
    conn
    |> get(path)
    |> html_response(200)
    |> Floki.parse_document!()
    |> Floki.find(~s(meta[property="#{property}"], meta[name="#{property}"]))
    |> Floki.attribute("content")
    |> List.first()
  end

  test "a public channel's link names it and says what it is", %{
    conn: conn,
    name: name,
    slug: slug
  } do
    description = meta(conn, "/c/#{slug}", "og:description")

    assert description =~ "#{name} is a public channel on RetroHexChat"
    assert meta(build_conn(), "/c/#{slug}", "description") == description
    assert meta(build_conn(), "/c/#{slug}", "og:title") == "#{name} — RetroHexChat"
    assert meta(build_conn(), "/c/#{slug}", "robots") =~ "noindex"
  end

  test "in the link's language", %{conn: conn, name: name, slug: slug} do
    description = meta(conn, "/pt-BR/c/#{slug}", "og:description")

    assert description =~ name
    refute description =~ "is a public channel"
  end

  test "a secret channel's link says nothing of its own", %{conn: conn, name: name, slug: slug} do
    ServiceQueries.update_registered_channel_settings(name, modes: "+s")

    description = meta(conn, "/c/#{slug}", "og:description")

    refute description =~ name
    assert description =~ "Run your own chat server"
  end
end
