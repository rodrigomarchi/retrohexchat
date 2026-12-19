defmodule RetroHexChatWeb.Site.Pages.Help do
  @moduledoc """
  The help, at `/chat/help` and `/chat/help/:topic`: a CHM-style viewer in a
  document window of its own, so reading it keeps whatever page or
  conversation it was opened from.

  Every topic is an address, and every topic is indexed as an article with its
  breadcrumb. The welcome topic is the help's home and has no address of its
  own: asking for it goes home. A topic that does not exist is a 404, like an
  unknown game: sending it home would be a soft 404 to a search engine.
  """
  use RetroHexChatWeb.Site.Page

  alias Phoenix.HTML.Safe
  alias RetroHexChat.Chat.HelpTopics
  alias RetroHexChatWeb.HelpLive.HelpHelpers
  alias RetroHexChatWeb.{I18n, SEO}

  @default_topic "welcome"

  @impl RetroHexChatWeb.Site.Page
  def slot, do: :help

  @impl RetroHexChatWeb.Site.Page
  def load(params, ctx) do
    case resolve_topic(params) do
      {:ok, topic, canonical_path} ->
        title = page_title(topic)
        description = description(topic)

        {:ok,
         %{
           selected_topic: topic,
           # Before the socket connects only the open category lists its
           # topics: the first HTML is what a search engine reads, and every
           # title repeated on every topic page outweighs the topic itself.
           full_tree: Map.get(ctx, :connected?, false) or topic.id == @default_topic,
           windows: [
             Window.new("help", dgettext("help", "Help — RetroHexChat"), :icon_notepad,
               width: 900,
               height: 620,
               fill: 0.9,
               menu: :help,
               body: &viewer/1
             )
           ],
           page_title: title,
           page_description: description,
           canonical_path: canonical_path,
           og_type: "article",
           json_ld: [
             SEO.breadcrumb_json_ld(breadcrumb_items(topic, canonical_path)),
             SEO.tech_article_json_ld(title, description, canonical_path)
           ]
         }}

      {:redirect, path} ->
        {:redirect, path}

      :not_found ->
        :not_found
    end
  end

  @doc "The help window's body: the viewer, an island of its own."
  @spec viewer(map()) :: Phoenix.LiveView.Rendered.t()
  def viewer(assigns) do
    ~H"""
    <.live_component
      module={RetroHexChatWeb.Site.HelpViewer}
      id="help-viewer"
      selected_topic={@selected_topic}
      full_tree={@full_tree}
    />
    """
  end

  defp resolve_topic(%{"topic" => @default_topic}), do: {:redirect, help_root_path()}

  defp resolve_topic(%{"topic" => topic_id}) do
    case HelpTopics.get_topic(topic_id) do
      nil -> :not_found
      topic -> {:ok, topic, "/chat/help/#{topic.id}"}
    end
  end

  defp resolve_topic(_params), do: {:ok, HelpTopics.get_topic(@default_topic), "/chat/help"}

  defp help_root_path, do: SEO.localized_path("/chat/help", I18n.current_locale())

  # The trail names and links each step in the reader's language, like every
  # other public page's.
  defp breadcrumb_items(%{id: @default_topic}, _canonical_path) do
    [{dgettext("help", "Home"), localized("/")}, {dgettext("help", "Help"), help_root_path()}]
  end

  defp breadcrumb_items(topic, canonical_path) do
    breadcrumb_items(%{id: @default_topic}, canonical_path) ++
      [{topic.title, localized(canonical_path)}]
  end

  defp localized(path), do: SEO.localized_path(path, I18n.current_locale())

  # The topic's summary as a search result shows it, the topic's opening
  # paragraph standing in for one too short to fill the snippet.
  defp description(topic),
    do: SEO.meta_description(topic.description, opening_paragraph(topic))

  defp opening_paragraph(topic) do
    html =
      %{id: topic.id}
      |> HelpHelpers.render_topic_content()
      |> Safe.to_iodata()
      |> IO.iodata_to_binary()

    case Regex.run(~r|<p[^>]*>(.*?)</p>|s, html) do
      [_all, inner] ->
        inner
        |> String.replace(~r/<[^>]+>/, "")
        |> unescape()
        |> String.replace(~r/\s+/u, " ")
        |> String.trim()

      nil ->
        nil
    end
  end

  defp unescape(text) do
    text
    |> String.replace("&quot;", "\"")
    |> String.replace("&#39;", "'")
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&amp;", "&")
  end

  defp page_title(topic), do: dgettext("help", "%{topic} — RetroHexChat Help", topic: topic.title)
end
