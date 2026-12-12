defmodule RetroHexChatWeb.HelpContent.CommandsNtoZ do
  @moduledoc false
  use Phoenix.Component
  use Gettext, backend: RetroHexChatWeb.Gettext

  import RetroHexChatWeb.Components.Diagrams, warn: false
  import RetroHexChatWeb.HelpContent.Helpers

  embed_templates "cmd_{atarist*,pdp11*,kolibrios*,nick*,notice*,pin*,unpin*,notify*,ns*,op*,p2p*,paint*,part*,perform*,popups*,query*,quit*,radio*,reactos*,riscos*,setmotd*,setwelcome*,slow*,timer*,topic*,transfer*,umode*,unban*,unignore*,unmute*,voice*,wallops*,whois*,whowas*}"
end
