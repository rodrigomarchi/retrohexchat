defmodule RetroHexChatWeb.Components.UI.ClassMerge do
  @moduledoc """
  Merges a component's Tailwind classes, the later class winning a conflict
  (`"p-2 p-4"` is `"p-4"`).

  `TwMerge.merge/1` builds its whole class configuration — every Tailwind
  group and theme scale — on each call, as the default of its second argument,
  before it even looks in its cache. A component renders many times per screen
  and every screen re-renders on each update it receives, so that build was the
  largest single cost of drawing the chat. The configuration depends only on
  the application environment, so it is built once and kept in
  `:persistent_term`, which every process reads without copying. The
  application builds it as it starts, before any page is drawn.
  """

  @key {__MODULE__, :config}

  @doc "The classes joined and merged, as `TwMerge.merge/1` returns them."
  @spec merge(term()) :: String.t()
  def merge(input), do: TwMerge.merge(input, config())

  @doc "The Tailwind merge configuration, built on first use."
  @spec config() :: map()
  def config do
    case :persistent_term.get(@key, nil) do
      nil ->
        :persistent_term.put(@key, TwMerge.Config.config())
        :persistent_term.get(@key)

      config ->
        config
    end
  end
end
