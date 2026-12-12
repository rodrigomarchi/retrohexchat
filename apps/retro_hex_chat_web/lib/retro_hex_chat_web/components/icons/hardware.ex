defmodule RetroHexChatWeb.Icons.Hardware do
  @moduledoc """
  Icons depicting hardware, infrastructure, and technology platforms.
  """
  use Phoenix.Component
  use Gettext, backend: RetroHexChatWeb.Gettext

  attr :class, :string, default: nil

  @spec icon_laptop(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_laptop(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <!-- Laptop Shadow -->
      <path
        d="M6 4 h 20 v 14 h 4 l -2 4 h -24 l -2 -4 h 4 z"
        fill="#000"
        transform="translate(1,1)"
        stroke-linejoin="round"
      />

      <!-- Monitor Lid -->
      <rect x="6" y="4" width="20" height="14" rx="1" fill="#000080" stroke="#000" stroke-width="1.5" />
      <!-- Screen -->
      <rect x="8" y="6" width="16" height="10" fill="#008080" stroke="#000" stroke-width="1" />
      <path
        d="M8 7 L 24 7 M 8 16"
        stroke="#fff"
        stroke-width="1.5"
        opacity="0.6"
        stroke-linecap="round"
      />
      <polygon points="18,6 24,6 24,14 18,14" fill="#fff" opacity="0.1" />

      <!-- Base Deck -->
      <path
        d="M6 18 h 20 l 2 4 h -24 z"
        fill="#C0C0C0"
        stroke="#000"
        stroke-width="1.5"
        stroke-linejoin="round"
      />
      <!-- Base Deck Bevel -->
      <path d="M6 18 h 20" stroke="#fff" stroke-width="1.5" />
      <path d="M4.5 21 L 27.5 21" stroke="#fff" stroke-width="1" />

      <!-- Keypad Impression -->
      <path d="M9 19 L 23 19 L 24 20 L 8 20 z" fill="#808080" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_browser(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_browser(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true" shape-rendering="crispEdges">
      <rect x="4" y="5" width="24" height="20" fill="#000" transform="translate(1,1)" />
      <rect x="4" y="5" width="24" height="20" fill="#C0C0C0" stroke="#000" stroke-width="1.5" />
      <rect x="6" y="7" width="20" height="4" fill="#000080" />
      <rect x="7" y="8" width="2" height="2" fill="#FF0000" />
      <rect x="10" y="8" width="2" height="2" fill="#FFD700" />
      <rect x="13" y="8" width="2" height="2" fill="#00FF00" />
      <rect x="7" y="13" width="18" height="10" fill="#008080" stroke="#000" stroke-width="1" />
      <path d="M9 15h9M9 18h14M9 21h11" stroke="#fff" stroke-width="1.5" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_operating_system(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_operating_system(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true" shape-rendering="crispEdges">
      <rect x="5" y="5" width="22" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="5" y="5" width="22" height="22" fill="#000080" stroke="#000" stroke-width="1.5" />
      <rect x="8" y="8" width="7" height="7" fill="#008080" stroke="#000" stroke-width="1" />
      <rect x="17" y="8" width="7" height="7" fill="#C0C0C0" stroke="#000" stroke-width="1" />
      <rect x="8" y="17" width="7" height="7" fill="#C0C0C0" stroke="#000" stroke-width="1" />
      <rect x="17" y="17" width="7" height="7" fill="#008080" stroke="#000" stroke-width="1" />
      <path d="M6 6h20" stroke="#fff" stroke-width="1" opacity="0.6" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_server(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_server(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <!-- Shadow of both racks -->
      <rect x="4" y="4" width="24" height="10" rx="2" fill="#000" transform="translate(1,1)" />
      <rect x="4" y="18" width="24" height="10" rx="2" fill="#000" transform="translate(1,1)" />

      <!-- Rack 1 -->
      <rect x="4" y="4" width="24" height="10" rx="2" fill="#000080" stroke="#000" stroke-width="1.5" />
      <path d="M5 5 h 22" stroke="#fff" stroke-width="1.5" opacity="0.6" stroke-linecap="round" />
      <circle cx="24" cy="9" r="2" fill="#00FF00" />
      <circle cx="20" cy="9" r="2" fill="#FFD700" />
      <rect x="8" y="7" width="8" height="2" fill="#C0C0C0" stroke="#000" stroke-width="1" />
      <rect x="8" y="11" width="8" height="1" fill="#C0C0C0" />

      <!-- Rack 2 -->
      <rect
        x="4"
        y="18"
        width="24"
        height="10"
        rx="2"
        fill="#000080"
        stroke="#000"
        stroke-width="1.5"
      />
      <path d="M5 19 h 22" stroke="#fff" stroke-width="1.5" opacity="0.6" stroke-linecap="round" />
      <circle cx="24" cy="23" r="2" fill="#00FF00" />
      <circle cx="20" cy="23" r="1.5" fill="#808080" />
      <rect x="8" y="21" width="8" height="2" fill="#C0C0C0" stroke="#000" stroke-width="1" />
      <rect x="8" y="25" width="8" height="1" fill="#C0C0C0" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_database(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_database(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <!-- Shadow Base -->
      <ellipse cx="17" cy="25" rx="10" ry="5" fill="#000" />
      <rect x="7" y="9" width="20" height="16" fill="#000" />
      <ellipse cx="17" cy="9" rx="10" ry="5" fill="#000" />

      <!-- Base Cylinder Color -->
      <rect x="6" y="8" width="20" height="16" fill="#000080" stroke="#000" stroke-width="1.5" />
      <ellipse cx="16" cy="24" rx="10" ry="5" fill="#000080" stroke="#000" stroke-width="1.5" />

      <!-- Top Disc Base Color -->
      <ellipse cx="16" cy="8" rx="10" ry="5" fill="#000080" stroke="#000" stroke-width="1.5" />
      <ellipse cx="16" cy="8" rx="10" ry="5" fill="#0000A0" />

      <!-- Middle Disk Outlines to simulate stack -->
      <path d="M6 13 A 10 5 0 0 0 26 13" fill="none" stroke="#000" stroke-width="1.5" />
      <path d="M6 18 A 10 5 0 0 0 26 18" fill="none" stroke="#000" stroke-width="1.5" />

      <!-- Bevel Highlights -->
      <line x1="7" y1="8" x2="7" y2="24" stroke="#fff" stroke-width="1" opacity="0.5" />
      <path d="M7 8 A 9 4 0 0 0 25 8" fill="none" stroke="#fff" stroke-width="1" opacity="0.5" />
      <path d="M7 13 A 9 4 0 0 0 16 17" fill="none" stroke="#fff" stroke-width="1" opacity="0.3" />
      <path d="M7 18 A 9 4 0 0 0 16 22" fill="none" stroke="#fff" stroke-width="1" opacity="0.3" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_elixir(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_elixir(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <!-- Shadow -->
      <path
        d="M16 2 C12 8 8 14 8 20 C8 26 12 30 16 30 C20 30 24 26 24 20 C24 14 20 8 16 2 Z"
        fill="#000"
        transform="translate(1,1)"
        stroke-linejoin="round"
      />

      <!-- Base Drop (Purple/Navy) -->
      <path
        d="M16 2 C12 8 8 14 8 20 C8 26 12 30 16 30 C20 30 24 26 24 20 C24 14 20 8 16 2 Z"
        fill="#4B0082"
        stroke="#000"
        stroke-width="1.5"
        stroke-linejoin="round"
      />

      <!-- Inner Glow (Teal) -->
      <path
        d="M16 6 C13 11 11 15 11 20 C11 24 13 27 16 27 C19 27 21 24 21 20 C21 15 19 11 16 6 Z"
        fill="#008080"
      />

      <!-- Left Highlight -->
      <path
        d="M15 4 C11 10 9.5 15 9.5 20 C9.5 24 11 27 14 28"
        fill="none"
        stroke="#fff"
        stroke-width="2"
        opacity="0.6"
        stroke-linecap="round"
      />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_postgres(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_postgres(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <!-- Shadow Base -->
      <ellipse cx="17" cy="25" rx="10" ry="5" fill="#000" />
      <rect x="7" y="9" width="20" height="16" fill="#000" />
      <ellipse cx="17" cy="9" rx="10" ry="5" fill="#000" />

      <!-- Base Cylinder Color -->
      <rect x="6" y="8" width="20" height="16" fill="#008080" stroke="#000" stroke-width="1.5" />
      <ellipse cx="16" cy="24" rx="10" ry="5" fill="#008080" stroke="#000" stroke-width="1.5" />

      <!-- Top Disc Base Color -->
      <ellipse cx="16" cy="8" rx="10" ry="5" fill="#008080" stroke="#000" stroke-width="1.5" />
      <ellipse cx="16" cy="8" rx="10" ry="5" fill="#00A0A0" />

      <!-- Middle Disk Outlines to simulate stack -->
      <path d="M6 13 A 10 5 0 0 0 26 13" fill="none" stroke="#000" stroke-width="1.5" />
      <path d="M6 18 A 10 5 0 0 0 26 18" fill="none" stroke="#000" stroke-width="1.5" />

      <!-- Bevel Highlights -->
      <line x1="7" y1="8" x2="7" y2="24" stroke="#fff" stroke-width="1" opacity="0.5" />
      <path d="M7 8 A 9 4 0 0 0 25 8" fill="none" stroke="#fff" stroke-width="1" opacity="0.5" />
      <path d="M7 13 A 9 4 0 0 0 16 17" fill="none" stroke="#fff" stroke-width="1" opacity="0.3" />
      <path d="M7 18 A 9 4 0 0 0 16 22" fill="none" stroke="#fff" stroke-width="1" opacity="0.3" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_tab_display(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_tab_display(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
      <!-- Monitor Frame -->
      <rect x="2" y="3" width="12" height="9" fill="#000080" />
      <!-- Screen -->
      <rect x="3" y="4" width="10" height="7" fill="#008080" />
      <!-- Highlight/Glare -->
      <rect x="4" y="5" width="2" height="1" fill="#00FFFF" />
      <!-- Stand -->
      <rect x="6" y="12" width="4" height="1" fill="#000080" />
      <rect x="5" y="13" width="6" height="1" fill="#000080" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_dialog_channel_list(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dialog_channel_list(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
      <text x="2" y="11" font-size="10" font-weight="bold" font-family="sans-serif" fill="#FFD700">
        #
      </text>
      <!-- List lines (White) -->
      <rect x="8" y="3" width="6" height="2" fill="#fff" />
      <rect x="8" y="7" width="6" height="2" fill="#fff" />
      <rect x="8" y="11" width="6" height="2" fill="#fff" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @spec icon_dialog_channel_central(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dialog_channel_central(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
      <!-- Shadow -->
      <rect x="5" y="9" width="8" height="6" fill="#000" />
      <!-- House base -->
      <rect x="4" y="8" width="8" height="6" fill="#fff" stroke="#000" stroke-width="1" />
      <!-- Door -->
      <rect x="7" y="11" width="2" height="3" fill="#000" />
      <!-- Red Roof -->
      <polygon points="8,2 2,8 14,8" fill="#FF0000" stroke="#000" stroke-width="1" />
    </svg>
    """
  end

  # -- Toolbar: Bell --

  attr :class, :string, default: nil

  @spec icon_btn_bell(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_btn_bell(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 16 16" shape-rendering="crispEdges" aria-hidden="true">
      <path d="M7 1h2v1h2v2h1v3h1v4H3v-4h1V7h1V4h2V1z M7 12h2v2H7v-2z" fill="#FFD700" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "A memory module — green board, gold contacts, black packages."
  @spec icon_memory(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_memory(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <rect x="3" y="9" width="26" height="15" fill="#000" transform="translate(1,1)" />
      <rect x="3" y="9" width="26" height="15" fill="#0a6b34" stroke="#000" stroke-width="1.5" />
      <rect x="6" y="12" width="6" height="7" fill="#1a1a1a" stroke="#000" stroke-width="1" />
      <rect x="13" y="12" width="6" height="7" fill="#1a1a1a" stroke="#000" stroke-width="1" />
      <rect x="20" y="12" width="6" height="7" fill="#1a1a1a" stroke="#000" stroke-width="1" />
      <rect x="5" y="21" width="3" height="3" fill="#FFD700" />
      <rect x="10" y="21" width="3" height="3" fill="#FFD700" />
      <rect x="15" y="21" width="3" height="3" fill="#FFD700" />
      <rect x="20" y="21" width="3" height="3" fill="#FFD700" />
      <rect x="25" y="21" width="3" height="3" fill="#FFD700" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "A processor package with pins on every side."
  @spec icon_cpu(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_cpu(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <g fill="#808080">
        <rect x="10" y="2" width="2" height="4" />
        <rect x="15" y="2" width="2" height="4" />
        <rect x="20" y="2" width="2" height="4" />
        <rect x="10" y="26" width="2" height="4" />
        <rect x="15" y="26" width="2" height="4" />
        <rect x="20" y="26" width="2" height="4" />
        <rect x="2" y="10" width="4" height="2" />
        <rect x="2" y="15" width="4" height="2" />
        <rect x="2" y="20" width="4" height="2" />
        <rect x="26" y="10" width="4" height="2" />
        <rect x="26" y="15" width="4" height="2" />
        <rect x="26" y="20" width="4" height="2" />
      </g>
      <rect x="6" y="6" width="20" height="20" fill="#000" transform="translate(1,1)" />
      <rect x="6" y="6" width="20" height="20" fill="#000080" stroke="#000" stroke-width="1.5" />
      <rect x="11" y="11" width="10" height="10" fill="#C0C0C0" stroke="#000" stroke-width="1" />
      <path d="M7 7 h 18" stroke="#fff" stroke-width="1.5" opacity="0.5" stroke-linecap="round" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "A cable plug meeting its socket — the emulator's handle on the outside."
  @spec icon_plug(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_plug(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <rect x="2" y="10" width="13" height="12" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="10" width="13" height="12" fill="#C0C0C0" stroke="#000" stroke-width="1.5" />
      <rect x="6" y="13" width="3" height="2" fill="#000080" />
      <rect x="6" y="17" width="3" height="2" fill="#000080" />
      <rect x="17" y="12" width="12" height="8" fill="#000" transform="translate(1,1)" />
      <rect x="17" y="12" width="12" height="8" fill="#000080" stroke="#000" stroke-width="1.5" />
      <rect x="15" y="14" width="2" height="2" fill="#FFD700" />
      <rect x="15" y="18" width="2" height="2" fill="#FFD700" />
      <path d="M18 13 h 10" stroke="#fff" stroke-width="1.5" opacity="0.5" stroke-linecap="round" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "A table of rows and columns — an in-memory store, drawn as its shape."
  @spec icon_table_grid(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_table_grid(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" aria-hidden="true">
      <rect x="3" y="5" width="26" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="3" y="5" width="26" height="22" fill="#fff" stroke="#000" stroke-width="1.5" />
      <rect x="3" y="5" width="26" height="6" fill="#000080" stroke="#000" stroke-width="1.5" />
      <g stroke="#808080" stroke-width="1">
        <path d="M3 17 h 26" />
        <path d="M3 22 h 26" />
        <path d="M12 11 v 16" />
        <path d="M21 11 v 16" />
      </g>
    </svg>
    """
  end

  # -- DOS Prompt: a beige desktop PC — monitor at C:\> under the banner's blue
  # bar, the case below with its floppy drive and lights (32×32) --

  attr :class, :string, default: nil

  @spec icon_dos(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dos(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="3" y="1" width="26" height="20" fill="#000" transform="translate(1,1)" />
      <rect x="3" y="1" width="26" height="20" fill="#d8d0b8" stroke="#000" />
      <rect x="4" y="2" width="24" height="1" fill="#fff" />
      <rect x="4" y="2" width="1" height="17" fill="#fff" />
      <rect x="4" y="19" width="25" height="1" fill="#a8a088" />
      <rect x="28" y="2" width="1" height="18" fill="#a8a088" />
      <rect x="6" y="4" width="20" height="13" fill="#000" stroke="#606060" />
      <rect x="7" y="5" width="19" height="2" fill="#0000a8" />
      <rect x="8" y="5" width="4" height="1" fill="#fff" />
      <rect x="20" y="6" width="5" height="1" fill="#fff" />
      <rect x="8" y="9" width="3" height="1" fill="#fff" />
      <rect x="8" y="10" width="1" height="3" fill="#fff" />
      <rect x="8" y="13" width="3" height="1" fill="#fff" />
      <rect x="12" y="10" width="1" height="1" fill="#fff" />
      <rect x="12" y="12" width="1" height="1" fill="#fff" />
      <rect x="14" y="9" width="1" height="2" fill="#fff" />
      <rect x="15" y="11" width="1" height="1" fill="#fff" />
      <rect x="16" y="12" width="1" height="2" fill="#fff" />
      <rect x="18" y="9" width="1" height="1" fill="#fff" />
      <rect x="19" y="10" width="1" height="1" fill="#fff" />
      <rect x="20" y="11" width="1" height="1" fill="#fff" />
      <rect x="19" y="12" width="1" height="1" fill="#fff" />
      <rect x="18" y="13" width="1" height="1" fill="#fff" />
      <rect x="22" y="13" width="3" height="1" fill="#00fc00" />
      <rect x="25" y="18" width="2" height="1" fill="#00fc00" />
      <rect x="13" y="21" width="6" height="2" fill="#a8a088" stroke="#000" />
      <rect x="1" y="23" width="29" height="7" fill="#000" transform="translate(1,1)" />
      <rect x="1" y="23" width="29" height="7" fill="#d8d0b8" stroke="#000" />
      <rect x="2" y="24" width="27" height="1" fill="#fff" />
      <rect x="2" y="29" width="28" height="1" fill="#a8a088" />
      <rect x="4" y="26" width="10" height="2" fill="#a8a088" stroke="#000" />
      <rect x="5" y="27" width="8" height="1" fill="#000" />
      <rect x="16" y="26" width="1" height="3" fill="#a8a088" />
      <rect x="18" y="26" width="1" height="3" fill="#a8a088" />
      <rect x="20" y="26" width="1" height="3" fill="#a8a088" />
      <rect x="24" y="26" width="2" height="1" fill="#00fc00" />
      <rect x="27" y="26" width="2" height="1" fill="#fcfc00" />
    </svg>
    """
  end

  # -- DOS games: a 3½-inch floppy disk with a red-ball joystick in front of it (32×32) --

  attr :class, :string, default: nil

  @spec icon_dos_games(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dos_games(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="2" width="22" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="2" width="22" height="22" fill="#1c1c94" stroke="#000" />
      <rect x="3" y="3" width="20" height="1" fill="#4848c8" />
      <rect x="7" y="2" width="11" height="8" fill="#c0c0c0" stroke="#000" />
      <rect x="8" y="3" width="9" height="1" fill="#fff" />
      <rect x="13" y="3" width="2" height="6" fill="#1c1c94" />
      <rect x="5" y="13" width="16" height="10" fill="#fff" stroke="#000" />
      <rect x="7" y="15" width="12" height="1" fill="#c00000" />
      <rect x="7" y="17" width="9" height="1" fill="#808080" />
      <rect x="7" y="19" width="11" height="1" fill="#808080" />
      <rect x="16" y="25" width="14" height="5" fill="#000" transform="translate(1,1)" />
      <rect x="16" y="25" width="14" height="5" fill="#303030" stroke="#000" />
      <rect x="17" y="26" width="12" height="1" fill="#686868" />
      <rect x="26" y="27" width="2" height="1" fill="#fc5454" />
      <rect x="21" y="17" width="2" height="9" fill="#a0a0a0" stroke="#000" />
      <circle cx="22" cy="15" r="3.5" fill="#e00000" stroke="#000" />
      <rect x="20" y="13" width="2" height="1" fill="#ff9c9c" />
    </svg>
    """
  end

  # -- DOS desktops and menus: OpenGEM's olive screen, a window, its disks and the pointer (32×32) --

  attr :class, :string, default: nil

  @spec icon_dos_desktops(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dos_desktops(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="3" width="28" height="24" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="3" width="28" height="24" fill="#a8a850" stroke="#000" />
      <rect x="3" y="4" width="26" height="3" fill="#fff" />
      <rect x="4" y="5" width="3" height="1" fill="#000" />
      <rect x="9" y="5" width="5" height="1" fill="#000" />
      <rect x="16" y="5" width="3" height="1" fill="#000" />
      <rect x="5" y="10" width="14" height="12" fill="#fff" stroke="#000" />
      <rect x="6" y="11" width="12" height="2" fill="#000" />
      <rect x="7" y="15" width="3" height="2" fill="#808080" />
      <rect x="12" y="15" width="3" height="2" fill="#808080" />
      <rect x="7" y="19" width="3" height="2" fill="#808080" />
      <rect x="23" y="10" width="5" height="4" fill="#fff" stroke="#000" />
      <rect x="24" y="11" width="2" height="1" fill="#000" />
      <rect x="23" y="16" width="5" height="4" fill="#fff" stroke="#000" />
      <rect x="24" y="17" width="2" height="1" fill="#000" />
      <path
        d="M16 17 V27 L18.5 24.5 L20.5 29 L22.2 28.2 L20.3 23.8 H23.6 Z"
        fill="#fff"
        stroke="#000"
        stroke-width="1"
      />
    </svg>
    """
  end

  # -- DOS tools: a red toolbox, a wrench and a screwdriver sticking out of it (32×32) --

  attr :class, :string, default: nil

  @spec icon_dos_tools(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dos_tools(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="5" y="4" width="4" height="11" fill="#a0a0a0" stroke="#000" />
      <rect x="4" y="2" width="6" height="4" fill="#a0a0a0" stroke="#000" />
      <rect x="6" y="2" width="2" height="2" fill="#000" />
      <rect x="22" y="9" width="2" height="6" fill="#c0c0c0" stroke="#000" />
      <rect x="21" y="3" width="4" height="7" fill="#f0c000" stroke="#000" />
      <rect x="22" y="4" width="1" height="5" fill="#fce878" />
      <path d="M12.5 11 V7.5 H19.5 V11" fill="none" stroke="#000" stroke-width="2" />
      <path d="M13.5 11 V8.5 H18.5 V11" fill="none" stroke="#808080" stroke-width="0.6" />
      <rect x="2" y="14" width="28" height="15" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="14" width="28" height="15" fill="#c00000" stroke="#000" />
      <rect x="1" y="11" width="30" height="5" fill="#e83030" stroke="#000" />
      <rect x="2" y="12" width="28" height="1" fill="#ff8080" />
      <rect x="14" y="15" width="4" height="4" fill="#c0c0c0" stroke="#000" />
      <rect x="3" y="27" width="26" height="1" fill="#800000" />
    </svg>
    """
  end

  # -- DOS action games: an arcade screen with an invader and a ship firing, a red-ball joystick in front (32×32) --

  attr :class, :string, default: nil

  @spec icon_dos_action(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dos_action(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="2" width="27" height="21" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="2" width="27" height="21" fill="#c0c0c0" stroke="#000" />
      <rect x="3" y="3" width="25" height="1" fill="#fff" />
      <rect x="4" y="5" width="23" height="16" fill="#000" stroke="#404040" />
      <rect x="7" y="7" width="1" height="1" fill="#fff" />
      <rect x="22" y="9" width="1" height="1" fill="#fff" />
      <rect x="12" y="18" width="1" height="1" fill="#808080" />
      <rect x="16" y="7" width="6" height="1" fill="#e000e0" />
      <rect x="15" y="8" width="8" height="2" fill="#e000e0" />
      <rect x="16" y="8" width="1" height="1" fill="#000" />
      <rect x="21" y="8" width="1" height="1" fill="#000" />
      <rect x="15" y="10" width="1" height="1" fill="#e000e0" />
      <rect x="17" y="10" width="1" height="1" fill="#e000e0" />
      <rect x="20" y="10" width="1" height="1" fill="#e000e0" />
      <rect x="22" y="10" width="1" height="1" fill="#e000e0" />
      <rect x="11" y="12" width="1" height="2" fill="#fcfc00" />
      <rect x="11" y="15" width="1" height="1" fill="#fcfc00" />
      <rect x="10" y="17" width="3" height="1" fill="#00e000" />
      <rect x="9" y="18" width="5" height="2" fill="#00e000" />
      <rect x="11" y="16" width="1" height="1" fill="#00e000" />
      <rect x="17" y="24" width="13" height="6" fill="#000" transform="translate(1,1)" />
      <rect x="17" y="24" width="13" height="6" fill="#303030" stroke="#000" />
      <rect x="18" y="25" width="11" height="1" fill="#686868" />
      <rect x="26" y="27" width="2" height="1" fill="#fc5454" />
      <rect x="21" y="18" width="2" height="7" fill="#a0a0a0" stroke="#000" />
      <circle cx="22" cy="16" r="3.5" fill="#e00000" stroke="#000" />
      <rect x="20" y="14" width="2" height="1" fill="#ff9c9c" />
    </svg>
    """
  end

  # -- DOS adventures: an old treasure map with a dotted trail to the X, and a brass key (32×32) --

  attr :class, :string, default: nil

  @spec icon_dos_adventures(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dos_adventures(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="4" width="26" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="4" width="26" height="22" fill="#e8d098" stroke="#000" />
      <rect x="3" y="5" width="24" height="1" fill="#fcecc0" />
      <rect x="1" y="3" width="3" height="24" fill="#c8a868" stroke="#000" />
      <rect x="26" y="3" width="3" height="24" fill="#c8a868" stroke="#000" />
      <rect x="2" y="4" width="1" height="22" fill="#e8c890" />
      <rect x="27" y="4" width="1" height="22" fill="#e8c890" />
      <rect x="6" y="8" width="6" height="4" fill="#58a058" />
      <rect x="7" y="7" width="3" height="1" fill="#58a058" />
      <rect x="8" y="9" width="2" height="1" fill="#2c702c" />
      <rect x="14" y="17" width="8" height="5" fill="#7898d0" />
      <rect x="15" y="16" width="5" height="1" fill="#7898d0" />
      <rect x="16" y="19" width="3" height="1" fill="#a8c0f0" />
      <rect x="7" y="14" width="1" height="1" fill="#c00000" />
      <rect x="9" y="16" width="1" height="1" fill="#c00000" />
      <rect x="11" y="18" width="1" height="1" fill="#c00000" />
      <rect x="11" y="21" width="1" height="1" fill="#c00000" />
      <rect x="9" y="23" width="1" height="1" fill="#c00000" />
      <rect x="20" y="9" width="1" height="1" fill="#c00000" />
      <rect x="18" y="11" width="1" height="1" fill="#c00000" />
      <rect x="21" y="7" width="3" height="1" fill="#c00000" />
      <path d="M20 6 L24 10 M24 6 L20 10" stroke="#c00000" stroke-width="1.6" />
      <rect x="17" y="24" width="12" height="5" fill="#000" transform="translate(1,1)" />
      <rect x="19" y="26" width="9" height="2" fill="#f0c000" stroke="#000" />
      <rect x="25" y="28" width="2" height="2" fill="#f0c000" stroke="#000" />
      <circle cx="18" cy="27" r="3" fill="#f0c000" stroke="#000" />
      <circle cx="18" cy="27" r="1" fill="#000" />
      <rect x="16" y="25" width="2" height="1" fill="#fce878" />
    </svg>
    """
  end

  # -- DOS puzzles and board games: a chessboard with a pawn, a falling block and a die (32×32) --

  attr :class, :string, default: nil

  @spec icon_dos_puzzles(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dos_puzzles(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="12" width="18" height="18" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="12" width="18" height="18" fill="#f0e8d0" stroke="#000" />
      <rect x="2" y="12" width="4" height="4" fill="#704020" />
      <rect x="10" y="12" width="4" height="4" fill="#704020" />
      <rect x="6" y="16" width="4" height="4" fill="#704020" />
      <rect x="14" y="16" width="4" height="4" fill="#704020" />
      <rect x="2" y="20" width="4" height="4" fill="#704020" />
      <rect x="10" y="20" width="4" height="4" fill="#704020" />
      <rect x="6" y="24" width="4" height="4" fill="#704020" />
      <rect x="14" y="24" width="4" height="4" fill="#704020" />
      <rect x="2" y="28" width="4" height="2" fill="#704020" />
      <rect x="10" y="28" width="4" height="2" fill="#704020" />
      <rect x="2" y="12" width="18" height="18" fill="none" stroke="#000" />
      <rect x="7" y="18" width="5" height="1" fill="#000" />
      <rect x="8" y="14" width="3" height="4" fill="#fff" stroke="#000" />
      <rect x="7" y="19" width="5" height="3" fill="#fff" stroke="#000" />
      <rect x="6" y="22" width="7" height="2" fill="#fff" stroke="#000" />
      <rect x="9" y="15" width="1" height="2" fill="#c0c0c0" />
      <rect x="21" y="2" width="4" height="4" fill="#000" transform="translate(1,1)" />
      <rect x="17" y="6" width="12" height="4" fill="#000" transform="translate(1,1)" />
      <rect x="21" y="2" width="4" height="4" fill="#00b8e8" stroke="#000" />
      <rect x="17" y="6" width="4" height="4" fill="#00b8e8" stroke="#000" />
      <rect x="21" y="6" width="4" height="4" fill="#00b8e8" stroke="#000" />
      <rect x="25" y="6" width="4" height="4" fill="#00b8e8" stroke="#000" />
      <rect x="22" y="3" width="2" height="1" fill="#a0f0ff" />
      <rect x="18" y="7" width="2" height="1" fill="#a0f0ff" />
      <rect x="22" y="7" width="2" height="1" fill="#a0f0ff" />
      <rect x="26" y="7" width="2" height="1" fill="#a0f0ff" />
      <rect x="23" y="14" width="1" height="2" fill="#808080" />
      <rect x="23" y="18" width="1" height="2" fill="#808080" />
      <rect x="22" y="22" width="8" height="8" fill="#000" transform="translate(1,1)" />
      <rect x="22" y="22" width="8" height="8" fill="#e00000" stroke="#000" />
      <rect x="23" y="23" width="6" height="1" fill="#ff8080" />
      <circle cx="24" cy="26" r="1" fill="#fff" />
      <circle cx="28" cy="28" r="1" fill="#fff" />
      <circle cx="26" cy="27" r="0.01" fill="#fff" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "The ReactOS PC: a dark monitor on its desktop of planets, the taskbar along the bottom."
  @spec icon_reactos(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_reactos(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="1" width="28" height="21" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="1" width="28" height="21" fill="#3c3c44" stroke="#000" />
      <rect x="3" y="2" width="26" height="1" fill="#6c6c78" />
      <rect x="4" y="3" width="24" height="16" fill="#0c1430" />
      <rect x="5" y="4" width="1" height="1" fill="#fff" />
      <rect x="9" y="6" width="1" height="1" fill="#a8b8ff" />
      <rect x="25" y="5" width="1" height="1" fill="#fff" />
      <rect x="22" y="9" width="1" height="1" fill="#a8b8ff" />
      <rect x="13" y="5" width="6" height="1" fill="#2c64c8" />
      <rect x="12" y="6" width="8" height="5" fill="#2c64c8" />
      <rect x="13" y="11" width="6" height="1" fill="#2c64c8" />
      <rect x="13" y="6" width="3" height="2" fill="#5cb85c" />
      <rect x="16" y="9" width="3" height="2" fill="#5cb85c" />
      <rect x="12" y="6" width="2" height="1" fill="#e8f0ff" />
      <rect x="4" y="13" width="24" height="1" fill="#6c8cd8" />
      <rect x="4" y="14" width="24" height="2" fill="#1c2c5c" />
      <rect x="4" y="17" width="24" height="2" fill="#202028" />
      <rect x="5" y="17" width="3" height="2" fill="#5cb85c" />
      <rect x="24" y="17" width="3" height="2" fill="#6c6c78" />
      <rect x="6" y="5" width="2" height="2" fill="#fcfc54" />
      <rect x="6" y="8" width="2" height="2" fill="#fcfc54" />
      <rect x="13" y="22" width="6" height="2" fill="#6c6c78" stroke="#000" />
      <rect x="7" y="25" width="18" height="5" fill="#000" transform="translate(1,1)" />
      <rect x="7" y="25" width="18" height="5" fill="#3c3c44" stroke="#000" />
      <rect x="8" y="26" width="16" height="1" fill="#6c6c78" />
      <rect x="21" y="28" width="2" height="1" fill="#00fc00" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "ReactOS's games: two playing cards fanned out beside a mine."
  @spec icon_reactos_games(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_reactos_games(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="3" y="4" width="13" height="18" fill="#000" transform="translate(1,1)" />
      <rect x="3" y="4" width="13" height="18" fill="#fff" stroke="#000" />
      <rect x="5" y="6" width="2" height="3" fill="#e00000" />
      <rect x="8" y="11" width="3" height="1" fill="#e00000" />
      <rect x="7" y="12" width="5" height="2" fill="#e00000" />
      <rect x="8" y="14" width="3" height="1" fill="#e00000" />
      <rect x="9" y="15" width="1" height="1" fill="#e00000" />
      <rect x="9" y="2" width="13" height="18" fill="#000" transform="translate(1,1)" />
      <rect x="9" y="2" width="13" height="18" fill="#fff" stroke="#000" />
      <rect x="11" y="4" width="2" height="3" fill="#000" />
      <rect x="15" y="8" width="1" height="1" fill="#000" />
      <rect x="14" y="9" width="3" height="1" fill="#000" />
      <rect x="13" y="10" width="5" height="2" fill="#000" />
      <rect x="15" y="12" width="1" height="2" fill="#000" />
      <rect x="14" y="14" width="3" height="1" fill="#000" />
      <rect x="18" y="16" width="2" height="2" fill="#000" />
      <rect x="21" y="19" width="9" height="9" fill="#000" transform="translate(1,1)" />
      <rect x="21" y="19" width="9" height="9" fill="#c0c0c0" stroke="#000" />
      <rect x="23" y="22" width="5" height="4" fill="#000" />
      <rect x="24" y="21" width="3" height="6" fill="#000" />
      <rect x="22" y="23" width="7" height="2" fill="#000" />
      <rect x="24" y="22" width="1" height="1" fill="#fff" />
      <rect x="25" y="20" width="1" height="1" fill="#000" />
      <rect x="25" y="27" width="1" height="1" fill="#000" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "ReactOS's accessories: a painter's palette and brush on a sheet of writing paper."
  @spec icon_reactos_accessories(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_reactos_accessories(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="3" y="2" width="17" height="24" fill="#000" transform="translate(1,1)" />
      <rect x="3" y="2" width="17" height="24" fill="#fffbe8" stroke="#000" />
      <rect x="5" y="5" width="13" height="1" fill="#000080" />
      <rect x="5" y="8" width="11" height="1" fill="#808080" />
      <rect x="5" y="11" width="13" height="1" fill="#808080" />
      <rect x="5" y="14" width="9" height="1" fill="#808080" />
      <rect x="12" y="15" width="16" height="12" fill="#000" transform="translate(1,1)" />
      <rect x="13" y="15" width="14" height="12" fill="#d8b878" stroke="#000" />
      <rect x="12" y="17" width="1" height="8" fill="#d8b878" stroke="#000" />
      <rect x="15" y="17" width="3" height="3" fill="#e00000" />
      <rect x="20" y="17" width="3" height="3" fill="#fcfc00" />
      <rect x="15" y="22" width="3" height="3" fill="#0000e0" />
      <rect x="23" y="21" width="3" height="3" fill="#00a800" />
      <rect x="20" y="23" width="2" height="2" fill="#f0e0b8" stroke="#a88848" />
      <rect x="26" y="3" width="2" height="2" fill="#000" />
      <rect x="25" y="5" width="2" height="2" fill="#a86030" />
      <rect x="24" y="7" width="2" height="2" fill="#a86030" />
      <rect x="23" y="9" width="2" height="2" fill="#c0c0c0" />
      <rect x="22" y="11" width="2" height="2" fill="#e00000" />
      <rect x="21" y="13" width="1" height="1" fill="#e00000" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "ReactOS's system programs: a settings window with a gear over it."
  @spec icon_reactos_system(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_reactos_system(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="3" width="22" height="18" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="3" width="22" height="18" fill="#c0c0c0" stroke="#000" />
      <rect x="3" y="4" width="20" height="3" fill="#000080" />
      <rect x="4" y="5" width="7" height="1" fill="#fff" />
      <rect x="20" y="5" width="2" height="1" fill="#c0c0c0" />
      <rect x="4" y="9" width="2" height="2" fill="#fff" stroke="#808080" />
      <rect x="8" y="9" width="10" height="1" fill="#000" />
      <rect x="4" y="13" width="2" height="2" fill="#fff" stroke="#808080" />
      <rect x="8" y="13" width="8" height="1" fill="#000" />
      <rect x="4" y="17" width="14" height="2" fill="#fff" stroke="#808080" />
      <rect x="19" y="14" width="10" height="10" fill="#000" transform="translate(1,1)" />
      <rect x="21" y="14" width="6" height="12" fill="#606878" />
      <rect x="19" y="16" width="10" height="8" fill="#606878" />
      <rect x="20" y="15" width="8" height="10" fill="#8890a0" />
      <rect x="18" y="19" width="12" height="2" fill="#8890a0" />
      <rect x="23" y="13" width="2" height="14" fill="#8890a0" />
      <rect x="22" y="18" width="4" height="4" fill="#3c3c44" />
      <rect x="23" y="19" width="2" height="2" fill="#c0c0c0" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "ReactOS's screen savers: a dark monitor with green characters raining down it."
  @spec icon_reactos_screensavers(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_reactos_screensavers(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="1" width="28" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="1" width="28" height="22" fill="#3c3c44" stroke="#000" />
      <rect x="4" y="3" width="24" height="17" fill="#000" />
      <rect x="6" y="4" width="1" height="2" fill="#00a800" />
      <rect x="6" y="7" width="1" height="2" fill="#00fc00" />
      <rect x="6" y="10" width="1" height="1" fill="#c8ffc8" />
      <rect x="10" y="4" width="1" height="5" fill="#005800" />
      <rect x="10" y="10" width="1" height="3" fill="#00a800" />
      <rect x="10" y="14" width="1" height="1" fill="#c8ffc8" />
      <rect x="14" y="6" width="1" height="2" fill="#00a800" />
      <rect x="14" y="9" width="1" height="1" fill="#c8ffc8" />
      <rect x="18" y="4" width="1" height="8" fill="#005800" />
      <rect x="18" y="13" width="1" height="3" fill="#00fc00" />
      <rect x="18" y="17" width="1" height="1" fill="#c8ffc8" />
      <rect x="22" y="5" width="1" height="3" fill="#00a800" />
      <rect x="22" y="9" width="1" height="1" fill="#c8ffc8" />
      <rect x="25" y="4" width="1" height="6" fill="#005800" />
      <rect x="25" y="11" width="1" height="2" fill="#00fc00" />
      <rect x="25" y="14" width="1" height="1" fill="#c8ffc8" />
      <rect x="13" y="23" width="6" height="2" fill="#6c6c78" stroke="#000" />
      <rect x="8" y="26" width="16" height="4" fill="#000" transform="translate(1,1)" />
      <rect x="8" y="26" width="16" height="4" fill="#3c3c44" stroke="#000" />
      <rect x="9" y="27" width="14" height="1" fill="#6c6c78" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "KolibriOS: a 3½-inch floppy whose label carries a hummingbird (a kolibri)."
  @spec icon_kolibrios(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_kolibrios(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <path d="M2 2h24l4 4v24H2z" fill="#000" transform="translate(1,1)" />
      <path d="M2 2h24l4 4v24H2z" fill="#1c3c9c" stroke="#000" />
      <rect x="3" y="3" width="22" height="1" fill="#4c74d8" />
      <rect x="9" y="2" width="14" height="10" fill="#c8c8d0" stroke="#000" />
      <rect x="10" y="3" width="12" height="1" fill="#f0f0f8" />
      <rect x="17" y="4" width="3" height="6" fill="#1c3c9c" />
      <rect x="4" y="3" width="2" height="2" fill="#0c1c5c" />
      <rect x="6" y="15" width="20" height="14" fill="#fffbe8" stroke="#000" />
      <rect x="7" y="16" width="18" height="1" fill="#e0d8b8" />
      <rect x="11" y="18" width="4" height="1" fill="#48c8d8" />
      <rect x="10" y="19" width="5" height="1" fill="#48c8d8" />
      <rect x="10" y="20" width="4" height="1" fill="#2898b0" />
      <rect x="17" y="19" width="3" height="3" fill="#2ca84c" />
      <rect x="18" y="20" width="1" height="1" fill="#000" />
      <rect x="20" y="20" width="2" height="1" fill="#000" />
      <rect x="22" y="19" width="2" height="1" fill="#000" />
      <rect x="12" y="21" width="6" height="2" fill="#2ca84c" />
      <rect x="17" y="22" width="2" height="1" fill="#e02040" />
      <rect x="11" y="22" width="2" height="2" fill="#1c7c34" />
      <rect x="13" y="23" width="4" height="1" fill="#1c7c34" />
      <rect x="8" y="24" width="4" height="1" fill="#1c7c34" />
      <rect x="8" y="25" width="2" height="2" fill="#0c5c24" />
      <rect x="15" y="24" width="1" height="2" fill="#808080" />
      <rect x="21" y="26" width="3" height="1" fill="#e02040" />
      <rect x="21" y="27" width="3" height="1" fill="#fcb400" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "KolibriOS's games: falling coloured blocks above a stacked well, and a ball."
  @spec icon_kolibrios_games(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_kolibrios_games(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="3" y="2" width="20" height="27" fill="#000" transform="translate(1,1)" />
      <rect x="3" y="2" width="20" height="27" fill="#101828" stroke="#000" />
      <rect x="9" y="4" width="4" height="4" fill="#d040d0" stroke="#000" />
      <rect x="13" y="4" width="4" height="4" fill="#d040d0" stroke="#000" />
      <rect x="13" y="8" width="4" height="4" fill="#d040d0" stroke="#000" />
      <rect x="10" y="5" width="1" height="1" fill="#f8a8f8" />
      <rect x="4" y="21" width="4" height="4" fill="#2c64c8" stroke="#000" />
      <rect x="4" y="25" width="4" height="4" fill="#2c64c8" stroke="#000" />
      <rect x="8" y="25" width="4" height="4" fill="#2c64c8" stroke="#000" />
      <rect x="12" y="25" width="4" height="4" fill="#fcb400" stroke="#000" />
      <rect x="16" y="25" width="4" height="4" fill="#fcb400" stroke="#000" />
      <rect x="16" y="21" width="4" height="4" fill="#fcb400" stroke="#000" />
      <rect x="12" y="21" width="4" height="4" fill="#2ca84c" stroke="#000" />
      <rect x="18" y="17" width="4" height="4" fill="#2ca84c" stroke="#000" />
      <rect x="18" y="21" width="4" height="4" fill="#e02040" stroke="#000" />
      <rect x="5" y="22" width="1" height="1" fill="#8cb4ff" />
      <rect x="13" y="22" width="1" height="1" fill="#8ce0a0" />
      <rect x="17" y="26" width="1" height="1" fill="#ffe080" />
      <rect x="25" y="11" width="5" height="5" fill="#000" transform="translate(1,1)" />
      <rect x="26" y="11" width="3" height="5" fill="#fff" />
      <rect x="25" y="12" width="5" height="3" fill="#fff" />
      <rect x="26" y="12" width="1" height="1" fill="#c0c0c0" />
      <rect x="25" y="24" width="5" height="2" fill="#000" transform="translate(1,1)" />
      <rect x="25" y="24" width="5" height="2" fill="#48c8d8" stroke="#000" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "KolibriOS's demos: a screen of rainbow plasma with a wireframe cube in front."
  @spec icon_kolibrios_demos(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_kolibrios_demos(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="1" y="2" width="30" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="1" y="2" width="30" height="22" fill="#3c3c44" stroke="#000" />
      <rect x="3" y="4" width="26" height="18" fill="#200830" />
      <rect x="3" y="4" width="9" height="4" fill="#e02040" />
      <rect x="12" y="4" width="8" height="3" fill="#fcb400" />
      <rect x="20" y="4" width="9" height="5" fill="#d040d0" />
      <rect x="3" y="8" width="6" height="5" fill="#fcb400" />
      <rect x="22" y="9" width="7" height="5" fill="#2c64c8" />
      <rect x="3" y="13" width="5" height="5" fill="#2ca84c" />
      <rect x="24" y="14" width="5" height="5" fill="#48c8d8" />
      <rect x="3" y="18" width="10" height="4" fill="#48c8d8" />
      <rect x="20" y="19" width="9" height="3" fill="#2ca84c" />
      <rect x="10" y="6" width="13" height="12" fill="#200830" />
      <rect x="14" y="7" width="8" height="1" fill="#8c8cff" />
      <rect x="21" y="7" width="1" height="8" fill="#8c8cff" />
      <rect x="14" y="14" width="8" height="1" fill="#8c8cff" />
      <rect x="14" y="7" width="1" height="8" fill="#8c8cff" />
      <rect x="12" y="8" width="2" height="1" fill="#c0c0ff" />
      <rect x="19" y="8" width="2" height="1" fill="#c0c0ff" />
      <rect x="19" y="15" width="2" height="1" fill="#c0c0ff" />
      <rect x="12" y="15" width="2" height="1" fill="#c0c0ff" />
      <rect x="11" y="9" width="8" height="1" fill="#fff" />
      <rect x="11" y="9" width="1" height="8" fill="#fff" />
      <rect x="11" y="16" width="8" height="1" fill="#fff" />
      <rect x="18" y="9" width="1" height="8" fill="#fff" />
      <rect x="12" y="25" width="8" height="2" fill="#6c6c78" stroke="#000" />
      <rect x="7" y="27" width="18" height="3" fill="#3c3c44" stroke="#000" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "KolibriOS's accessories: a notepad page with a pencil, beside a calculator."
  @spec icon_kolibrios_accessories(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_kolibrios_accessories(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="3" width="16" height="24" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="3" width="16" height="24" fill="#fffbe8" stroke="#000" />
      <rect x="2" y="3" width="16" height="3" fill="#2c64c8" stroke="#000" />
      <rect x="4" y="9" width="12" height="1" fill="#808080" />
      <rect x="4" y="12" width="10" height="1" fill="#808080" />
      <rect x="4" y="15" width="12" height="1" fill="#808080" />
      <rect x="4" y="18" width="7" height="1" fill="#808080" />
      <rect x="12" y="17" width="2" height="2" fill="#fcb400" />
      <rect x="10" y="19" width="2" height="2" fill="#fcb400" />
      <rect x="8" y="21" width="2" height="2" fill="#fcb400" />
      <rect x="14" y="15" width="2" height="2" fill="#e08080" />
      <rect x="7" y="23" width="1" height="1" fill="#000" />
      <rect x="17" y="10" width="13" height="20" fill="#000" transform="translate(1,1)" />
      <rect x="17" y="10" width="13" height="20" fill="#3c3c44" stroke="#000" />
      <rect x="19" y="12" width="9" height="4" fill="#9cd89c" stroke="#000" />
      <rect x="24" y="13" width="3" height="2" fill="#1c4c1c" />
      <rect x="19" y="18" width="2" height="2" fill="#c8c8d0" />
      <rect x="22" y="18" width="2" height="2" fill="#c8c8d0" />
      <rect x="25" y="18" width="3" height="2" fill="#e02040" />
      <rect x="19" y="21" width="2" height="2" fill="#c8c8d0" />
      <rect x="22" y="21" width="2" height="2" fill="#c8c8d0" />
      <rect x="25" y="21" width="3" height="2" fill="#fcb400" />
      <rect x="19" y="24" width="2" height="2" fill="#c8c8d0" />
      <rect x="22" y="24" width="2" height="2" fill="#c8c8d0" />
      <rect x="25" y="24" width="3" height="4" fill="#2c64c8" />
      <rect x="19" y="27" width="5" height="1" fill="#c8c8d0" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "KolibriOS's system tools: a gear before a process monitor's bars."
  @spec icon_kolibrios_system(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_kolibrios_system(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="6" y="2" width="24" height="20" fill="#000" transform="translate(1,1)" />
      <rect x="6" y="2" width="24" height="20" fill="#c0c0c0" stroke="#000" />
      <rect x="6" y="2" width="24" height="3" fill="#1c3c9c" stroke="#000" />
      <rect x="26" y="3" width="2" height="1" fill="#fff" />
      <rect x="8" y="7" width="20" height="13" fill="#0c1c10" stroke="#000" />
      <rect x="10" y="15" width="2" height="4" fill="#00fc00" />
      <rect x="13" y="11" width="2" height="8" fill="#00fc00" />
      <rect x="16" y="13" width="2" height="6" fill="#00fc00" />
      <rect x="19" y="9" width="2" height="10" fill="#fcfc54" />
      <rect x="22" y="14" width="2" height="5" fill="#00fc00" />
      <rect x="25" y="12" width="2" height="7" fill="#00fc00" />
      <rect x="10" y="17" width="3" height="2" fill="#000" transform="translate(1,1)" />
      <rect x="10" y="17" width="3" height="13" fill="#6c6c78" stroke="#000" />
      <rect x="5" y="22" width="13" height="3" fill="#6c6c78" stroke="#000" />
      <rect x="6" y="18" width="3" height="3" fill="#6c6c78" stroke="#000" />
      <rect x="14" y="18" width="3" height="3" fill="#6c6c78" stroke="#000" />
      <rect x="6" y="26" width="3" height="3" fill="#6c6c78" stroke="#000" />
      <rect x="14" y="26" width="3" height="3" fill="#6c6c78" stroke="#000" />
      <rect x="7" y="19" width="9" height="9" fill="#6c6c78" />
      <rect x="8" y="20" width="7" height="7" fill="#8c8c98" />
      <rect x="8" y="20" width="7" height="1" fill="#b8b8c4" />
      <rect x="9" y="21" width="5" height="5" fill="#c0c0c0" stroke="#000" />
      <rect x="10" y="22" width="3" height="3" fill="#3c3c44" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "RISC OS: a monitor showing its grey desktop, a cream-titled window and the icon bar along the bottom."
  @spec icon_riscos(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_riscos(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="1" width="28" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="1" width="28" height="22" fill="#e8e4d8" stroke="#000" />
      <rect x="3" y="2" width="26" height="1" fill="#fff" />
      <rect x="4" y="3" width="24" height="17" fill="#8c8c8c" />
      <rect x="5" y="4" width="1" height="1" fill="#a8a8a8" />
      <rect x="11" y="6" width="1" height="1" fill="#a8a8a8" />
      <rect x="24" y="5" width="1" height="1" fill="#a8a8a8" />
      <rect x="7" y="5" width="14" height="10" fill="#dcdcdc" stroke="#000" />
      <rect x="7" y="5" width="14" height="2" fill="#f4e4a0" stroke="#000" />
      <rect x="8" y="9" width="3" height="3" fill="#2c64c8" />
      <rect x="13" y="9" width="3" height="3" fill="#2c64c8" />
      <rect x="8" y="9" width="1" height="1" fill="#8cb4ff" />
      <rect x="13" y="9" width="1" height="1" fill="#8cb4ff" />
      <rect x="4" y="17" width="24" height="3" fill="#dcdcdc" />
      <rect x="4" y="17" width="24" height="1" fill="#fff" />
      <rect x="5" y="18" width="2" height="2" fill="#fff" stroke="#808080" />
      <rect x="9" y="18" width="2" height="2" fill="#2c64c8" />
      <rect x="21" y="18" width="1" height="2" fill="#e02040" />
      <rect x="22" y="18" width="1" height="2" fill="#fcb400" />
      <rect x="23" y="18" width="1" height="2" fill="#2ca84c" />
      <rect x="24" y="18" width="1" height="2" fill="#2c64c8" />
      <rect x="13" y="23" width="6" height="2" fill="#a8a49c" stroke="#000" />
      <rect x="7" y="26" width="18" height="4" fill="#000" transform="translate(1,1)" />
      <rect x="7" y="26" width="18" height="4" fill="#e8e4d8" stroke="#000" />
      <rect x="21" y="28" width="2" height="1" fill="#00c000" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "RISC OS's games: a spaceship firing at a tumbling meteor, beside a mine."
  @spec icon_riscos_games(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_riscos_games(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="1" y="1" width="22" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="1" y="1" width="22" height="22" fill="#0c0c20" stroke="#000" />
      <rect x="3" y="3" width="1" height="1" fill="#fff" />
      <rect x="18" y="4" width="1" height="1" fill="#a8b8ff" />
      <rect x="6" y="17" width="1" height="1" fill="#fff" />
      <rect x="12" y="4" width="6" height="2" fill="#48a8e8" />
      <rect x="11" y="6" width="8" height="5" fill="#48a8e8" />
      <rect x="12" y="11" width="5" height="2" fill="#48a8e8" />
      <rect x="13" y="7" width="2" height="2" fill="#0c0c20" />
      <rect x="16" y="9" width="2" height="1" fill="#0c0c20" />
      <rect x="12" y="6" width="2" height="1" fill="#a8d8ff" />
      <rect x="6" y="14" width="1" height="1" fill="#fcfc54" />
      <rect x="8" y="12" width="1" height="1" fill="#fcfc54" />
      <rect x="4" y="18" width="2" height="1" fill="#fcfc54" />
      <rect x="3" y="19" width="4" height="1" fill="#fcfc54" />
      <rect x="2" y="20" width="2" height="1" fill="#fcfc54" />
      <rect x="6" y="20" width="2" height="1" fill="#fcfc54" />
      <rect x="20" y="20" width="10" height="10" fill="#000" transform="translate(1,1)" />
      <rect x="20" y="20" width="10" height="10" fill="#c0c0c0" stroke="#000" />
      <rect x="22" y="23" width="6" height="4" fill="#000" />
      <rect x="23" y="22" width="4" height="6" fill="#000" />
      <rect x="21" y="24" width="8" height="2" fill="#000" />
      <rect x="24" y="21" width="2" height="8" fill="#000" />
      <rect x="23" y="23" width="1" height="1" fill="#fff" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "RISC OS's accessories: a curve drawn on paper with a pen, beside a note on a stave."
  @spec icon_riscos_accessories(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_riscos_accessories(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="2" width="18" height="24" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="2" width="18" height="24" fill="#fff" stroke="#000" />
      <rect x="2" y="2" width="18" height="3" fill="#f4e4a0" stroke="#000" />
      <rect x="4" y="18" width="2" height="2" fill="#e02040" />
      <rect x="6" y="15" width="2" height="3" fill="#e02040" />
      <rect x="8" y="12" width="2" height="3" fill="#e02040" />
      <rect x="10" y="11" width="2" height="2" fill="#e02040" />
      <rect x="12" y="12" width="2" height="2" fill="#e02040" />
      <rect x="14" y="14" width="2" height="3" fill="#e02040" />
      <rect x="4" y="21" width="12" height="2" fill="#2c64c8" />
      <rect x="16" y="9" width="2" height="2" fill="#000" />
      <rect x="15" y="11" width="2" height="2" fill="#606060" />
      <rect x="17" y="7" width="3" height="2" fill="#fcb400" />
      <rect x="19" y="5" width="3" height="2" fill="#fcb400" />
      <rect x="21" y="3" width="2" height="2" fill="#a05020" />
      <rect x="18" y="16" width="12" height="13" fill="#000" transform="translate(1,1)" />
      <rect x="18" y="16" width="12" height="13" fill="#fffbe8" stroke="#000" />
      <rect x="19" y="19" width="10" height="1" fill="#808080" />
      <rect x="19" y="22" width="10" height="1" fill="#808080" />
      <rect x="19" y="25" width="10" height="1" fill="#808080" />
      <rect x="21" y="23" width="3" height="3" fill="#000" />
      <rect x="23" y="18" width="1" height="6" fill="#000" />
      <rect x="24" y="18" width="2" height="1" fill="#000" />
      <rect x="25" y="19" width="1" height="1" fill="#000" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "RISC OS's system tools: a filer window of blue folders before a settings cog."
  @spec icon_riscos_system(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_riscos_system(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="2" width="24" height="18" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="2" width="24" height="18" fill="#dcdcdc" stroke="#000" />
      <rect x="2" y="2" width="24" height="3" fill="#f4e4a0" stroke="#000" />
      <rect x="4" y="8" width="5" height="4" fill="#2c64c8" stroke="#000" />
      <rect x="4" y="7" width="2" height="1" fill="#2c64c8" />
      <rect x="11" y="8" width="5" height="4" fill="#2c64c8" stroke="#000" />
      <rect x="11" y="7" width="2" height="1" fill="#2c64c8" />
      <rect x="18" y="8" width="5" height="4" fill="#2c64c8" stroke="#000" />
      <rect x="18" y="7" width="2" height="1" fill="#2c64c8" />
      <rect x="4" y="14" width="5" height="1" fill="#000" />
      <rect x="11" y="14" width="4" height="1" fill="#000" />
      <rect x="18" y="14" width="5" height="1" fill="#000" />
      <rect x="20" y="17" width="3" height="2" fill="#000" transform="translate(1,1)" />
      <rect x="20" y="17" width="3" height="13" fill="#e02040" stroke="#000" />
      <rect x="15" y="22" width="13" height="3" fill="#e02040" stroke="#000" />
      <rect x="16" y="18" width="3" height="3" fill="#e02040" stroke="#000" />
      <rect x="24" y="18" width="3" height="3" fill="#e02040" stroke="#000" />
      <rect x="16" y="26" width="3" height="3" fill="#e02040" stroke="#000" />
      <rect x="24" y="26" width="3" height="3" fill="#e02040" stroke="#000" />
      <rect x="17" y="19" width="9" height="9" fill="#e02040" />
      <rect x="18" y="20" width="7" height="7" fill="#f05060" />
      <rect x="19" y="21" width="5" height="5" fill="#dcdcdc" stroke="#000" />
      <rect x="20" y="22" width="3" height="3" fill="#606060" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "The Atari ST: its grey keyboard-computer wedge with the slanted function keys, a floppy going in."
  @spec icon_atarist(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_atarist(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="1" y="12" width="30" height="15" fill="#000" transform="translate(1,1)" />
      <path d="M1 16 L4 12 H31 V27 H1 Z" fill="#d8d4c8" stroke="#000" />
      <rect x="4" y="13" width="26" height="1" fill="#f4f0e4" />
      <rect x="5" y="15" width="2" height="1" fill="#606060" />
      <rect x="8" y="14" width="2" height="2" fill="#606060" />
      <rect x="11" y="14" width="2" height="2" fill="#606060" />
      <rect x="14" y="14" width="2" height="2" fill="#606060" />
      <rect x="17" y="14" width="2" height="2" fill="#606060" />
      <rect x="20" y="14" width="2" height="2" fill="#606060" />
      <rect x="3" y="18" width="20" height="2" fill="#8c8c8c" />
      <rect x="3" y="21" width="20" height="2" fill="#8c8c8c" />
      <rect x="5" y="24" width="14" height="2" fill="#8c8c8c" />
      <rect x="24" y="18" width="6" height="8" fill="#8c8c8c" />
      <rect x="4" y="19" width="1" height="1" fill="#d8d4c8" />
      <rect x="7" y="19" width="1" height="1" fill="#d8d4c8" />
      <rect x="10" y="19" width="1" height="1" fill="#d8d4c8" />
      <rect x="13" y="19" width="1" height="1" fill="#d8d4c8" />
      <rect x="16" y="19" width="1" height="1" fill="#d8d4c8" />
      <rect x="19" y="19" width="1" height="1" fill="#d8d4c8" />
      <rect x="6" y="22" width="1" height="1" fill="#d8d4c8" />
      <rect x="9" y="22" width="1" height="1" fill="#d8d4c8" />
      <rect x="12" y="22" width="1" height="1" fill="#d8d4c8" />
      <rect x="15" y="22" width="1" height="1" fill="#d8d4c8" />
      <rect x="18" y="22" width="1" height="1" fill="#d8d4c8" />
      <rect x="18" y="2" width="11" height="11" fill="#000" transform="translate(1,1)" />
      <rect x="18" y="2" width="11" height="11" fill="#2c64c8" stroke="#000" />
      <rect x="21" y="2" width="5" height="4" fill="#c8c8d0" />
      <rect x="24" y="3" width="1" height="2" fill="#2c64c8" />
      <rect x="20" y="8" width="7" height="4" fill="#fff" />
      <rect x="21" y="9" width="5" height="1" fill="#e02040" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "The Atari ST's games: a black joystick with its red fire button."
  @spec icon_atarist_games(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_atarist_games(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="5" y="18" width="22" height="11" fill="#000" transform="translate(1,1)" />
      <rect x="5" y="18" width="22" height="11" fill="#202020" stroke="#000" />
      <rect x="6" y="19" width="20" height="1" fill="#505050" />
      <rect x="7" y="20" width="5" height="3" fill="#e02040" stroke="#000" />
      <rect x="8" y="20" width="2" height="1" fill="#ff8090" />
      <rect x="15" y="4" width="4" height="16" fill="#000" />
      <rect x="16" y="5" width="2" height="14" fill="#404040" />
      <rect x="13" y="2" width="8" height="5" fill="#000" />
      <rect x="14" y="3" width="6" height="3" fill="#303030" />
      <rect x="14" y="3" width="2" height="1" fill="#707070" />
      <rect x="13" y="20" width="8" height="2" fill="#606060" />
      <rect x="2" y="26" width="2" height="2" fill="#808080" />
      <rect x="1" y="27" width="1" height="3" fill="#808080" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "The Atari ST's demos: a screen of rainbow raster bars with a scrolling line of text."
  @spec icon_atarist_demos(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_atarist_demos(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="1" y="2" width="30" height="22" fill="#000" transform="translate(1,1)" />
      <rect x="1" y="2" width="30" height="22" fill="#3c3c44" stroke="#000" />
      <rect x="3" y="4" width="26" height="18" fill="#000" />
      <rect x="3" y="5" width="26" height="1" fill="#e02040" />
      <rect x="3" y="6" width="26" height="1" fill="#fc6040" />
      <rect x="3" y="7" width="26" height="1" fill="#fcb400" />
      <rect x="3" y="8" width="26" height="1" fill="#fcfc54" />
      <rect x="3" y="10" width="26" height="1" fill="#48c8d8" />
      <rect x="3" y="11" width="26" height="1" fill="#2c64c8" />
      <rect x="3" y="12" width="26" height="1" fill="#8040c0" />
      <rect x="5" y="16" width="2" height="3" fill="#fff" />
      <rect x="8" y="16" width="2" height="3" fill="#fff" />
      <rect x="11" y="17" width="2" height="2" fill="#fff" />
      <rect x="14" y="16" width="2" height="3" fill="#fff" />
      <rect x="17" y="16" width="3" height="1" fill="#fff" />
      <rect x="18" y="17" width="1" height="2" fill="#fff" />
      <rect x="21" y="16" width="2" height="3" fill="#fff" />
      <rect x="24" y="17" width="2" height="2" fill="#fff" />
      <rect x="12" y="25" width="8" height="2" fill="#6c6c78" stroke="#000" />
      <rect x="7" y="27" width="18" height="3" fill="#3c3c44" stroke="#000" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "The Atari ST's desktop: the green GEM desktop with its menu bar and two floppy icons."
  @spec icon_atarist_system(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_atarist_system(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="2" width="28" height="26" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="2" width="28" height="26" fill="#3ca83c" stroke="#000" />
      <rect x="3" y="3" width="26" height="3" fill="#fff" />
      <rect x="4" y="4" width="3" height="1" fill="#000" />
      <rect x="9" y="4" width="3" height="1" fill="#000" />
      <rect x="14" y="4" width="3" height="1" fill="#000" />
      <rect x="3" y="6" width="26" height="1" fill="#000" />
      <rect x="5" y="9" width="7" height="7" fill="#fff" stroke="#000" />
      <rect x="7" y="9" width="3" height="3" fill="#000" />
      <rect x="8" y="10" width="1" height="1" fill="#fff" />
      <rect x="7" y="13" width="3" height="2" fill="#c0c0c0" />
      <rect x="15" y="9" width="7" height="7" fill="#fff" stroke="#000" />
      <rect x="17" y="9" width="3" height="3" fill="#000" />
      <rect x="18" y="10" width="1" height="1" fill="#fff" />
      <rect x="17" y="13" width="3" height="2" fill="#c0c0c0" />
      <rect x="4" y="17" width="9" height="2" fill="#fff" />
      <rect x="14" y="17" width="9" height="2" fill="#fff" />
      <rect x="5" y="22" width="4" height="5" fill="#fff" stroke="#000" />
      <rect x="5" y="22" width="4" height="1" fill="#808080" />
      <rect x="22" y="22" width="6" height="4" fill="#fff" stroke="#000" />
      <rect x="23" y="20" width="4" height="2" fill="#fff" stroke="#000" />
      <rect x="25" y="13" width="1" height="1" fill="#fff" />
      <rect x="25" y="14" width="2" height="1" fill="#fff" />
      <rect x="25" y="15" width="3" height="1" fill="#fff" />
      <rect x="25" y="16" width="1" height="2" fill="#fff" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "Damn Small Linux: its CD with the Linux penguin standing in front."
  @spec icon_dsl(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dsl(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="11" y="3" width="10" height="1" fill="#000" />
      <rect x="9" y="4" width="13" height="1" fill="#000" />
      <rect x="7" y="5" width="17" height="1" fill="#000" />
      <rect x="6" y="6" width="19" height="1" fill="#000" />
      <rect x="5" y="7" width="21" height="1" fill="#000" />
      <rect x="5" y="8" width="21" height="1" fill="#000" />
      <rect x="4" y="9" width="23" height="1" fill="#000" />
      <rect x="3" y="10" width="24" height="1" fill="#000" />
      <rect x="3" y="11" width="25" height="1" fill="#000" />
      <rect x="3" y="12" width="25" height="1" fill="#000" />
      <rect x="3" y="13" width="25" height="1" fill="#000" />
      <rect x="3" y="14" width="25" height="1" fill="#000" />
      <rect x="3" y="15" width="26" height="1" fill="#000" />
      <rect x="3" y="16" width="25" height="1" fill="#000" />
      <rect x="3" y="17" width="25" height="1" fill="#000" />
      <rect x="3" y="18" width="25" height="1" fill="#000" />
      <rect x="3" y="19" width="25" height="1" fill="#000" />
      <rect x="3" y="20" width="24" height="1" fill="#000" />
      <rect x="4" y="21" width="23" height="1" fill="#000" />
      <rect x="5" y="22" width="21" height="1" fill="#000" />
      <rect x="5" y="23" width="21" height="1" fill="#000" />
      <rect x="6" y="24" width="19" height="1" fill="#000" />
      <rect x="7" y="25" width="17" height="1" fill="#000" />
      <rect x="9" y="26" width="13" height="1" fill="#000" />
      <rect x="11" y="27" width="10" height="1" fill="#000" />
      <rect x="10" y="2" width="10" height="1" fill="#000" />
      <rect x="8" y="3" width="13" height="1" fill="#000" />
      <rect x="6" y="4" width="17" height="1" fill="#000" />
      <rect x="5" y="5" width="19" height="1" fill="#000" />
      <rect x="4" y="6" width="21" height="1" fill="#000" />
      <rect x="4" y="7" width="21" height="1" fill="#000" />
      <rect x="3" y="8" width="23" height="1" fill="#000" />
      <rect x="2" y="9" width="24" height="1" fill="#000" />
      <rect x="2" y="10" width="25" height="1" fill="#000" />
      <rect x="2" y="11" width="25" height="1" fill="#000" />
      <rect x="2" y="12" width="25" height="1" fill="#000" />
      <rect x="2" y="13" width="25" height="1" fill="#000" />
      <rect x="2" y="14" width="26" height="1" fill="#000" />
      <rect x="2" y="15" width="25" height="1" fill="#000" />
      <rect x="2" y="16" width="25" height="1" fill="#000" />
      <rect x="2" y="17" width="25" height="1" fill="#000" />
      <rect x="2" y="18" width="25" height="1" fill="#000" />
      <rect x="2" y="19" width="24" height="1" fill="#000" />
      <rect x="3" y="20" width="23" height="1" fill="#000" />
      <rect x="4" y="21" width="21" height="1" fill="#000" />
      <rect x="4" y="22" width="21" height="1" fill="#000" />
      <rect x="5" y="23" width="19" height="1" fill="#000" />
      <rect x="6" y="24" width="17" height="1" fill="#000" />
      <rect x="8" y="25" width="13" height="1" fill="#000" />
      <rect x="10" y="26" width="10" height="1" fill="#000" />
      <rect x="10" y="3" width="9" height="1" fill="#d0d4dc" />
      <rect x="8" y="4" width="13" height="1" fill="#d0d4dc" />
      <rect x="7" y="5" width="15" height="1" fill="#d0d4dc" />
      <rect x="6" y="6" width="17" height="1" fill="#d0d4dc" />
      <rect x="5" y="7" width="19" height="1" fill="#d0d4dc" />
      <rect x="4" y="8" width="21" height="1" fill="#d0d4dc" />
      <rect x="4" y="9" width="21" height="1" fill="#d0d4dc" />
      <rect x="3" y="10" width="23" height="1" fill="#d0d4dc" />
      <rect x="3" y="11" width="23" height="1" fill="#d0d4dc" />
      <rect x="3" y="12" width="23" height="1" fill="#d0d4dc" />
      <rect x="3" y="13" width="23" height="1" fill="#d0d4dc" />
      <rect x="2" y="14" width="24" height="1" fill="#d0d4dc" />
      <rect x="3" y="15" width="23" height="1" fill="#d0d4dc" />
      <rect x="3" y="16" width="23" height="1" fill="#d0d4dc" />
      <rect x="3" y="17" width="23" height="1" fill="#d0d4dc" />
      <rect x="3" y="18" width="23" height="1" fill="#d0d4dc" />
      <rect x="4" y="19" width="21" height="1" fill="#d0d4dc" />
      <rect x="4" y="20" width="21" height="1" fill="#d0d4dc" />
      <rect x="5" y="21" width="19" height="1" fill="#d0d4dc" />
      <rect x="6" y="22" width="17" height="1" fill="#d0d4dc" />
      <rect x="7" y="23" width="15" height="1" fill="#d0d4dc" />
      <rect x="8" y="24" width="13" height="1" fill="#d0d4dc" />
      <rect x="10" y="25" width="9" height="1" fill="#d0d4dc" />
      <rect x="8" y="6" width="6" height="1" fill="#b8e0f8" />
      <rect x="7" y="7" width="7" height="1" fill="#c8f0d0" />
      <rect x="6" y="8" width="8" height="1" fill="#f8f0b8" />
      <rect x="12" y="11" width="5" height="1" fill="#8890a0" />
      <rect x="11" y="12" width="7" height="1" fill="#8890a0" />
      <rect x="11" y="13" width="7" height="1" fill="#8890a0" />
      <rect x="10" y="14" width="8" height="1" fill="#8890a0" />
      <rect x="11" y="15" width="7" height="1" fill="#8890a0" />
      <rect x="11" y="16" width="7" height="1" fill="#8890a0" />
      <rect x="12" y="17" width="5" height="1" fill="#8890a0" />
      <rect x="13" y="13" width="3" height="1" fill="#008080" />
      <rect x="12" y="14" width="4" height="1" fill="#008080" />
      <rect x="13" y="15" width="3" height="1" fill="#008080" />
      <rect x="19" y="15" width="10" height="13" fill="#000" />
      <rect x="21" y="19" width="6" height="8" fill="#fff" />
      <rect x="21" y="17" width="2" height="2" fill="#fff" />
      <rect x="25" y="17" width="2" height="2" fill="#fff" />
      <rect x="22" y="18" width="1" height="1" fill="#000" />
      <rect x="25" y="18" width="1" height="1" fill="#000" />
      <rect x="23" y="19" width="2" height="2" fill="#f8b800" />
      <rect x="18" y="28" width="5" height="2" fill="#f8b800" />
      <rect x="25" y="28" width="5" height="2" fill="#f8b800" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "DSL's games: a hand of playing cards with a penguin on the ace, as The Ace of Penguins draws it."
  @spec icon_dsl_games(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dsl_games(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="3" y="5" width="14" height="20" fill="#000" transform="translate(1,1)" />
      <rect x="3" y="5" width="14" height="20" fill="#2c64c8" stroke="#000" />
      <rect x="5" y="7" width="10" height="16" fill="#4888e0" />
      <rect x="6" y="8" width="2" height="2" fill="#2c64c8" />
      <rect x="10" y="12" width="2" height="2" fill="#2c64c8" />
      <rect x="6" y="16" width="2" height="2" fill="#2c64c8" />
      <rect x="12" y="19" width="2" height="2" fill="#2c64c8" />
      <rect x="13" y="7" width="15" height="21" fill="#000" transform="translate(1,1)" />
      <rect x="13" y="7" width="15" height="21" fill="#fff" stroke="#000" />
      <rect x="15" y="9" width="2" height="3" fill="#e02040" />
      <rect x="14" y="10" width="4" height="1" fill="#e02040" />
      <rect x="18" y="13" width="6" height="8" fill="#000" />
      <rect x="19" y="15" width="4" height="6" fill="#fff" />
      <rect x="19" y="14" width="1" height="1" fill="#fff" />
      <rect x="22" y="14" width="1" height="1" fill="#fff" />
      <rect x="20" y="15" width="2" height="1" fill="#f8b800" />
      <rect x="17" y="21" width="3" height="1" fill="#f8b800" />
      <rect x="22" y="21" width="3" height="1" fill="#f8b800" />
      <rect x="24" y="23" width="2" height="3" fill="#e02040" />
      <rect x="23" y="24" width="4" height="1" fill="#e02040" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "DSL's programs: a paint palette with a brush over a page of text, mtPaint and Ted."
  @spec icon_dsl_apps(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dsl_apps(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="4" y="2" width="18" height="24" fill="#000" transform="translate(1,1)" />
      <rect x="4" y="2" width="18" height="24" fill="#fff" stroke="#000" />
      <rect x="7" y="5" width="12" height="2" fill="#2c64c8" />
      <rect x="7" y="9" width="12" height="1" fill="#808080" />
      <rect x="7" y="11" width="10" height="1" fill="#808080" />
      <rect x="7" y="13" width="12" height="1" fill="#808080" />
      <rect x="7" y="15" width="8" height="1" fill="#808080" />
      <rect x="12" y="16" width="17" height="13" fill="#000" transform="translate(1,1)" />
      <rect x="12" y="16" width="17" height="13" fill="#d8b070" stroke="#000" />
      <rect x="14" y="18" width="3" height="3" fill="#e02040" />
      <rect x="19" y="18" width="3" height="3" fill="#f8d800" />
      <rect x="24" y="18" width="3" height="3" fill="#2c64c8" />
      <rect x="14" y="23" width="3" height="3" fill="#30a030" />
      <rect x="21" y="23" width="5" height="4" fill="#a07840" />
      <rect x="26" y="4" width="2" height="12" fill="#000" />
      <rect x="27" y="5" width="1" height="10" fill="#a07840" />
      <rect x="25" y="15" width="4" height="3" fill="#000" />
      <rect x="26" y="16" width="2" height="2" fill="#e02040" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "DSL's system: a black terminal window with a green prompt."
  @spec icon_dsl_system(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_dsl_system(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="4" width="28" height="23" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="4" width="28" height="23" fill="#c8ccd4" stroke="#000" />
      <rect x="3" y="5" width="26" height="3" fill="#7a5030" />
      <rect x="25" y="6" width="3" height="1" fill="#fff" />
      <rect x="4" y="9" width="24" height="16" fill="#101010" />
      <rect x="6" y="11" width="2" height="1" fill="#40e040" />
      <rect x="8" y="12" width="2" height="1" fill="#40e040" />
      <rect x="6" y="13" width="2" height="1" fill="#40e040" />
      <rect x="12" y="11" width="10" height="1" fill="#c0c0c0" />
      <rect x="6" y="16" width="14" height="1" fill="#808080" />
      <rect x="6" y="18" width="10" height="1" fill="#808080" />
      <rect x="6" y="21" width="2" height="1" fill="#40e040" />
      <rect x="9" y="20" width="2" height="3" fill="#f0f0f0" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "The PDP-11/70: its front panel, rows of lights over the red and magenta switches, in a tall cabinet."
  @spec icon_pdp11(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_pdp11(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="6" y="1" width="20" height="30" fill="#000" transform="translate(1,1)" />
      <rect x="6" y="1" width="20" height="30" fill="#c8ccd4" stroke="#000" />
      <rect x="8" y="3" width="16" height="13" fill="#3a3a44" />
      <rect x="9" y="4" width="14" height="2" fill="#b02060" />
      <rect x="9" y="7" width="1" height="1" fill="#ff5050" />
      <rect x="11" y="7" width="1" height="1" fill="#ff5050" />
      <rect x="14" y="7" width="1" height="1" fill="#ff5050" />
      <rect x="17" y="7" width="1" height="1" fill="#ff5050" />
      <rect x="18" y="7" width="1" height="1" fill="#ff5050" />
      <rect x="21" y="7" width="1" height="1" fill="#ff5050" />
      <rect x="10" y="9" width="1" height="1" fill="#ff5050" />
      <rect x="12" y="9" width="1" height="1" fill="#ff5050" />
      <rect x="13" y="9" width="1" height="1" fill="#ff5050" />
      <rect x="16" y="9" width="1" height="1" fill="#ff5050" />
      <rect x="20" y="9" width="1" height="1" fill="#ff5050" />
      <rect x="22" y="9" width="1" height="1" fill="#ff5050" />
      <rect x="9" y="12" width="2" height="3" fill="#d02840" />
      <rect x="12" y="12" width="2" height="3" fill="#d02840" />
      <rect x="15" y="12" width="2" height="3" fill="#b02060" />
      <rect x="18" y="12" width="2" height="3" fill="#b02060" />
      <rect x="21" y="12" width="2" height="3" fill="#d02840" />
      <rect x="9" y="12" width="2" height="1" fill="#ff8090" />
      <rect x="15" y="12" width="2" height="1" fill="#e070a0" />
      <rect x="8" y="18" width="16" height="5" fill="#8890a0" />
      <rect x="9" y="19" width="6" height="3" fill="#202028" />
      <rect x="10" y="20" width="4" height="1" fill="#4be04b" />
      <rect x="17" y="19" width="2" height="2" fill="#202028" />
      <rect x="20" y="19" width="2" height="2" fill="#202028" />
      <rect x="8" y="25" width="16" height="1" fill="#8890a0" />
      <rect x="8" y="27" width="16" height="1" fill="#8890a0" />
      <rect x="8" y="29" width="16" height="1" fill="#8890a0" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "The PDP-11's games: a green terminal screen with a robot chase drawn in letters."
  @spec icon_pdp11_games(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_pdp11_games(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="2" y="3" width="28" height="21" fill="#000" transform="translate(1,1)" />
      <rect x="2" y="3" width="28" height="21" fill="#d8d4c8" stroke="#000" />
      <rect x="4" y="5" width="24" height="16" fill="#0a140a" />
      <rect x="5" y="6" width="22" height="1" fill="#2c8a2c" />
      <rect x="5" y="19" width="22" height="1" fill="#2c8a2c" />
      <rect x="9" y="9" width="3" height="1" fill="#4be04b" />
      <rect x="10" y="8" width="1" height="3" fill="#4be04b" />
      <rect x="20" y="9" width="3" height="1" fill="#4be04b" />
      <rect x="21" y="8" width="1" height="3" fill="#4be04b" />
      <rect x="23" y="14" width="3" height="1" fill="#4be04b" />
      <rect x="24" y="13" width="1" height="3" fill="#4be04b" />
      <rect x="14" y="13" width="3" height="3" fill="#a0ffa0" />
      <rect x="15" y="14" width="1" height="1" fill="#0a140a" />
      <rect x="7" y="15" width="2" height="1" fill="#4be04b" />
      <rect x="8" y="16" width="1" height="1" fill="#4be04b" />
      <rect x="6" y="25" width="20" height="5" fill="#000" transform="translate(1,1)" />
      <rect x="6" y="25" width="20" height="5" fill="#bcb8ac" stroke="#000" />
      <rect x="8" y="26" width="16" height="1" fill="#8c887c" />
      <rect x="8" y="28" width="16" height="1" fill="#8c887c" />
    </svg>
    """
  end

  attr :class, :string, default: nil

  @doc "The PDP-11's Unix tools: a page of C code with its braces, beside the # prompt."
  @spec icon_pdp11_tools(map()) :: Phoenix.LiveView.Rendered.t()
  def icon_pdp11_tools(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 32 32" shape-rendering="crispEdges" aria-hidden="true">
      <rect x="4" y="2" width="20" height="26" fill="#000" transform="translate(1,1)" />
      <rect x="4" y="2" width="20" height="26" fill="#fff" stroke="#000" />
      <rect x="7" y="5" width="8" height="1" fill="#2c64c8" />
      <rect x="7" y="8" width="1" height="3" fill="#000" />
      <rect x="8" y="7" width="1" height="1" fill="#000" />
      <rect x="8" y="11" width="1" height="1" fill="#000" />
      <rect x="10" y="9" width="9" height="1" fill="#808080" />
      <rect x="10" y="12" width="7" height="1" fill="#808080" />
      <rect x="10" y="15" width="10" height="1" fill="#808080" />
      <rect x="7" y="18" width="1" height="3" fill="#000" />
      <rect x="6" y="17" width="1" height="1" fill="#000" />
      <rect x="6" y="21" width="1" height="1" fill="#000" />
      <rect x="10" y="20" width="6" height="1" fill="#808080" />
      <rect x="16" y="16" width="14" height="13" fill="#000" transform="translate(1,1)" />
      <rect x="16" y="16" width="14" height="13" fill="#0a140a" stroke="#000" />
      <rect x="18" y="19" width="1" height="5" fill="#4be04b" />
      <rect x="20" y="19" width="1" height="5" fill="#4be04b" />
      <rect x="17" y="20" width="5" height="1" fill="#4be04b" />
      <rect x="17" y="22" width="5" height="1" fill="#4be04b" />
      <rect x="24" y="23" width="3" height="1" fill="#4be04b" />
    </svg>
    """
  end
end
