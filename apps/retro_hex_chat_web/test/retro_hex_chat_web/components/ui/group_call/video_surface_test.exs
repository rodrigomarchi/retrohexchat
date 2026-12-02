defmodule RetroHexChatWeb.Components.UI.GroupCall.VideoSurfaceTest do
  @moduledoc """
  The conference's tiles as the server draws them before the browser takes
  them over: the local tile, and the template every remote tile is cloned from.
  """
  use RetroHexChatWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias RetroHexChatWeb.Components.UI.GroupCall.VideoSurface

  @moduletag :unit

  defp render_surface do
    render_component(&VideoSurface.video_surface/1,
      call: %{
        token: "tok",
        join_token: "join",
        participant_id: 7,
        nickname: "ada",
        media: %{audio: true, video: true},
        layout: %{self_view: :tile}
      }
    )
  end

  # The raiser's own button lights up only on their screen. Everybody else
  # learns of the hand from that person's picture, so both kinds of tile carry
  # the badge, and both start down: the browser flips `data-hand-raised`.
  test "every tile carries a raised-hand badge, starting lowered" do
    html = render_surface()
    {:ok, doc} = Floki.parse_document(html)

    local = Floki.find(doc, ~s([data-group-call-local-tile]))
    assert Floki.attribute(local, "data-hand-raised") == ["false"]
    assert [_badge] = Floki.find(local, ~s([data-group-call-hand-badge]))

    [template] = Floki.find(doc, ~s(template[data-group-call-remote-tile-template]))
    template_html = Floki.raw_html(template)
    assert template_html =~ ~s(data-hand-raised="false")
    assert template_html =~ "data-group-call-hand-badge"
    assert template_html =~ ~s(aria-label="Hand raised")
  end
end
