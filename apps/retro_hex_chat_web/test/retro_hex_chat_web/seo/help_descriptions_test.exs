defmodule RetroHexChatWeb.SEO.HelpDescriptionsTest do
  @moduledoc """
  Every help topic's page describes itself in what a search result shows:
  never past the snippet, and a summary too short to fill it carried on by
  the topic's own opening paragraph — the same words in the structured data.
  """
  use RetroHexChatWeb.ConnCase, async: true

  alias RetroHexChat.Chat.HelpTopics

  @moduletag :liveview

  defp described(conn, path) do
    doc = conn |> get(path) |> html_response(200) |> Floki.parse_document!()
    [description] = doc |> Floki.find("meta[name=description]") |> Floki.attribute("content")

    article =
      doc
      |> Floki.find(~s(script[type="application/ld+json"]))
      |> Enum.map(&(&1 |> Floki.children() |> Enum.join() |> Jason.decode!()))
      |> Enum.find(&(&1["@type"] == "TechArticle"))

    {description, article}
  end

  for prefix <- ["", "/ja"] do
    @prefix prefix

    test "every topic in #{if prefix == "", do: "/", else: prefix} fits the snippet" do
      for %{id: id} <- HelpTopics.all_topics(), id != "welcome" do
        {description, article} = described(build_conn(), "#{@prefix}/chat/help/#{id}")

        # Chinese and Japanese characters are twice as wide: half as many fit.
        max = if description =~ ~r/[\p{Han}\p{Hiragana}\p{Katakana}]/u, do: 77, else: 155

        assert String.length(description) <= max, "#{id}: #{inspect(description)}"
        assert article["description"] == description
      end
    end
  end

  test "a summary too short for a snippet is carried on by the topic's opening", %{conn: conn} do
    summary = HelpTopics.get_topic("cmd-part").description
    assert String.length(summary) < 70

    {description, _article} = described(conn, "/chat/help/cmd-part")

    assert String.length(description) >= 70
    assert description =~ "channel"
  end
end
