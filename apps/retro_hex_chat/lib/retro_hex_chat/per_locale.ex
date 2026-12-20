defmodule RetroHexChat.PerLocale do
  @moduledoc """
  A value built from code and translations alone — the same for every reader
  of one language — built once per language and kept in `:persistent_term`.

  For things read on every render or lookup that only change with a deploy:
  a catalogue, a registry of windows, the help topics. Never for anything a
  reader, the database or the clock can change. `:persistent_term` is read
  without copying and written once per language.
  """

  @memo? Application.compile_env(:retro_hex_chat, :per_locale_memo, true)

  @doc """
  The value `build` makes under `name` for `locale` (any term naming the
  language it is built in), built on first use.
  """
  @spec fetch(term(), term(), (-> value)) :: value when value: term()
  # In development the code reloads under a running node, and a kept value
  # would outlive the code that built it: there every call builds afresh.
  if @memo? do
    def fetch(name, locale, build) do
      key = {__MODULE__, name, locale}

      case :persistent_term.get(key, :unbuilt) do
        :unbuilt ->
          :persistent_term.put(key, build.())
          :persistent_term.get(key)

        built ->
          built
      end
    end
  else
    def fetch(_name, _locale, build), do: build.()
  end
end
