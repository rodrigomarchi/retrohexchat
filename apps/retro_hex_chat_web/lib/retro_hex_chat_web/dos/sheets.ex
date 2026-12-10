defmodule RetroHexChatWeb.Dos.Sheets do
  @moduledoc """
  The DOS PC's programs (`RetroHexChat.Dos.Catalog`) as the arcade's card and
  sheet draw them: each with its category's icon, its picture from
  `make dos.shots` (`priv/static/images/dos/manifest.json`, read at compile
  time; a program with no picture yet shows its icon) and its licence beside
  the links to every licence text and source of the PC.
  """

  alias RetroHexChat.Dos
  alias RetroHexChat.Dos.Catalog
  alias RetroHexChatWeb.Components.UI.DosCatalog
  alias RetroHexChatWeb.Endpoint

  @dir "/images/dos"
  @manifest_path Path.expand("../../../priv/static#{@dir}/manifest.json", __DIR__)
  @external_resource @manifest_path
  @manifest if File.exists?(@manifest_path),
              do: @manifest_path |> File.read!() |> Jason.decode!(),
              else: %{}

  @doc "Every category with its programs, in order, ready to draw."
  @spec categories() :: [{Catalog.category(), [map()]}]
  def categories do
    for category <- Catalog.categories(),
        do: {category, Enum.map(Catalog.programs(category), &sheet/1)}
  end

  @doc "One program, ready to draw, by its id."
  @spec get(String.t()) :: {:ok, map()} | :error
  def get(id) do
    with {:ok, program} <- Catalog.get(id), do: {:ok, sheet(program)}
  end

  defp sheet(program) do
    Map.merge(program, %{
      slug: program.id,
      icon: DosCatalog.category_icon(program.category),
      engine_name: nil,
      screenshot: screenshot(program.id),
      license: %{data: program.license, url: Dos.licences_url(), source_url: Dos.source_url()}
    })
  end

  defp screenshot(id) do
    case @manifest[id] do
      %{"width" => width, "height" => height} ->
        %{path: Endpoint.static_path("#{@dir}/#{id}.webp"), width: width, height: height}

      nil ->
        nil
    end
  end
end
