defmodule RetroHexChatWeb.Components.Diagrams.SelfhostSteps do
  @moduledoc """
  The four steps from an empty server to a chat of one's own (`/install`),
  as a Windows setup wizard would draw them: point the domain, get the code,
  write the settings, start it — and the chat is live.
  """
  use Phoenix.Component
  use Gettext, backend: RetroHexChatWeb.Gettext

  attr :class, :string, default: nil

  @spec diagram_selfhost_steps(map()) :: Phoenix.LiveView.Rendered.t()
  def diagram_selfhost_steps(assigns) do
    assigns =
      assign(assigns, :steps, [
        step(
          "1",
          dgettext("diagrams", "Point your domain"),
          dgettext("diagrams", "at the server"),
          20
        ),
        step("2", dgettext("diagrams", "Get the code"), dgettext("diagrams", "git clone"), 154),
        step(
          "3",
          dgettext("diagrams", "Write the settings"),
          dgettext("diagrams", "one command"),
          288
        ),
        step(
          "4",
          dgettext("diagrams", "Start it"),
          dgettext("diagrams", "docker compose up"),
          422
        )
      ])

    ~H"""
    <svg
      class={@class}
      viewBox="0 0 560 230"
      shape-rendering="crispEdges"
      xmlns="http://www.w3.org/2000/svg"
      role="img"
      aria-label={
        dgettext(
          "diagrams",
          "Four steps: point your domain at the server, get the code, write the settings with one command, start it — and your chat is live"
        )
      }
    >
      <rect x="14" y="14" width="536" height="210" fill="#000" />
      <rect x="10" y="10" width="536" height="210" fill="#c0c0c0" stroke="#000" />
      <polyline points="11,219 11,11 545,11" fill="none" stroke="#fff" />
      <polyline points="545,12 545,219 11,219" fill="none" stroke="#808080" />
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
        {dgettext("diagrams", "Setup: your own chat in four steps")}
      </text>

      <%!-- the steps --%>
      <g :for={
        %{number: number, lines: lines, detail: detail, x: x, light: light, shade: shade} <- @steps
      }>
        <rect x={x} y="52" width="120" height="96" fill="#dfdfdf" stroke="#000" />
        <polyline points={light} fill="none" stroke="#fff" />
        <polyline points={shade} fill="none" stroke="#808080" />
        <circle cx={x + 60} cy="78" r="16" fill="#000080" stroke="#000" />
        <text
          x={x + 60}
          y="84"
          text-anchor="middle"
          fill="#fff"
          font-size="16"
          font-family="Tahoma,sans-serif"
          font-weight="bold"
        >
          {number}
        </text>
        <text
          x={x + 60}
          y={if length(lines) == 1, do: 114, else: 108}
          text-anchor="middle"
          fill="#000"
          font-size="9"
          data-fits="116"
          font-family="Tahoma,sans-serif"
          font-weight="bold"
        >
          <tspan
            :for={{line, index} <- Enum.with_index(lines)}
            x={x + 60}
            dy={if index == 0, do: 0, else: 11}
          >
            {line}
          </tspan>
        </text>
        <text
          x={x + 60}
          y="134"
          text-anchor="middle"
          fill="#000080"
          font-size="9"
          data-fits="116"
          font-family="Tahoma,sans-serif"
        >
          {detail}
        </text>
      </g>

      <%!-- arrows between the steps --%>
      <g fill="#008080" stroke="#000">
        <path d="M142 94 L152 100 L142 106 Z" />
        <path d="M276 94 L286 100 L276 106 Z" />
        <path d="M410 94 L420 100 L410 106 Z" />
      </g>

      <%!-- the progress bar of a setup wizard, full --%>
      <rect x="34" y="162" width="492" height="16" fill="#fff" stroke="#000" />
      <g fill="#000080">
        <rect x="37" y="165" width="20" height="10" />
        <rect x="60" y="165" width="20" height="10" />
        <rect x="83" y="165" width="20" height="10" />
        <rect x="106" y="165" width="20" height="10" />
        <rect x="129" y="165" width="20" height="10" />
        <rect x="152" y="165" width="20" height="10" />
        <rect x="175" y="165" width="20" height="10" />
        <rect x="198" y="165" width="20" height="10" />
        <rect x="221" y="165" width="20" height="10" />
        <rect x="244" y="165" width="20" height="10" />
        <rect x="267" y="165" width="20" height="10" />
        <rect x="290" y="165" width="20" height="10" />
        <rect x="313" y="165" width="20" height="10" />
        <rect x="336" y="165" width="20" height="10" />
        <rect x="359" y="165" width="20" height="10" />
        <rect x="382" y="165" width="20" height="10" />
        <rect x="405" y="165" width="20" height="10" />
        <rect x="428" y="165" width="20" height="10" />
        <rect x="451" y="165" width="20" height="10" />
        <rect x="474" y="165" width="20" height="10" />
        <rect x="497" y="165" width="26" height="10" />
      </g>

      <%!-- the result --%>
      <rect x="180" y="188" width="200" height="24" fill="#ffffe1" stroke="#000" />
      <path d="M192 200 L198 206 L208 194" fill="none" stroke="#008000" stroke-width="3" />
      <text
        x="294"
        y="204"
        text-anchor="middle"
        fill="#000"
        font-size="10"
        font-family="Tahoma,sans-serif"
        font-weight="bold"
      >
        {dgettext("diagrams", "Your chat is live")}
      </text>
    </svg>
    """
  end

  # A step's title on one line, or on two when it is longer than its box
  # holds — about 20 letters at this size; Chinese and Japanese titles are
  # short enough for one, and have no spaces to break at anyway.
  defp step(number, title, detail, x) do
    %{
      number: number,
      lines: lines(title),
      detail: detail,
      x: x,
      # The bevel: light on the top and left edges, shade on the others.
      light: Enum.join(["#{x + 1},147", "#{x + 1},53", "#{x + 119},53"], " "),
      shade: Enum.join(["#{x + 119},54", "#{x + 119},147", "#{x + 1},147"], " ")
    }
  end

  defp lines(title) do
    words = String.split(title)

    if String.length(title) <= 20 or length(words) < 2 do
      [title]
    else
      Enum.min_by(1..(length(words) - 1), fn cut ->
        {first, second} = Enum.split(words, cut)
        abs(String.length(Enum.join(first, " ")) - String.length(Enum.join(second, " ")))
      end)
      |> then(&Enum.split(words, &1))
      |> Tuple.to_list()
      |> Enum.map(&Enum.join(&1, " "))
    end
  end
end
