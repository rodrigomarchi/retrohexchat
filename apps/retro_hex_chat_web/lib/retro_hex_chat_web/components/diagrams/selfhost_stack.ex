defmodule RetroHexChatWeb.Components.Diagrams.SelfhostStack do
  @moduledoc """
  How a server of one's own fits together (`/install`): people reach it at
  its address over HTTPS; inside, Caddy hands the chat its pages and the
  bucket its files, the chat keeps its words in PostgreSQL, and calls go
  straight to the chat over UDP.
  """
  use Phoenix.Component
  use Gettext, backend: RetroHexChatWeb.Gettext

  attr :class, :string, default: nil

  @spec diagram_selfhost_stack(map()) :: Phoenix.LiveView.Rendered.t()
  def diagram_selfhost_stack(assigns) do
    ~H"""
    <svg
      class={@class}
      viewBox="0 0 560 340"
      shape-rendering="crispEdges"
      xmlns="http://www.w3.org/2000/svg"
      role="img"
      aria-label={
        dgettext(
          "diagrams",
          "How your own server works: people open your address over HTTPS; on the server, Caddy passes the chat and the files on, the chat keeps accounts and messages in its database, and calls go straight to the chat"
        )
      }
    >
      <%!-- outer window --%>
      <rect x="14" y="14" width="536" height="320" fill="#000" />
      <rect x="10" y="10" width="536" height="320" fill="#c0c0c0" stroke="#000" />
      <polyline points="11,329 11,11 545,11" fill="none" stroke="#fff" />
      <polyline points="545,12 545,329 11,329" fill="none" stroke="#808080" />
      <rect x="14" y="14" width="528" height="20" fill="#000080" />
      <text
        x="278"
        y="28"
        text-anchor="middle"
        fill="#fff"
        font-size="11"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        {dgettext("diagrams", "How your own server works")}
      </text>

      <%!-- people: a computer and a phone --%>
      <text
        x="78"
        y="60"
        text-anchor="middle"
        fill="#000080"
        font-size="10"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        {dgettext("diagrams", "Your community")}
      </text>
      <rect x="40" y="72" width="76" height="52" fill="#dfdfdf" stroke="#000" />
      <rect x="46" y="78" width="64" height="38" fill="#008080" />
      <rect x="52" y="84" width="34" height="6" fill="#fff" />
      <rect x="52" y="94" width="48" height="4" fill="#c0ffc0" />
      <rect x="52" y="102" width="40" height="4" fill="#c0ffc0" />
      <rect x="64" y="124" width="28" height="6" fill="#808080" stroke="#000" />
      <rect x="52" y="130" width="52" height="5" fill="#c0c0c0" stroke="#000" />
      <text
        x="78"
        y="150"
        text-anchor="middle"
        fill="#000"
        font-size="9"
        font-family="Tahoma,sans-serif"
      >
        {dgettext("diagrams", "computer")}
      </text>

      <rect x="60" y="170" width="36" height="62" fill="#20232b" stroke="#000" />
      <rect x="64" y="176" width="28" height="46" fill="#008080" />
      <rect x="68" y="182" width="16" height="4" fill="#fff" />
      <rect x="68" y="190" width="20" height="3" fill="#c0ffc0" />
      <rect x="68" y="196" width="14" height="3" fill="#c0ffc0" />
      <rect x="74" y="225" width="8" height="3" fill="#808080" />
      <text
        x="78"
        y="246"
        text-anchor="middle"
        fill="#000"
        font-size="9"
        font-family="Tahoma,sans-serif"
      >
        {dgettext("diagrams", "phone")}
      </text>

      <%!-- the address, over HTTPS --%>
      <g stroke="#008080" stroke-width="5" fill="none">
        <path d="M118 100 H214" />
        <path d="M98 200 C150 200 170 110 214 104" />
      </g>
      <path d="M206 94 L222 102 L206 110 Z" fill="#008080" stroke="#000" />
      <rect x="124" y="64" width="84" height="22" fill="#ffffe1" stroke="#000" />
      <rect x="130" y="72" width="8" height="7" fill="#c8a000" stroke="#000" />
      <path d="M131 72 V68 a3 3 0 0 1 6 0 V72" fill="none" stroke="#000" />
      <text
        x="142"
        y="79"
        fill="#000"
        font-size="9"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        https://
      </text>
      <text
        x="166"
        y="58"
        text-anchor="middle"
        fill="#000"
        font-size="9"
        font-family="Tahoma,sans-serif"
      >
        {dgettext("diagrams", "your address")}
      </text>

      <%!-- calls, straight to the chat over UDP --%>
      <path
        d="M98 214 C140 262 290 262 323 211"
        fill="none"
        stroke="#ff00aa"
        stroke-width="2"
        stroke-dasharray="6,4"
      />
      <text
        x="140"
        y="282"
        text-anchor="middle"
        fill="#800040"
        font-size="9"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        {dgettext("diagrams", "calls and conferences (UDP)")}
      </text>

      <%!-- the server --%>
      <rect x="230" y="52" width="300" height="214" fill="#dfdfdf" stroke="#000" />
      <polyline points="231,265 231,53 529,53" fill="none" stroke="#808080" />
      <polyline points="529,54 529,265 231,265" fill="none" stroke="#fff" />
      <rect x="236" y="58" width="288" height="18" fill="#008080" />
      <text
        x="380"
        y="71"
        text-anchor="middle"
        fill="#fff"
        font-size="10"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        {dgettext("diagrams", "Your server (Docker)")}
      </text>

      <%!-- Caddy --%>
      <rect x="248" y="84" width="264" height="36" fill="#c0c0c0" stroke="#000" />
      <polyline points="249,119 249,85 511,85" fill="none" stroke="#fff" />
      <rect x="258" y="94" width="12" height="10" fill="#c8a000" stroke="#000" />
      <path d="M260 94 V89 a4 4 0 0 1 8 0 V94" fill="none" stroke="#000" />
      <text
        x="278"
        y="98"
        fill="#000"
        font-size="10"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        Caddy
      </text>
      <text data-fits="228" x="278" y="112" fill="#000" font-size="8" font-family="Tahoma,sans-serif">
        {dgettext("diagrams", "HTTPS certificate, renewed by itself")}
      </text>

      <%!-- the chat --%>
      <rect x="248" y="140" width="150" height="70" fill="#c0c0c0" stroke="#000" />
      <polyline points="249,209 249,141 397,141" fill="none" stroke="#fff" />
      <rect x="254" y="146" width="138" height="16" fill="#000080" />
      <text
        x="323"
        y="158"
        text-anchor="middle"
        fill="#fff"
        font-size="10"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        Retro Hex Chat
      </text>
      <rect x="260" y="170" width="44" height="14" fill="#fff" stroke="#000" />
      <rect x="264" y="174" width="30" height="3" fill="#000080" />
      <rect x="264" y="179" width="20" height="3" fill="#808080" />
      <path d="M266 184 L270 190 L274 184" fill="#fff" stroke="#000" />
      <text x="312" y="180" fill="#000" font-size="9" font-family="Tahoma,sans-serif">
        {dgettext("diagrams", "channels")}
      </text>
      <text x="312" y="194" fill="#000" font-size="9" font-family="Tahoma,sans-serif">
        {dgettext("diagrams", "calls, games")}
      </text>
      <text x="260" y="204" fill="#000" font-size="9" font-family="Tahoma,sans-serif">
        {dgettext("diagrams", "spaces")}
      </text>

      <%!-- the database --%>
      <ellipse cx="460" cy="150" rx="40" ry="8" fill="#336791" stroke="#000" />
      <rect x="420" y="150" width="80" height="34" fill="#336791" />
      <path d="M420 150 V184 M500 150 V184" stroke="#000" />
      <ellipse cx="460" cy="184" rx="40" ry="8" fill="#336791" stroke="#000" />
      <text
        x="460"
        y="172"
        text-anchor="middle"
        fill="#fff"
        font-size="9"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        PostgreSQL
      </text>
      <text
        x="460"
        y="206"
        text-anchor="middle"
        fill="#000"
        font-size="9"
        font-family="Tahoma,sans-serif"
      >
        {dgettext("diagrams", "accounts, messages")}
      </text>

      <%!-- the bucket --%>
      <rect x="420" y="218" width="80" height="34" fill="#ffaa00" stroke="#000" />
      <rect x="428" y="224" width="22" height="16" fill="#ffffe1" stroke="#000" />
      <rect x="454" y="224" width="22" height="16" fill="#ffffe1" stroke="#000" />
      <text
        x="460"
        y="250"
        text-anchor="middle"
        fill="#000"
        font-size="8"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        Garage
      </text>
      <text
        x="340"
        y="240"
        text-anchor="middle"
        fill="#000"
        font-size="9"
        font-family="Tahoma,sans-serif"
      >
        {dgettext("diagrams", "files and pictures")}
      </text>

      <%!-- inside connections --%>
      <g stroke="#008080" stroke-width="3" fill="none">
        <path d="M323 118 V140" />
        <path d="M398 166 H420" />
        <path d="M508 118 V235 H500" />
        <path d="M398 196 C410 210 410 228 420 234" />
      </g>

      <%!-- what stays where --%>
      <rect x="240" y="276" width="290" height="44" fill="#ffffe1" stroke="#000" />
      <text
        x="250"
        y="294"
        fill="#000"
        font-size="9"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        {dgettext("diagrams", "Everything stays on your server.")}
      </text>
      <text x="250" y="310" fill="#000" font-size="9" font-family="Tahoma,sans-serif">
        {dgettext("diagrams", "One command starts all four parts.")}
      </text>
    </svg>
    """
  end
end
