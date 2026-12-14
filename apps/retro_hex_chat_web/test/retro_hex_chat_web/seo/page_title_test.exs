defmodule RetroHexChatWeb.SEO.PageTitleTest do
  @moduledoc """
  A page's title as a search result shows it (`RetroHexChatWeb.SEO.page_title/1`):
  one too wide drops the site's name, which the result shows on its own.
  """
  use ExUnit.Case, async: true

  alias RetroHexChatWeb.SEO

  test "a title that fits keeps the site's name" do
    assert SEO.page_title("Hex Pong in your browser — Retro Hex Chat") ==
             "Hex Pong in your browser — Retro Hex Chat"
  end

  test "a title too wide drops the site's name, however the language puts it" do
    assert SEO.page_title(
             "Play FreeCell solitaire: Hex FreeCell in your browser — Retro Hex Chat"
           ) ==
             "Play FreeCell solitaire: Hex FreeCell in your browser"

    assert SEO.page_title(
             "Información general sobre la interfaz de usuario — Ayuda de RetroHexChat"
           ) == "Información general sobre la interfaz de usuario"

    assert SEO.page_title("在浏览器中免费玩经典的第一人称射击游戏和冒险游戏 DOOM — Retro Hex Chat") ==
             "在浏览器中免费玩经典的第一人称射击游戏和冒险游戏 DOOM"

    # Mixed scripts within the width keep the name.
    assert SEO.page_title("在浏览器中玩 DOOM: Knee-Deep in the Dead — Retro Hex Chat") =~
             "Retro Hex Chat"
  end

  test "a title too wide with no site's name in its last part is left whole" do
    title = "KolibriOS en ligne : tout un système sur une disquette, dans votre navigateur"

    assert SEO.page_title(title) == title

    assert SEO.page_title(
             "Installer Retro Hex Chat — Trois étapes pour avoir votre propre serveur"
           ) =~ "serveur"
  end

  test "a Chinese or Japanese character is as wide as two letters" do
    assert SEO.display_width("abc") == 3
    assert SEO.display_width("在浏览器") == 8
    assert SEO.display_width("Hex Radio：レトロ") == 17
  end
end
