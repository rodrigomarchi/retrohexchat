defmodule RetroHexChatWeb.Pcs.Sheets do
  @moduledoc """
  A PC's programs as the arcade's card and sheet draw them: each with its
  category's icon, its picture (`priv/static/images/<dir>/manifest.json`,
  read at compile time; a program with no picture yet shows its icon) and its
  licence beside the links to every licence text and source of the PC.

      use RetroHexChatWeb.Pcs.Sheets,
        pc: :dos, catalog: RetroHexChat.Dos.Catalog,
        content: RetroHexChatWeb.Components.UI.DosCatalog, dir: "dos"
  """

  defmacro __using__(opts) do
    quote bind_quoted: [opts: opts] do
      alias RetroHexChat.Pcs
      alias RetroHexChatWeb.Endpoint

      @pc Keyword.fetch!(opts, :pc)
      @catalog Keyword.fetch!(opts, :catalog)
      @content Keyword.fetch!(opts, :content)
      @dir "/images/" <> Keyword.fetch!(opts, :dir)
      @manifest_path Path.expand("../../../priv/static#{@dir}/manifest.json", __DIR__)
      @external_resource @manifest_path
      @manifest if File.exists?(@manifest_path),
                  do: @manifest_path |> File.read!() |> Jason.decode!(),
                  else: %{}

      @doc "Every category with its programs, in order, ready to draw."
      @spec categories() :: [{atom(), [map()]}]
      def categories do
        for category <- @catalog.categories(),
            do: {category, Enum.map(@catalog.programs(category), &sheet/1)}
      end

      @doc "One program, ready to draw, by its id."
      @spec get(String.t()) :: {:ok, map()} | :error
      def get(id) do
        with {:ok, program} <- @catalog.get(id), do: {:ok, sheet(program)}
      end

      defp sheet(program) do
        Map.merge(program, %{
          slug: program.id,
          icon: @content.category_icon(program.category),
          engine_name: nil,
          screenshot: screenshot(program.id),
          license: %{
            data: program.license,
            url: Pcs.licences_url(@pc),
            source_url: Pcs.source_url(@pc)
          }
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
  end
end
