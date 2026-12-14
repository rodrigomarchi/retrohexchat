defmodule RetroHexChatWeb.SEO.MetaDescriptionTest do
  @moduledoc """
  A page's description as a search result shows it
  (`RetroHexChatWeb.SEO.meta_description/2`): whole sentences that fit, and a
  page's own opening for a summary too short to fill the snippet.
  """
  use ExUnit.Case, async: true

  import RetroHexChatWeb.SEO, only: [meta_description: 1, meta_description: 2]

  @sentence "Every channel keeps its own list of who may speak in it."

  test "a description that fits is left as it is" do
    assert meta_description(@sentence <> " " <> @sentence) == @sentence <> " " <> @sentence
  end

  test "a long one keeps the whole sentences that fit" do
    long = Enum.join(List.duplicate(@sentence, 4), " ")

    assert meta_description(long) == @sentence <> " " <> @sentence
  end

  test "a short first sentence before one too long goes on into it, cut at a word" do
    long =
      "Join a conference of the channel. " <>
        String.duplicate("Everyone in it hears and sees everyone else ", 5) <> "."

    cut = meta_description(long)

    assert String.starts_with?(cut, "Join a conference of the channel. Everyone in it hears")
    assert String.length(cut) in 70..155
    assert String.ends_with?(cut, "…")
  end

  test "a first sentence too long on its own is cut at a word, and says so" do
    long = String.duplicate("word ", 40) <> "ending"
    cut = meta_description(long)

    assert String.length(cut) <= 155
    assert String.ends_with?(cut, "word…")
  end

  test "a short one with nothing to add stays short" do
    assert meta_description("Leave a channel.") == "Leave a channel."
  end

  test "a short one gives way to the page's opening when that fills the snippet" do
    opening = "Leave the current channel or another one, with a parting message. #{@sentence}"

    assert meta_description("Leave a channel.", opening) == opening
  end

  test "a short opening is added after the description, without what it already says" do
    assert meta_description("Leave a channel.", "Leave a channel. Others see you go.") ==
             "Leave a channel. Others see you go."

    assert meta_description(
             "Leave a channel, saying goodbye.",
             "Your parting words go to everybody in the channel you leave."
           ) ==
             "Leave a channel, saying goodbye. Your parting words go to everybody in the channel you leave."
  end

  test "Chinese and Japanese fill a snippet with half as many characters, with no space between sentences" do
    sentence = "チャンネルは、複数のユーザーが会話できるチャットルームです。"
    long = String.duplicate(sentence, 4)

    assert meta_description(long) == String.duplicate(sentence, 2)
    assert String.length(meta_description(long)) <= 77
  end

  test "a Chinese or Japanese sentence too long is cut at a clause, not at a stray space" do
    long = "長い一覧 は" <> String.duplicate("最後まで来ると、次の項目がすぐに表示されます", 4) <> "。"
    cut = meta_description(long)

    assert String.length(cut) <= 77
    assert String.length(cut) > 38
    assert String.ends_with?(cut, "…")
  end
end
