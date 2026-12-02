defmodule RetroHexChatWeb.Components.UI.TopicBarTest do
  @moduledoc """
  The topic bar holds one line of the topic; the rest is one press away.

  A topic can run to several lines and the bar is one line tall, so the bar's
  text is the trigger of a popover that holds the whole topic — reachable by a
  tap on a phone, a click or the keyboard on a desk.
  """
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest
  import RetroHexChatWeb.Components.UI.TopicBar

  @moduletag :unit

  @topic "Old machines, old games, old friends — and a long topic that does not fit one line"

  test "a topic opens whole from the bar" do
    html = render_component(&topic_bar/1, topic: @topic, channel_name: "#retro")
    doc = LazyHTML.from_fragment(html)

    trigger =
      LazyHTML.query(doc, ~s(details[data-popover] > summary[data-testid="topic-bar-topic"]))

    assert LazyHTML.text(trigger) =~ @topic
    # The trigger is named by the topic itself, so a reader hears the topic
    # rather than a word about it, and a pointer's tooltip shows all of it.
    assert LazyHTML.attribute(trigger, "aria-label") == [@topic]

    panel = LazyHTML.query(doc, ~s([data-testid="topic-bar-full-topic"]))
    assert LazyHTML.text(panel) =~ @topic
  end

  test "a channel without a topic has nothing to open" do
    html = render_component(&topic_bar/1, topic: "", channel_name: "#retro")

    assert html =~ "No topic set"
    refute html =~ "data-popover"
    refute html =~ ~s(data-testid="topic-bar-topic")
  end
end
