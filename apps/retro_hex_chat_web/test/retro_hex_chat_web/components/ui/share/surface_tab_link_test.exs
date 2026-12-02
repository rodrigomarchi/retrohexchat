defmodule RetroHexChatWeb.Components.UI.SurfaceTabLinkTest do
  @moduledoc """
  The way back from a surface to the chat.

  The matching way *forward* is gone: an anchor from the chat into a surface was
  a second door into a room whose first door is the card in the conversation,
  and it was the one that skipped the conversation entirely.
  """
  use RetroHexChatWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import RetroHexChatWeb.Components.UI.SurfaceTabLink

  @moduletag :unit

  describe "back_to_chat/1" do
    # The link every surface has had since wave 0. Until now it always
    # navigated, so somebody who came from the chat got a *second* chat — and
    # the first one, holding their channels and their scroll position, was
    # taken over by it.
    test "navigates when there is no chat tab to go back to" do
      html = render_component(&back_to_chat/1, open?: false, testid: "play-back-to-chat")

      assert html =~ ~s(data-phx-link="redirect")
      refute html =~ "phx-hook"
    end

    test "tries the chat tab that exists before opening another" do
      html = render_component(&back_to_chat/1, open?: true, testid: "play-back-to-chat")

      assert html =~ ~s(phx-hook="SurfaceTabLinkHook")
      assert html =~ ~s(data-surface-path="/")
      # Still a real href, so the second click does what the link says.
      assert html =~ ~s(href="/")
      refute html =~ ~s(data-phx-link="redirect")
    end

    # The hook reaches the note through the link's own parent, so a link with no
    # parent of its own is a link whose refusal has nowhere to be said: the first
    # click does nothing and says nothing, and the second opens the second chat
    # this whole component exists to avoid.
    test "carries the note the hook shows when no tab answers" do
      html = render_component(&back_to_chat/1, open?: true, testid: "play-back-to-chat")

      assert html =~ ~s(data-surface-tab-note)
      assert html =~ ~s(data-testid="play-back-to-chat-note")
      assert html =~ ~s(data-visible="false")
    end

    # The status bar's face is the one a finger has to find: the stylesheet
    # sizes it for touch and keeps a status message from cutting it short,
    # through this class.
    test "the status bar's link carries the class its touch size hangs on" do
      for open? <- [true, false] do
        html = render_component(&back_to_chat/1, open?: open?, testid: "play-back-to-chat")
        assert html =~ ~s(class="surface-back-to-chat")
      end
    end

    # A page whose session is over shows a second way back in its middle. Two
    # on one page need two ids, or LiveView crashes on the duplicate, and each
    # needs a note of its own for the hook to find.
    test "a button face with its own id, still asking the open tab first" do
      html =
        render_component(&back_to_chat/1,
          open?: true,
          button: true,
          id: "p2p-left-back-to-chat",
          testid: "p2p-left-back-to-chat"
        )

      assert html =~ ~s(id="p2p-left-back-to-chat")
      assert html =~ ~s(id="p2p-left-back-to-chat-note")
      assert html =~ ~s(phx-hook="SurfaceTabLinkHook")
      assert html =~ "Back to chat"
      refute html =~ ~s(id="surface-back-to-chat")
    end

    test "has no note to show when there is no tab to fail to reach" do
      html = render_component(&back_to_chat/1, open?: false, testid: "play-back-to-chat")

      refute html =~ ~s(data-surface-tab-note)
    end
  end
end
