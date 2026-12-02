defmodule RetroHexChatWeb.Components.UI.P2P.StartingRoomTest do
  @moduledoc """
  The starting room draws two things at once: the devices, which moved here
  whole from the old setup dialog, and the wait, which never had a screen.
  """
  use RetroHexChatWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import RetroHexChatWeb.Components.UI.P2P.StartingRoom

  @moduletag :unit

  defp room(overrides) do
    Map.merge(
      %{
        nickname: "neo",
        peer_nick: "trinity",
        host?: true,
        host_nick: "neo",
        ready?: false,
        peer_present?: false,
        peer_ready?: false,
        can_start?: false,
        started?: false,
        match?: false
      },
      overrides
    )
  end

  defp render_room(setup, room_overrides \\ %{}) do
    render_component(&p2p_starting_room/1,
      id: "p2p-starting-room",
      setup: setup,
      room: room(room_overrides)
    )
  end

  # The host may call the whole thing off until the match starts, and nobody
  # else ever may: P7 with a button.
  test "only the host gets Cancel, and only before the start" do
    assert render_room(%{media_mode: "video"}) =~ ~s(data-testid="p2p-room-cancel")

    refute render_room(%{media_mode: "video"}, %{host?: false}) =~
             ~s(data-testid="p2p-room-cancel")

    refute render_room(%{media_mode: "video"}, %{started?: true}) =~
             ~s(data-testid="p2p-room-cancel")
  end

  # A game has no camera to choose, so the half of the room that chooses one is
  # the half a match does not have.
  test "a match replaces the device half with the game" do
    html =
      render_component(&p2p_starting_room/1,
        id: "p2p-starting-room",
        setup: %{media_mode: "video"},
        game: %{
          id: "hex_pong",
          name: "Hex Pong",
          tagline: "Cyberpunk Pong",
          icon: "game_pong",
          controls: "Arrow keys"
        },
        room: room(%{match?: true})
      )

    assert html =~ ~s(data-testid="p2p-room-game")
    assert html =~ "Hex Pong"
    assert html =~ "Arrow keys"
    # A touch screen reads the same controls in the words of the pad.
    assert html =~ ~s(data-testid="p2p-room-touch-controls")
    assert html =~ "Move: ↑ ↓ on screen"
    refute html =~ ~s(data-testid="p2p-setup-preview")
    refute html =~ ~s(data-testid="p2p-setup-audio-input")
    refute html =~ ~s(data-testid="p2p-setup-advanced")

    # And the form still says what a game has to say about media: nothing to
    # send. Without these `[Ready]` would submit no `p2p_setup` at all.
    assert html =~ ~s(name="p2p_setup[audio]")
    assert html =~ ~s(name="p2p_setup[video]")
  end

  test "renders media posture choices and the selected default" do
    html =
      render_room(%{
        media_mode: "audio",
        devices: %{
          "audioinput" => [%{"id" => "mic-1", "label" => "Mic 1"}],
          "videoinput" => [%{"id" => "cam-1", "label" => "Cam 1"}],
          "audiooutput" => [%{"id" => "out-1", "label" => "Output 1"}]
        },
        device_preferences: %{audio_input_id: "mic-1", video_input_id: nil, audio_output_id: nil},
        turn_only: true,
        turn_configured: true
      })

    document = Floki.parse_document!(html)

    assert html =~ ~s(phx-hook="P2PSetupHook")
    assert html =~ ~s(data-testid="p2p-setup-preview")
    assert html =~ ~s(data-testid="p2p-setup-audio-input")
    assert html =~ ~s(value="mic-1" selected)
    assert html =~ ~s(data-testid="p2p-setup-advanced")
    assert html =~ "Relay on"
    assert Floki.find(document, ~s([data-testid="p2p-setup-audio"][checked])) != []
    assert Floki.find(document, ~s([data-testid="p2p-setup-video"][checked])) == []
    assert Floki.find(document, ~s([data-testid="p2p-setup-advanced"][open])) == []
    assert Floki.find(document, ~s([data-testid="p2p-setup-turn-only"][checked])) != []
  end

  test "both seats are always drawn, and the empty one names what it is waiting for" do
    html = render_room(%{media_mode: "video"})

    assert html =~ ~s(data-testid="p2p-room-occupant-you")
    assert html =~ ~s(data-testid="p2p-room-occupant-peer")
    assert html =~ "neo"
    assert html =~ "trinity"
    assert html =~ "(host)"
    assert html =~ "Choose your devices, then press Ready."
  end

  test "the wait says whose it is, in each of its three shapes" do
    invited = render_room(%{media_mode: "video"}, %{ready?: true})
    assert invited =~ "Waiting for trinity to accept the invite."

    unready =
      render_room(%{media_mode: "video"}, %{ready?: true, peer_present?: true})

    assert unready =~ "Waiting for trinity to be ready."

    guest =
      render_room(%{media_mode: "video"}, %{
        host?: false,
        host_nick: "trinity",
        ready?: true,
        peer_present?: true,
        peer_ready?: true
      })

    assert guest =~ "Waiting for trinity to start."
  end

  test "only the creator gets Start, and only once both sides are ready" do
    document =
      %{media_mode: "video"}
      |> render_room(%{ready?: true, peer_present?: true})
      |> Floki.parse_document!()

    assert Floki.find(document, ~s([data-testid="p2p-room-start"][disabled])) != []

    ready =
      %{media_mode: "video"}
      |> render_room(%{ready?: true, peer_present?: true, peer_ready?: true, can_start?: true})
      |> Floki.parse_document!()

    assert Floki.find(ready, ~s([data-testid="p2p-room-start"][disabled])) == []
    assert Floki.find(ready, ~s([data-testid="p2p-room-start"])) != []

    # A second offerer is the one thing this negotiation has never survived.
    peer =
      %{media_mode: "video"}
      |> render_room(%{host?: false, host_nick: "trinity", ready?: true, peer_ready?: true})
      |> Floki.parse_document!()

    assert Floki.find(peer, ~s([data-testid="p2p-room-start"])) == []
  end

  test "disables privacy relay when TURN is unavailable" do
    document =
      %{media_mode: "receive", turn_only: true, turn_configured: false}
      |> render_room()
      |> Floki.parse_document!()

    assert Floki.raw_html(document) =~ "Relay privacy is unavailable"
    assert Floki.find(document, ~s([data-testid="p2p-setup-audio"][checked])) == []
    assert Floki.find(document, ~s([data-testid="p2p-setup-video"][checked])) == []
    assert Floki.find(document, ~s([data-testid="p2p-setup-turn-only"][disabled])) != []

    refute Floki.raw_html(Floki.find(document, ~s([data-testid="p2p-setup-turn-only"]))) =~
             "checked"
  end

  test "both seats show their person's language flag, an empty seat none" do
    html =
      render_room(%{media_mode: "video"}, %{
        self_locale: "pt_BR",
        peer_locale: "de",
        peer_present?: true
      })

    doc = Floki.parse_fragment!(html)

    assert doc
           |> Floki.find(~s([data-testid="p2p-room-occupant-you"] [data-testid="nick-flag"]))
           |> Floki.attribute("data-locale") == ["pt_BR"]

    assert doc
           |> Floki.find(~s([data-testid="p2p-room-occupant-peer"] [data-testid="nick-flag"]))
           |> Floki.attribute("data-locale") == ["de"]

    empty =
      render_room(%{media_mode: "video"}, %{peer_nick: nil, peer_locale: "de", match?: true})

    assert empty
           |> Floki.parse_fragment!()
           |> Floki.find(~s([data-testid="p2p-room-occupant-peer"] [data-testid="nick-flag"])) ==
             []
  end
end
