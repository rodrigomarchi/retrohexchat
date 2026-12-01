defmodule RetroHexChatWeb.HelpLive.HelpContextMenusTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1, render_component: 2]

  alias RetroHexChatWeb.Components.UI.{ChatContextMenu, NicklistContextMenu}
  alias RetroHexChatWeb.HelpLive.HelpHelpers

  @moduletag :unit

  # The help names the menus' items one by one, so it is read against the
  # menus themselves: every item an operator can see on someone else's
  # nickname is named on the page, and nothing the menus no longer have is.
  describe "the Context Menus page" do
    test "names every item of the nickname menu in a chat message" do
      page = page_text("feature-context-menus")

      missing =
        (&ChatContextMenu.chat_context_menu/1)
        |> labels(type: :nick, on_action: "chat_context_action")
        |> Enum.reject(&String.contains?(page, &1))

      assert missing == []
    end

    test "names the items the user list adds" do
      page = page_text("feature-context-menus")

      assert page =~ "Set Nick Color"
      assert page =~ "Invite to Channel..."
    end
  end

  describe "the Context Menu page" do
    test "names every item of the user list's menu" do
      page = page_text("ui-context-menu")

      missing =
        (&NicklistContextMenu.nicklist_context_menu/1)
        |> labels(on_action: "nicklist_context_action")
        |> Enum.map(&String.replace(&1, " (PM)", ""))
        |> Enum.map(&String.replace(&1, ~r/^(Give|Remove) /, ""))
        |> Enum.map(&String.replace(&1, ~r/ \([+-][ov]\)$/, ""))
        |> Enum.map(&String.replace(&1, " (channel)", ""))
        |> Enum.reject(&String.contains?(page, &1))

      assert missing == []
    end
  end

  test "no page names an item the menus no longer have" do
    pages = page_text("ui-context-menu") <> page_text("feature-context-menus")

    for gone <- ["Audio Call", "Video Call", "Send File", "Copy Selected Text"] do
      refute pages =~ gone
    end
  end

  defp labels(component, attrs) do
    component
    |> render_component(
      Keyword.merge(
        [
          visible: true,
          target_nick: "Target",
          viewer_nick: "Viewer",
          viewer_is_op: true,
          viewer_is_identified: true,
          is_target_registered: true,
          is_target_watchable: true
        ],
        attrs
      )
    )
    |> Floki.parse_document!()
    |> Floki.find(~s([data-testid^="context-menu-item-"]))
    |> Enum.map(&(&1 |> Floki.text() |> String.trim()))
    |> Enum.reject(&(&1 == ""))
  end

  defp page_text(id) do
    %{id: id}
    |> HelpHelpers.render_topic_content()
    |> rendered_to_string()
    |> Floki.parse_fragment!()
    |> Floki.text(sep: " ")
    |> String.replace(~r/\s+/, " ")
  end
end
