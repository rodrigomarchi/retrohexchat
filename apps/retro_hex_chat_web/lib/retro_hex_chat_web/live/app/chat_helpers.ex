defmodule RetroHexChatWeb.App.ChatHelpers do
  @moduledoc """
  Shared helper functions for app LiveViews.
  Extracted from ChatLive private functions to enable reuse across app modules.
  """

  use Gettext, backend: RetroHexChatWeb.Gettext

  alias RetroHexChat.Accounts.{NickColors, Session}
  alias RetroHexChat.Chat.{Content, URLDetector}
  alias RetroHexChat.Chat.Content.Html
  alias RetroHexChat.Chat.CustomEmojis
  alias RetroHexChat.Chat.EmojiData
  alias RetroHexChatWeb.RenderedContent
  alias RetroHexChatWeb.Timezone

  @nick_color_count 12

  @spec build_nick_color_fn(Session.t()) :: (String.t() -> String.t())
  def build_nick_color_fn(session) do
    fn nickname ->
      case NickColors.color_index_for(session.nick_colors, nickname) do
        nil -> default_nick_color(nickname)
        irc_index -> "irc-fg-#{irc_index}"
      end
    end
  end

  @doc """
  Deterministic nick color class from the nickname hash, with no per-user
  overrides. Used by surfaces without a `%Session{}` (e.g. the P2P lobby).
  """
  @spec default_nick_color(String.t()) :: String.t()
  def default_nick_color(nickname),
    do: "nick-color-#{:erlang.phash2(nickname, @nick_color_count)}"

  @spec format_content(String.t(), boolean()) :: String.t()
  def format_content(content, strip_formatting) do
    format_content(content, "irc", strip_formatting)
  end

  @spec format_content(String.t(), Content.format_input(), boolean()) :: String.t()
  def format_content(content, content_format, strip_formatting) do
    format = normalize_content_format(content_format)

    # The same line is drawn for every screen it reaches: drawn once, kept
    # with the server's emoji generation it was drawn under.
    RenderedContent.fetch(
      {:html, content, format, strip_formatting, CustomEmojis.generation()},
      fn -> format_as(content, format, strip_formatting) end
    )
  end

  # A block of art is a picture: its `#` runs and colons are drawing, not
  # channels, emoji or links. Without colours it is the same block in one ink.
  defp format_as(content, :irc_art, false) do
    {:safe, html} = Content.render_html(content, :irc_art)
    html
  end

  defp format_as(content, :irc_art, true) do
    rows =
      content
      |> Content.plain_text(:irc_art)
      |> Phoenix.HTML.html_escape()
      |> Phoenix.HTML.safe_to_string()

    ~s(<pre class="irc-art">) <> rows <> "</pre>"
  end

  defp format_as(content, normalized_format, strip_formatting) do
    html =
      if strip_formatting do
        content |> Content.strip_formatting(normalized_format) |> URLDetector.linkify()
      else
        {:safe, raw} = Content.render_html(content, normalized_format)
        maybe_linkify_rendered_html(raw, normalized_format)
      end

    html |> linkify_channels() |> emojify()
  end

  defp normalize_content_format(content_format) do
    case Content.normalize_format(content_format) do
      {:ok, normalized_format} -> normalized_format
      :error -> :irc
    end
  end

  defp maybe_linkify_rendered_html(html, :markdown), do: html
  defp maybe_linkify_rendered_html(html, _content_format), do: URLDetector.linkify_html(html)

  @spec linkify_channels(String.t()) :: String.t()
  def linkify_channels(html) do
    Html.rewrite_text(html, &linkify_channel_part/1)
  end

  @doc """
  Turns `:name:` into the picture this server answers to.

  Runs over the **text** of the rendered markup rather than the source, for the
  same reason the channel links do: a replacement made before rendering would
  put an `<img>` through the escaper, and one made blindly over the HTML would
  rewrite the inside of an attribute.

  A name this server does not have is left exactly as it was typed. An unknown
  `:money:` is a word somebody wrote, and turning it into a broken image would
  be the feature inventing a failure that nobody caused.
  """
  @spec emojify(String.t()) :: String.t()
  def emojify(html) do
    if CustomEmojis.count() == 0 do
      html
    else
      Html.rewrite_text(html, &emojify_part/1)
    end
  end

  @emoji_name_regex ~r/:([a-z0-9_]{2,32}):/i

  defp emojify_part(text) do
    Regex.replace(@emoji_name_regex, text, fn match, name ->
      case CustomEmojis.get(name) do
        nil -> match
        emoji -> emoji_img(emoji)
      end
    end)
  end

  # The name is an administrator's input and it lands inside two attributes, so
  # it is escaped here rather than trusted for having come from an administrator.
  defp emoji_img(emoji) do
    label = Html.escape(":#{emoji.name}:")

    ~s(<img class="chat-emoji" src="/chat/emoji/#{emoji.id}" alt="#{label}" ) <>
      ~s(title="#{label}" data-emoji-id="#{emoji.id}" loading="lazy" />)
  end

  @channel_name_regex ~r/#[a-zA-Z][a-zA-Z0-9_-]{0,49}/

  defp linkify_channel_part(text) do
    Regex.replace(@channel_name_regex, text, fn match ->
      ~s(<span class="chat-channel-link" data-channel="#{match}">#{match}</span>)
    end)
  end

  @doc """
  Formats a message timestamp. Bare (no brackets): narration draws mIRC's
  brackets in CSS, and the head of a speaker's run prints the time plain.
  """
  @spec format_time(DateTime.t() | any(), atom(), String.t()) :: String.t()
  def format_time(%DateTime{} = dt, :hh_mm, tz),
    do: dt |> Timezone.shift(tz) |> Calendar.strftime("%H:%M")

  def format_time(%DateTime{} = dt, :hh_mm_ss, tz),
    do: dt |> Timezone.shift(tz) |> Calendar.strftime("%H:%M:%S")

  def format_time(%DateTime{} = dt, :dd_mm_hh_mm, tz),
    do: dt |> Timezone.shift(tz) |> Calendar.strftime("%d/%m %H:%M")

  def format_time(%DateTime{} = dt, :dd_mm_yyyy, tz),
    do: dt |> Timezone.shift(tz) |> Calendar.strftime("%d/%m/%Y")

  def format_time(_, :none, _tz), do: ""

  def format_time(%DateTime{} = dt, _, tz),
    do: dt |> Timezone.shift(tz) |> Calendar.strftime("%H:%M")

  def format_time(_, _, _tz), do: "--:--"

  @spec format_edit_timestamp(DateTime.t() | any(), String.t()) :: String.t()
  def format_edit_timestamp(%DateTime{} = dt, tz) do
    dt |> Timezone.shift(tz) |> Calendar.strftime("%H:%M %d/%m/%Y")
  end

  def format_edit_timestamp(_, _tz), do: "--:--"

  @doc """
  Whether a line is nothing but one to three emoji, which the conversation
  prints large: a lone 🙃 is the whole message, not a footnote to one.
  """
  @spec emoji_only?(String.t() | nil) :: boolean()
  def emoji_only?(content) when is_binary(content) do
    graphemes = content |> String.replace(~r/\s+/u, "") |> String.graphemes()

    graphemes != [] and length(graphemes) <= 3 and Enum.all?(graphemes, &emoji?/1)
  end

  def emoji_only?(_content), do: false

  defp emoji?(grapheme),
    do: EmojiData.known?(grapheme) or EmojiData.known?(String.replace(grapheme, "\u{FE0F}", ""))

  @doc """
  The date a day of conversation is labelled with, already in the reader's
  calendar. Numeric, like every other date the chat prints: a "Today" label
  would go stale in a tab left open past midnight.
  """
  @spec format_day(Date.t()) :: String.t()
  def format_day(%Date{} = date), do: Calendar.strftime(date, "%d/%m/%Y")

  @spec format_datetime(DateTime.t() | any(), String.t()) :: String.t() | nil
  def format_datetime(%DateTime{} = dt, tz) do
    dt |> Timezone.shift(tz) |> Calendar.strftime("%d/%m/%Y %H:%M")
  end

  def format_datetime(_, _tz), do: nil

  @doc """
  Formats a session duration (in seconds) as a compact `MMm SSs` string, or
  `HHh MMm` once it passes an hour. Returns `nil` for a missing/invalid value so
  callers can omit the line entirely.
  """
  @spec format_duration(integer() | any()) :: String.t() | nil
  def format_duration(seconds) when is_integer(seconds) and seconds >= 0 do
    hours = div(seconds, 3600)
    minutes = div(rem(seconds, 3600), 60)
    secs = rem(seconds, 60)

    if hours > 0 do
      dgettext("chat", "%{hours}h %{minutes}m", hours: hours, minutes: pad2(minutes))
    else
      dgettext("chat", "%{minutes}m %{seconds}s", minutes: pad2(minutes), seconds: pad2(secs))
    end
  end

  def format_duration(_), do: nil

  defp pad2(n), do: String.pad_leading(Integer.to_string(n), 2, "0")

  @spec highlight_bg_class(map()) :: String.t()
  def highlight_bg_class(%{highlighted: true, highlight_color: nil}), do: " highlight-bg-default"
  def highlight_bg_class(%{highlighted: true, highlight_color: idx}), do: " irc-bg-#{idx}"
  def highlight_bg_class(_), do: ""

  @spec input_placeholder(map()) :: String.t()
  def input_placeholder(assigns) do
    cond do
      assigns.show_status_tab ->
        dgettext("chat", "Type a command — / for list")

      assigns.session.active_pm != nil ->
        dgettext("chat", "Message to %{target} — / for commands",
          target: assigns.session.active_pm
        )

      assigns.session.active_channel != nil ->
        dgettext("chat", "Message to %{target} — / for commands",
          target: assigns.session.active_channel
        )

      true ->
        dgettext("chat", "Type a command — / for list")
    end
  end
end
