defmodule RetroHexChatWeb.Site.Head do
  @moduledoc """
  What the `<head>` of the one desktop says about the address it is at.

  A page of the site names its own title, description, canonical address and
  structured data under fixed keys (`page_title`, `page_description`,
  `canonical_path`, …); `from_page/1` reads them, with the site's defaults for
  any a page leaves out. The chat's
  own addresses — a channel, a member's home — get `for_chat/3`: a title, what
  a shared link's preview says, and `noindex`, because a live conversation is
  not something to put in an index.
  """

  use Gettext, backend: RetroHexChatWeb.Gettext

  alias RetroHexChatWeb.SEO

  @default_title "Retro Hex Chat — Self-hosted chat with P2P calls"

  @type t :: %{
          title: String.t(),
          description: String.t(),
          canonical_path: String.t(),
          canonical_url: String.t(),
          hreflang?: boolean(),
          robots: String.t(),
          og_image: map(),
          og_type: String.t(),
          json_ld: [String.t()]
        }

  @doc "The head a page describes itself with, from the map it loaded."
  @spec from_page(map()) :: t()
  def from_page(page) do
    canonical_path = page[:canonical_path] || "/"
    description = SEO.meta_description(page[:page_description] || default_description())

    %{
      title: SEO.page_title(page[:page_title] || @default_title),
      description: description,
      canonical_path: canonical_path,
      canonical_url: page[:canonical_url] || SEO.canonical_url(canonical_path),
      hreflang?: page[:hreflang_alternates] != false,
      robots: page[:robots] || "index, follow",
      og_image: page[:og_image] || SEO.social_image(),
      og_type: page[:og_type] || "website",
      json_ld: page[:json_ld] || [SEO.software_application_json_ld(description)]
    }
  end

  @doc """
  The head of one of the chat's own addresses: its title and what a shared
  link's preview says about it, never indexed. `canonical_path` is the
  address itself, unprefixed.
  """
  @spec for_chat(String.t(), String.t(), String.t() | nil) :: t()
  def for_chat(title, canonical_path, description \\ nil) do
    %{
      from_page(%{
        page_title: title,
        page_description: description,
        canonical_path: canonical_path,
        json_ld: []
      })
      | hreflang?: false,
        robots: SEO.noindex_content()
    }
  end

  # The home's own summary, in the reader's language: what an address with
  # nothing more particular to say about itself is described as.
  defp default_description do
    dgettext(
      "landing",
      "Run your own chat server with channels, virtual spaces, private P2P calls, channel conferences, bots, and retro games. Open source, self-hosted, and MIT licensed."
    )
  end
end
