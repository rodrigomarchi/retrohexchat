defmodule RetroHexChatWeb.SEO do
  @moduledoc """
  SEO helpers for public URLs and search metadata.
  """

  alias RetroHexChat.Games.Catalog
  alias RetroHexChatWeb.I18n
  alias RetroHexChatWeb.I18n.Locales
  alias RetroHexChatWeb.PublicPages
  alias RetroHexChatWeb.ShowcaseCatalog

  @default_origin "https://retrohexchat.app"
  @social_image_path "/images/social/retrohexchat_og.png"
  @social_image_width 1200
  @social_image_height 630
  @social_image_type "image/png"

  # A search result shows about this much of a description before it cuts it,
  # and a shorter one leaves the snippet to whatever the engine picks.
  @description_max 155
  @description_min 70
  @sentence_end ~r/(?<=[.!?])\s+|(?<=[。！？])/u
  # A search result's title holds about this many Latin letters; a Chinese or
  # Japanese character takes the room of two.
  @title_width 65
  @wide ~r/[\p{Han}\p{Hiragana}\p{Katakana}\p{Hangul}\x{3000}-\x{303F}\x{FF00}-\x{FFEF}]/u

  @spec origin() :: String.t()
  def origin do
    :retro_hex_chat_web
    |> Application.get_env(:public_origin, @default_origin)
    |> to_string()
    |> String.trim()
    |> String.trim_trailing("/")
    |> case do
      "" -> @default_origin
      origin -> origin
    end
  end

  @spec canonical_url(String.t(), String.t() | nil) :: String.t()
  def canonical_url(path, locale \\ I18n.current_locale()) do
    path
    |> localized_path(locale)
    |> site_url()
  end

  @spec site_url(String.t()) :: String.t()
  def site_url(path), do: origin() <> normalize_path(path)

  @typedoc "The picture a page is shared with."
  @type social_image :: %{
          url: String.t(),
          width: pos_integer(),
          height: pos_integer(),
          type: String.t(),
          alt: String.t()
        }

  @doc "The site's own sharing card, for every page without a picture of its own."
  @spec social_image() :: social_image()
  def social_image do
    %{
      url: social_image_url(),
      width: @social_image_width,
      height: @social_image_height,
      type: @social_image_type,
      alt: "Retro Hex Chat peer-to-peer chat preview"
    }
  end

  @spec social_image_url() :: String.t()
  def social_image_url, do: site_url(@social_image_path)

  @spec social_image_width() :: pos_integer()
  def social_image_width, do: @social_image_width

  @spec social_image_height() :: pos_integer()
  def social_image_height, do: @social_image_height

  @spec social_image_type() :: String.t()
  def social_image_type, do: @social_image_type

  @spec alternate_links(String.t()) :: [%{href: String.t(), hreflang: String.t()}]
  def alternate_links(path) do
    locale_links =
      Enum.map(Locales.enabled(), fn locale ->
        %{
          hreflang: locale.bcp47,
          href: canonical_url(path, locale.code)
        }
      end)

    locale_links ++
      [
        %{
          hreflang: "x-default",
          href: canonical_url(path, I18n.default_locale())
        }
      ]
  end

  @spec open_graph_alternate_locales() :: [String.t()]
  def open_graph_alternate_locales do
    current_locale = I18n.current_locale()

    Locales.enabled()
    |> Enum.reject(&(&1.code == current_locale))
    |> Enum.map(& &1.open_graph)
  end

  @spec landing_paths() :: [String.t()]
  def landing_paths, do: PublicPages.paths()

  @spec localized_locale_segments() :: [String.t()]
  def localized_locale_segments do
    Locales.enabled()
    |> Enum.reject(&(&1.code == I18n.default_locale()))
    |> Enum.map(& &1.bcp47)
  end

  @spec localized_urls(String.t()) :: [
          %{href: String.t(), hreflang: String.t(), locale: String.t()}
        ]
  def localized_urls(path) do
    Enum.map(Locales.enabled(), fn locale ->
      %{
        locale: locale.code,
        hreflang: locale.bcp47,
        href: canonical_url(path, locale.code)
      }
    end)
  end

  @spec noindex_content() :: String.t()
  def noindex_content, do: "noindex, nofollow, noarchive"

  @spec locale_segment(String.t() | nil) :: String.t() | nil
  def locale_segment(locale) do
    normalized_locale = I18n.normalize_locale(locale)

    cond do
      is_nil(normalized_locale) -> nil
      normalized_locale == I18n.default_locale() -> nil
      true -> Locales.bcp47(normalized_locale)
    end
  end

  @spec locale_from_segment(String.t() | nil) :: String.t() | nil
  def locale_from_segment(segment), do: I18n.normalize_locale(segment)

  @spec software_application_json_ld(String.t()) :: String.t()
  def software_application_json_ld(description) do
    %{
      "@context" => "https://schema.org",
      "@type" => "SoftwareApplication",
      "name" => "Retro Hex Chat",
      "applicationCategory" => "CommunicationApplication",
      "operatingSystem" => "Web",
      "description" => description,
      "license" => "https://opensource.org/licenses/MIT",
      "url" => site_url("/"),
      "image" => social_image_url(),
      "author" => %{
        "@type" => "Person",
        "name" => "Rodrigo Marchi"
      },
      "offers" => %{
        "@type" => "Offer",
        "price" => "0",
        "priceCurrency" => "USD"
      }
    }
    |> Jason.encode!()
  end

  @doc """
  The site itself, stated once.

  `SoftwareApplication` used to be emitted on all ninety-eight landing URLs with
  `url` pointing at `/` on every one of them — the same entity claimed ninety-
  eight times. The application is described where it lives, on the home page,
  and the other pages describe themselves.
  """
  @spec website_json_ld() :: String.t()
  def website_json_ld do
    %{
      "@context" => "https://schema.org",
      "@type" => "WebSite",
      "name" => "Retro Hex Chat",
      "url" => site_url("/"),
      "inLanguage" => Enum.map(Locales.enabled(), & &1.bcp47)
    }
    |> Jason.encode!()
  end

  @spec organization_json_ld() :: String.t()
  def organization_json_ld do
    %{
      "@context" => "https://schema.org",
      "@type" => "Organization",
      "name" => "Retro Hex Chat",
      "url" => site_url("/"),
      "logo" => social_image_url(),
      "sameAs" => ["https://github.com/rodrigomarchi/retrohexchat"]
    }
    |> Jason.encode!()
  end

  @doc """
  A page of questions and the answers it actually prints.

  The caller passes the same list the page renders from, never a second copy:
  structured data that quotes an answer the page no longer gives is worse than
  no structured data, because a search engine will show it.
  """
  @spec faq_page_json_ld([{String.t(), String.t()}], String.t()) :: String.t()
  def faq_page_json_ld(questions, path) do
    %{
      "@context" => "https://schema.org",
      "@type" => "FAQPage",
      "url" => canonical_url(path),
      "mainEntity" =>
        Enum.map(questions, fn {question, answer} ->
          %{
            "@type" => "Question",
            "name" => question,
            "acceptedAnswer" => %{"@type" => "Answer", "text" => answer}
          }
        end)
    }
    |> Jason.encode!()
  end

  @doc """
  One help topic, as the documentation it is.
  """
  @spec tech_article_json_ld(String.t(), String.t(), String.t()) :: String.t()
  def tech_article_json_ld(title, description, path) do
    %{
      "@context" => "https://schema.org",
      "@type" => "TechArticle",
      "headline" => title,
      "description" => description,
      "url" => canonical_url(path),
      "inLanguage" => Locales.bcp47(I18n.current_locale()),
      "isPartOf" => %{
        "@type" => "WebSite",
        "name" => "Retro Hex Chat",
        "url" => site_url("/")
      },
      "publisher" => %{"@type" => "Organization", "name" => "Retro Hex Chat"}
    }
    |> Jason.encode!()
  end

  @doc """
  Structured data for a showcase page.

  The index is a collection; a component page is the source code it documents.
  """
  @spec showcase_json_ld(String.t(), String.t(), String.t()) :: String.t()
  def showcase_json_ld("index", title, description) do
    %{
      "@context" => "https://schema.org",
      "@type" => "CollectionPage",
      "name" => title,
      "description" => description,
      "url" => site_url(ShowcaseCatalog.root()),
      "isPartOf" => %{"@type" => "WebSite", "name" => "Retro Hex Chat", "url" => site_url("/")}
    }
    |> Jason.encode!()
  end

  def showcase_json_ld(id, title, description) do
    %{
      "@context" => "https://schema.org",
      "@type" => "SoftwareSourceCode",
      "name" => title,
      "description" => description,
      "url" => site_url(ShowcaseCatalog.canonical_path(id)),
      "programmingLanguage" => "Elixir",
      "runtimePlatform" => "Phoenix LiveView",
      "license" => "https://opensource.org/licenses/MIT",
      "isPartOf" => %{
        "@type" => "CollectionPage",
        "name" => "RetroHexChat Component Showcase",
        "url" => site_url(ShowcaseCatalog.root())
      }
    }
    |> Jason.encode!()
  end

  @doc """
  A game's page as `VideoGame` structured data. Its `url` and `inLanguage` are
  the page's own: on `/pt-BR/games/x` they name that page, not the English one.
  There is no rating to offer, so the markup describes rather than competes for
  a rich result. `plays` is how many matches have been played — for an arcade
  game, how many times it was started — when the game keeps count.
  """
  @spec video_game_json_ld(map(), String.t(), non_neg_integer() | nil) :: String.t()
  def video_game_json_ld(game, path, plays \\ nil) do
    %{
      "@context" => "https://schema.org",
      "@type" => "VideoGame",
      "name" => game.name,
      "description" => game.description,
      "url" => canonical_url(path),
      "inLanguage" => I18n.html_lang(),
      "gamePlatform" => "Web browser",
      "operatingSystem" => "Web browser",
      "applicationCategory" => "GameApplication",
      "playMode" => play_mode(game),
      "isAccessibleForFree" => true,
      "offers" => %{"@type" => "Offer", "price" => "0", "priceCurrency" => "USD"}
    }
    |> put_image(game)
    |> put_genre(game)
    |> put_plays(plays)
    |> Jason.encode!(escape: :html_safe)
  end

  @doc """
  A program of the site that runs in the browser — Hex Paint, ASCII Art — as
  schema.org's `WebApplication`, described on its own page: its name, what it
  does, its picture and that page's address, in the page's language.
  """
  @spec web_application_json_ld(String.t(), String.t(), String.t(), String.t()) :: String.t()
  def web_application_json_ld(name, description, path, image_url) do
    %{
      "@context" => "https://schema.org",
      "@type" => "WebApplication",
      "name" => name,
      "description" => description,
      "url" => canonical_url(path),
      "image" => image_url,
      "inLanguage" => I18n.html_lang(),
      "applicationCategory" => "DesignApplication",
      "browserRequirements" => "Requires JavaScript",
      "operatingSystem" => "Web browser",
      "isAccessibleForFree" => true,
      "offers" => %{"@type" => "Offer", "price" => "0", "priceCurrency" => "USD"}
    }
    |> Jason.encode!(escape: :html_safe)
  end

  # A game of cards says so, for a search that asks for one.
  defp put_genre(data, %{id: id})
       when id in ~w(hex_solitaire hex_solitaire_draw3 hex_freecell hex_spider hex_spider_2suits
                     hex_spider_4suits),
       do: Map.put(data, "genre", "Card game")

  # A minefield is a puzzle, for a search that asks for one.
  defp put_genre(data, %{id: id})
       when id in ~w(hex_mines hex_mines_intermediate hex_mines_expert),
       do: Map.put(data, "genre", "Puzzle")

  defp put_genre(data, %{id: id}) when id in ~w(hex_sudoku hex_sudoku_medium hex_sudoku_hard),
    do: Map.put(data, "genre", "Puzzle")

  defp put_genre(data, %{id: id}) when id in ~w(hex_blocks hex_blocks_sprint),
    do: Map.put(data, "genre", "Puzzle")

  defp put_genre(data, _game), do: data

  # An arcade game and a one-player Retro Game are played alone.
  defp play_mode(%{kind: :arcade}), do: "SinglePlayer"

  defp play_mode(game),
    do: if(Catalog.solo_only?(game.id), do: "SinglePlayer", else: "MultiPlayer")

  defp put_plays(data, plays) when is_integer(plays) and plays > 0 do
    Map.put(data, "interactionStatistic", %{
      "@type" => "InteractionCounter",
      "interactionType" => %{"@type" => "PlayAction"},
      "userInteractionCount" => plays
    })
  end

  defp put_plays(data, _plays), do: data

  defp put_image(data, %{screenshot: %{path: path}}), do: Map.put(data, "image", site_url(path))
  defp put_image(data, _game), do: data

  @spec breadcrumb_json_ld([{String.t(), String.t()}]) :: String.t()
  def breadcrumb_json_ld(items) do
    %{
      "@context" => "https://schema.org",
      "@type" => "BreadcrumbList",
      "itemListElement" =>
        items
        |> Enum.with_index(1)
        |> Enum.map(fn {{name, path}, position} ->
          %{
            "@type" => "ListItem",
            "position" => position,
            "name" => name,
            "item" => site_url(path)
          }
        end)
    }
    |> Jason.encode!()
  end

  @spec localized_path(String.t(), String.t() | nil) :: String.t()
  def localized_path(path, locale) do
    normalized_path = path |> normalize_path() |> strip_locale_prefix()
    normalized_locale = I18n.normalize_locale(locale) || I18n.default_locale()

    case locale_segment(normalized_locale) do
      nil -> normalized_path
      segment -> prefix_path(segment, normalized_path)
    end
  end

  defp normalize_path(nil), do: "/"
  defp normalize_path(""), do: "/"
  defp normalize_path("http" <> _rest = url), do: URI.parse(url).path || "/"
  defp normalize_path("/" <> _rest = path), do: path
  defp normalize_path(path), do: "/" <> path

  defp strip_locale_prefix(path) do
    case String.split(path, "/", parts: 3) do
      ["", segment] ->
        if locale_from_segment(segment), do: "/", else: path

      ["", segment, rest] ->
        if locale_from_segment(segment), do: "/" <> rest, else: path

      _other ->
        path
    end
  end

  defp prefix_path(segment, "/"), do: "/" <> segment
  defp prefix_path(segment, path), do: "/" <> segment <> path

  @doc """
  A page's description as a search result shows it: one that runs past what
  a snippet holds keeps the whole sentences that fit, and one too short to
  fill it gives way to `more` (the opening of the page's own text, when it
  has one) — alone if that fills the snippet, or after the description; when
  neither fills it, the longer says the most. The
  words are the page's own, already in the reader's language: nothing is
  written for the snippet alone.

  A snippet holds about #{@description_max} characters, and half as many in
  Chinese or Japanese, whose characters are twice as wide.
  """
  @spec meta_description(String.t(), String.t() | nil) :: String.t()
  def meta_description(text, more \\ nil) do
    text = squish(text)
    {min, max} = limits(text)

    cond do
      String.length(text) > max ->
        fit(sentences(text), {min, max})

      String.length(text) < min and is_binary(more) ->
        more = squish(more)

        candidates = [fit(sentences(more), {min, max}), extend(text, more, max)]

        Enum.find(candidates, &(String.length(&1) in min..max)) ||
          Enum.max_by(candidates, &String.length/1)

      true ->
        text
    end
  end

  defp limits(text) do
    if Regex.match?(~r/[\p{Han}\p{Hiragana}\p{Katakana}]/u, text),
      do: {div(@description_min, 2), div(@description_max, 2)},
      else: {@description_min, @description_max}
  end

  # The sentences of `more` the description does not already say, while they
  # fit; when the next one does not, as much of it as fits, cut at a word.
  defp extend(text, more, max) do
    more
    |> sentences()
    |> Enum.reject(&String.contains?(text, &1))
    |> Enum.reduce_while(text, fn sentence, acc ->
      joined = join(acc, sentence)

      if String.length(joined) <= max,
        do: {:cont, joined},
        else: {:halt, cut_at_word(joined, max)}
    end)
  end

  # Whole sentences while they fit; when they come short of a snippet, as
  # much of the next one as fits, cut at a word, and a first sentence too long
  # on its own is cut the same way. Cut, it says so: a description that ends
  # mid-word ("…started it al") reads as broken in the one place a page is
  # judged.
  defp fit([], _limits), do: ""

  defp fit(sentences, {min, max}) do
    {fitted, rest} = take_whole(sentences, max)

    cond do
      fitted == "" -> cut_at_word(hd(sentences), max)
      String.length(fitted) < min and rest != [] -> cut_at_word(join(fitted, hd(rest)), max)
      true -> fitted
    end
  end

  defp take_whole(sentences, max) do
    Enum.reduce_while(sentences, {"", sentences}, fn sentence, {acc, [_ | rest]} ->
      joined = if acc == "", do: sentence, else: join(acc, sentence)

      if String.length(joined) <= max,
        do: {:cont, {joined, rest}},
        else: {:halt, {acc, [sentence | rest]}}
    end)
  end

  defp cut_at_word(text, max) do
    head = String.slice(text, 0, max - 1)

    words =
      cond do
        # Chinese and Japanese put no space between words: a clause ends at a
        # comma, and failing that any character is a word's edge.
        Regex.match?(@wide, head) ->
          case Regex.run(~r/^(.*[，、,])/u, head) do
            [_all, clause] when byte_size(clause) * 2 > byte_size(head) -> clause
            _no_clause -> head
          end

        match = Regex.run(~r/^(.*)\s\S*$/su, head) ->
          Enum.at(match, 1)

        true ->
          head
      end

    String.trim_trailing(words, " ,;:—-，、") <> "…"
  end

  # Chinese and Japanese sentences follow one another with no space between.
  defp join(text, sentence) do
    if String.ends_with?(text, ["。", "！", "？"]),
      do: text <> sentence,
      else: text <> " " <> sentence
  end

  defp sentences(text),
    do: text |> String.split(@sentence_end, trim: true) |> Enum.map(&String.trim/1)

  defp squish(text), do: text |> String.replace(~r/\s+/u, " ") |> String.trim()

  @doc """
  A page's title as a search result shows it. One too wide for the result
  drops its closing " — RetroHexChat" part (the site's name, which the result
  shows on its own line anyway); a title still too wide after that is the
  page's own words, and is left whole rather than cut.
  """
  @spec page_title(String.t()) :: String.t()
  def page_title(title) do
    with true <- display_width(title) > @title_width,
         [_all, head] <- Regex.run(~r/^(.*\S)\s+—\s+[^—]*Retro\s?Hex\s?Chat[^—]*$/u, title) do
      head
    else
      _fits_or_no_suffix -> title
    end
  end

  @doc "How wide `text` reads, in Latin letters: a Chinese or Japanese character is two."
  @spec display_width(String.t()) :: non_neg_integer()
  def display_width(text) do
    text
    |> String.graphemes()
    |> Enum.reduce(0, fn char, width -> width + if(Regex.match?(@wide, char), do: 2, else: 1) end)
  end
end
