defmodule RetroHexChatWeb.Component do
  @moduledoc """
  The entrypoint for defining UI components.

  This can be used in your components as:

    use RetroHexChatWeb.Component

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  defmacro __using__(_) do
    quote do
      use Phoenix.Component
      use Gettext, backend: RetroHexChatWeb.Gettext

      import RetroHexChatWeb.ComponentHelpers

      alias Phoenix.HTML.Form, as: HTMLForm
      alias Phoenix.LiveView.JS
      alias RetroHexChatWeb.Components.UI.ClassMerge

      defp classes(input) do
        ClassMerge.merge(input)
      end
    end
  end
end
