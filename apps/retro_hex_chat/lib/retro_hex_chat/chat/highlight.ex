defmodule RetroHexChat.Chat.Highlight do
  @moduledoc """
  Pure-function highlight matching engine.

  Checks message content against a user's own nickname and custom
  highlight words. Returns `{:highlight, color_index}` or `:no_highlight`.

  All matching is whole-word, case-insensitive, and ignores:
  - IRC formatting codes (stripped before matching)
  - Text inside URLs (masked before matching)
  """

  alias RetroHexChat.Nickname

  alias RetroHexChat.Chat.Content
  alias RetroHexChat.Chat.HighlightWord

  @url_pattern ~r{https?://\S+}i

  @doc """
  Checks if `content` contains the user's own nick or any custom highlight words.

  Returns `{:highlight, color_index}` with the winning color index, or `:no_highlight`.
  A `nil` color index means "use the default highlight color" (CSS class `highlight-bg-default`).
  A numeric index (0–15) maps to an IRC color (CSS class `irc-bg-N`).

  ## Priority

  1. Own nick match → default highlight color (`nil`)
  2. Custom words in list order → word's custom color index or default (`nil`)

  ## Exclusions

  - Self-highlight: if `sender_nick == own_nick`, always returns `:no_highlight`
  - URLs: words inside `http://` or `https://` URLs are not matched
  - Formatting: IRC format codes are stripped before matching
  """
  @spec check(String.t(), String.t(), [HighlightWord.t()], String.t()) ::
          {:highlight, non_neg_integer() | nil} | :no_highlight
  def check("", _own_nick, _highlight_words, _sender_nick), do: :no_highlight

  def check(content, own_nick, highlight_words, sender_nick) do
    check(content, :irc, own_nick, highlight_words, sender_nick)
  end

  @spec check(String.t(), Content.format_input(), String.t(), [HighlightWord.t()], String.t()) ::
          {:highlight, non_neg_integer() | nil} | :no_highlight
  def check("", _content_format, _own_nick, _highlight_words, _sender_nick),
    do: :no_highlight

  def check(content, content_format, own_nick, highlight_words, sender_nick) do
    check_visible(visible(content, content_format), own_nick, highlight_words, sender_nick)
  end

  @doc """
  What highlighting reads of a line: its visible text with every link
  blanked out. The same for every reader, so a line sent to many is read once
  and handed to `check_visible/4` for each of them.
  """
  @spec visible(String.t(), Content.format_input()) :: String.t()
  def visible(content, content_format), do: content |> visible_text(content_format) |> mask_urls()

  @doc "`check/5` on a line's `visible/2` text."
  @spec check_visible(String.t(), String.t(), [HighlightWord.t()], String.t()) ::
          {:highlight, non_neg_integer() | nil} | :no_highlight
  def check_visible("", _own_nick, _highlight_words, _sender_nick), do: :no_highlight

  def check_visible(plain, own_nick, highlight_words, sender_nick) do
    if Nickname.equal?(sender_nick, own_nick) do
      :no_highlight
    else
      check_words(plain, own_nick, highlight_words)
    end
  end

  @spec visible_text(String.t(), Content.format_input()) :: String.t()
  defp visible_text(content, content_format) do
    case Content.normalize_format(content_format) do
      {:ok, normalized_format} -> Content.plain_text(content, normalized_format)
      :error -> Content.plain_text(content, :irc)
    end
  end

  @spec check_words(String.t(), String.t(), [HighlightWord.t()]) ::
          {:highlight, non_neg_integer() | nil} | :no_highlight
  defp check_words(plain, own_nick, highlight_words) do
    if whole_word_match?(plain, own_nick) do
      {:highlight, nil}
    else
      check_custom_words(plain, highlight_words)
    end
  end

  @spec check_custom_words(String.t(), [HighlightWord.t()]) ::
          {:highlight, non_neg_integer() | nil} | :no_highlight
  defp check_custom_words(_plain, []), do: :no_highlight

  defp check_custom_words(plain, [word | rest]) do
    if whole_word_match?(plain, word.word) do
      {:highlight, word.bg_color}
    else
      check_custom_words(plain, rest)
    end
  end

  @spec whole_word_match?(String.t(), String.t()) :: boolean()
  defp whole_word_match?(_text, ""), do: false

  # A whole word, ASCII case folded: not preceded nor followed by a word
  # character (`[A-Za-z0-9_]`), so words with other characters in them ("C++",
  # "Nick[away]") still match. Run on every line for every member, so it is a
  # binary search rather than a pattern compiled per word per line.
  defp whole_word_match?(text, word) do
    whole_word_from?(String.downcase(text, :ascii), String.downcase(word, :ascii), 0)
  end

  # Each occurrence from `from` on, overlapping ones included: in "xx x x" the
  # "x x" that stands alone starts inside the one that does not.
  defp whole_word_from?(text, word, from) do
    case :binary.match(text, word, scope: {from, byte_size(text) - from}) do
      :nomatch ->
        false

      {at, size} ->
        (not word_byte_at?(text, at - 1) and not word_byte_at?(text, at + size)) or
          whole_word_from?(text, word, at + 1)
    end
  end

  defp word_byte_at?(_text, at) when at < 0, do: false
  defp word_byte_at?(text, at) when at >= byte_size(text), do: false

  defp word_byte_at?(text, at) do
    byte = :binary.at(text, at)
    byte in ?a..?z or byte in ?0..?9 or byte == ?_
  end

  @doc """
  Blank out every URL in `text`, preserving its length.

  Public because it is not only highlighting that has to answer "is this word
  somebody's name, or is it part of a link" — deciding who a line of text was
  addressed to asks exactly the same question, and a second URL grammar beside
  this one would drift from it on the first odd link.
  """
  @spec mask_urls(String.t()) :: String.t()
  def mask_urls(text) do
    Regex.replace(@url_pattern, text, fn match ->
      String.duplicate(" ", String.length(match))
    end)
  end
end
