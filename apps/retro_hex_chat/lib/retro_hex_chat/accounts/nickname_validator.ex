defmodule RetroHexChat.Accounts.NicknameValidator do
  @moduledoc """
  Validates IRC nicknames per RFC 2812 rules adapted for RetroHexChat.
  Max 16 chars, starts with letter or special, no spaces.
  """
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Nickname

  @max_length 16
  # IRC first-character specials: [ ] \ ^ _ { | }
  @first_char_specials ~c"[]\\^_{|}"
  @valid_nick_pattern ~r/^[a-zA-Z\[\]\\^_\{|\}][a-zA-Z0-9\[\]\\^_`\{|\}\-]*$/

  @spec valid?(String.t()) :: boolean()
  def valid?(nickname) when is_binary(nickname) do
    byte_size(nickname) >= 1 and
      byte_size(nickname) <= @max_length and
      valid_first_char?(nickname) and
      no_spaces?(nickname) and
      valid_characters?(nickname)
  end

  def valid?(_), do: false

  @doc """
  Whether `nickname` has the shape a visitor's name takes — `Guest` and digits,
  in any case. Visitors watching a channel without an account are listed under
  these names, so nobody may register one or switch to one: a member called
  `Guest1234` would be indistinguishable from a visitor.
  """
  @spec guest?(term()) :: boolean()
  # Asked of every name on every list drawn, so a match on the bytes rather
  # than a pattern: "guest" in any case, then one or more digits.
  def guest?(<<prefix::binary-size(5), digits::binary>>) when digits != "" do
    String.downcase(prefix, :ascii) == "guest" and all_digits?(digits)
  end

  def guest?(_nickname), do: false

  defp all_digits?(<<>>), do: true
  defp all_digits?(<<digit, rest::binary>>) when digit in ?0..?9, do: all_digits?(rest)
  defp all_digits?(_other), do: false

  # The server's own services speak under these names, in channels and in
  # replies. A person holding one could put words in a service's mouth.
  @service_names ~w(ChanServ NickServ)

  @doc "The names the server's services speak under."
  @spec service_names() :: [String.t()]
  def service_names, do: @service_names

  @doc "Whether `nickname` is a service's name, in any case."
  @spec service?(term()) :: boolean()
  def service?(nickname) when is_binary(nickname), do: Nickname.member?(@service_names, nickname)
  def service?(_nickname), do: false

  @doc """
  Whether `nickname` belongs to nobody who could sign in with it: a visitor's
  name or a service's.
  """
  @spec reserved?(term()) :: boolean()
  def reserved?(nickname), do: guest?(nickname) or service?(nickname)

  @spec validate(String.t()) :: :ok | {:error, String.t()}
  def validate(nickname) do
    cond do
      not is_binary(nickname) ->
        {:error, dgettext("accounts", "Nickname must be a string")}

      byte_size(nickname) == 0 ->
        {:error, dgettext("accounts", "Nickname cannot be empty")}

      byte_size(nickname) > @max_length ->
        {:error, "Nickname must be at most #{@max_length} characters"}

      not valid_first_char?(nickname) ->
        {:error, dgettext("accounts", "Nickname must start with a letter or special character")}

      not no_spaces?(nickname) ->
        {:error, dgettext("accounts", "Nickname cannot contain spaces")}

      not valid_characters?(nickname) ->
        {:error, dgettext("accounts", "Nickname contains invalid characters")}

      true ->
        :ok
    end
  end

  @spec valid_first_char?(String.t()) :: boolean()
  defp valid_first_char?(<<char, _rest::binary>>) do
    char in ?a..?z or char in ?A..?Z or char in @first_char_specials
  end

  @spec no_spaces?(String.t()) :: boolean()
  defp no_spaces?(nickname), do: not String.contains?(nickname, " ")

  @spec valid_characters?(String.t()) :: boolean()
  defp valid_characters?(nickname), do: Regex.match?(@valid_nick_pattern, nickname)
end
