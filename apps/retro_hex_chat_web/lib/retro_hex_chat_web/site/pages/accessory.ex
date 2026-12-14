defmodule RetroHexChatWeb.Site.Pages.Accessory do
  @moduledoc """
  What every program's public page shares — the desktop PCs', Hex Paint's,
  ASCII Art's and Hex Radio's (`Site.Pages.ProgramPage`): the pictures `make
  tools.shots` took of the real desktop, their sizes read at compile time from
  its `manifest.json`, and what a page says about itself to a browser and a
  search engine (`head/1`).
  """

  use Gettext, backend: RetroHexChatWeb.Gettext

  alias RetroHexChatWeb.PublicPages
  alias RetroHexChatWeb.SEO
  alias RetroHexChatWeb.Site.Shots

  @dir "/images/tools"
  @pictures ~w(paint ascii_art in_chat radio radio_equalizer dos dos_games dos_code dos_gem
                reactos reactos_games reactos_accessories reactos_screensavers
                kolibrios kolibrios_games kolibrios_demos kolibrios_accessories
                riscos riscos_games riscos_accessories
                atarist atarist_games atarist_demos
                dsl dsl_games dsl_apps
                pdp11 pdp11_games pdp11_tools)
  # Taken at one size only, for a window rather than a page.
  @window_pictures ~w(dos_screen reactos_screen kolibrios_screen riscos_screen atarist_screen dsl_screen pdp11_screen)
  @cards ~w(og/paint og/ascii_art og/radio og/dos og/reactos og/kolibrios og/riscos og/atarist og/dsl og/pdp11)

  @manifest_path Path.expand("../../../../priv/static#{@dir}/manifest.json", __DIR__)
  @external_resource @manifest_path
  @manifest @manifest_path |> File.read!() |> Jason.decode!()

  for name <- @pictures ++ @window_pictures ++ @cards, not Map.has_key?(@manifest, name) do
    raise "#{@manifest_path} has no #{name}: run make tools.shots"
  end

  @doc """
  One of the pictures `make tools.shots` took, by name, as an `<img>` takes it:
  its address and its size. The DOS Prompt's window shows `dos_screen`, the
  ReactOS one `reactos_screen`, the KolibriOS one `kolibrios_screen`, the RISC OS one `riscos_screen`, the Atari ST one `atarist_screen`, DSL's `dsl_screen`, the PDP-11's `pdp11_screen`.
  """
  @spec picture(String.t()) :: %{src: String.t(), width: pos_integer(), height: pos_integer()}
  def picture(name) when name in @window_pictures do
    %{"width" => width, "height" => height} = @manifest[name]

    %{
      src: RetroHexChatWeb.Endpoint.static_path("#{@dir}/#{name}.webp"),
      width: width,
      height: height
    }
  end

  @doc """
  One of the page pictures `make tools.shots` took, by name, with its copy
  halved for narrow screens — as a PC's window shows one at the top of a
  category (`DosCatalog.category_feature/1`).
  """
  @spec shot(String.t()) :: Shots.shot()
  def shot(name) when name in @pictures, do: Shots.pictures(@manifest, @dir, [name])[name]

  @typedoc "What `head/1` reads of a page: its key, path, name, words and card."
  @type head_page :: %{
          required(:key) => String.t(),
          required(:path) => String.t(),
          required(:name) => String.t(),
          required(:description) => String.t(),
          required(:title) => String.t(),
          required(:alt) => String.t(),
          optional(atom()) => term()
        }

  @doc """
  What a program's page says about itself to a browser and a search engine,
  whatever its windows are: its address, title, description, share card,
  breadcrumb and structured data — and which page of the desktop it is.
  """
  @spec head(head_page()) :: map()
  def head(page) do
    %{
      active_page: String.to_existing_atom(page.key),
      canonical_path: page.path,
      og_image: Shots.card(@manifest, @dir, page.key, page.alt),
      json_ld: [
        SEO.breadcrumb_json_ld([
          {dgettext("landing", "Home"), PublicPages.localized_path("/")},
          {page.name, PublicPages.localized_path(page.path)}
        ]),
        SEO.web_application_json_ld(
          page.name,
          page.description,
          page.path,
          Shots.card_url(@dir, page.key)
        )
      ],
      page_title: page.title,
      # Translated, a description can outgrow what a search result shows.
      page_description: SEO.meta_description(page.description)
    }
  end
end
