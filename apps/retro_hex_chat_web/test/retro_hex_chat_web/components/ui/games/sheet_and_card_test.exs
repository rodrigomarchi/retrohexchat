defmodule RetroHexChatWeb.Components.UI.Games.SheetAndCardTest do
  @moduledoc """
  The arcade's card and sheet also carry a DOS program: an icon given by name
  instead of a game's, a card that opens its sheet in place (an event, not an
  address), a licence with no game engine, and how the program is opened.
  An arcade game reads as it always has.
  """
  use RetroHexChatWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias RetroHexChatWeb.Components.UI.GameSheet
  alias RetroHexChatWeb.Components.UI.Landing.GameCards
  alias RetroHexChatWeb.GameCatalog

  @moduletag :unit

  @program %{
    id: "vitetris",
    slug: "vitetris",
    icon: :icon_dos_games,
    name: "Vitetris",
    tagline: "Falling blocks, in colour",
    engine_name: nil,
    screenshot: %{path: "/images/dos/vitetris.webp", width: 800, height: 520},
    about: ["A terminal Tetris."],
    keys: [{"Q", "Quit"}],
    tips: ["Clear four lines at once."],
    license: %{
      data: "GPL-2.0",
      url: "https://example.test/licenses.txt",
      source_url: "https://example.test/src/"
    }
  }

  defp doc(html), do: Floki.parse_document!(html)

  test "a program's sheet draws its own icon, its keys, how it opens and its licence without an engine" do
    html =
      render_component(&GameSheet.game_sheet/1,
        game: @program,
        how: [%{inner_block: fn _, _ -> "type VITETRIS" end}]
      )

    assert html =~ ~s(href="/assets/icons/sprite.svg#icon_dos_games")
    assert html =~ "type VITETRIS"
    assert html =~ "Quit"
    assert html =~ "GPL-2.0"
    assert html =~ ~s(href="https://example.test/src/")
    refute html =~ "Engine:"
  end

  test "a program's card opens its sheet with an event, not an address" do
    html =
      render_component(&GameCards.game_card/1,
        game: @program,
        click: "dos_show",
        value: "vitetris",
        testid: "dos-card-vitetris"
      )

    [card] = html |> doc() |> Floki.find(~s([data-testid="dos-card-vitetris"]))
    assert Floki.attribute(card, "phx-click") == ["dos_show"]
    assert Floki.attribute(card, "phx-value-id") == ["vitetris"]
    assert Floki.attribute(card, "href") == []
    assert html =~ "icon_dos_games"
  end

  test "an arcade game's sheet and card read as before: its own icon, its engine, a link" do
    {:ok, game} = GameCatalog.get_arcade("doom_shareware")

    sheet = render_component(&GameSheet.game_sheet/1, game: game)
    assert sheet =~ "Engine:"

    card = render_component(&GameCards.game_card/1, game: game, path: "/games/doom")
    assert card =~ ~s(href="/games/doom")
    refute card =~ "phx-click"
  end
end
