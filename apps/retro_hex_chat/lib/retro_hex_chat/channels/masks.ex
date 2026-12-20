defmodule RetroHexChat.Channels.Masks do
  @moduledoc """
  IRC-style nick mask matching used by channel bans and exceptions.
  """

  @spec matches_any?(Enumerable.t(), String.t() | nil) :: boolean()
  def matches_any?(masks, nickname) do
    Enum.any?(masks, &matches?(&1, nickname))
  end

  @spec matches?(String.t(), String.t() | nil) :: boolean()
  def matches?(_mask, nil), do: false

  def matches?(mask, nickname) do
    nick_pattern =
      mask
      |> to_string()
      |> String.split("!", parts: 2)
      |> List.first()

    nick_pattern != "" and wildcard_match?(nick_pattern, nickname)
  end

  # `*` is any run of characters, `?` any one, everything else itself, ASCII
  # letters in either case; the whole value must match. Asked for every ban
  # and exception on every join, so it walks the two strings rather than
  # compiling a pattern each time.
  defp wildcard_match?(pattern, value) do
    glob(String.downcase(pattern, :ascii), String.downcase(value, :ascii), nil)
  end

  # `star` holds where to resume after the last `*`: the pattern after it, and
  # the value one character further on than it was last tried.
  defp glob(<<?*, pattern::binary>>, value, _star), do: glob(pattern, value, {pattern, value})

  defp glob(<<?\?, pattern::binary>>, <<_char::utf8, value::binary>>, star),
    do: glob(pattern, value, star)

  defp glob(<<char::utf8, pattern::binary>>, <<char::utf8, value::binary>>, star),
    do: glob(pattern, value, star)

  defp glob(<<>>, <<>>, _star), do: true

  defp glob(_pattern, _value, {after_star, <<_char::utf8, rest::binary>>}),
    do: glob(after_star, rest, {after_star, rest})

  defp glob(_pattern, _value, _star), do: false
end
