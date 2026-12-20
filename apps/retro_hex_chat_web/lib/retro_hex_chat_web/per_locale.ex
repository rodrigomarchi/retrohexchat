defmodule RetroHexChatWeb.PerLocale do
  @moduledoc """
  `RetroHexChat.PerLocale` for the web layer, whose values carry the
  translations of both Gettext backends: the language is the pair.
  """

  @doc "The value `build` makes under `name` in the current language, built on first use."
  @spec fetch(term(), (-> value)) :: value when value: term()
  def fetch(name, build) do
    locale =
      {Gettext.get_locale(RetroHexChat.Gettext), Gettext.get_locale(RetroHexChatWeb.Gettext)}

    RetroHexChat.PerLocale.fetch(name, locale, build)
  end
end
