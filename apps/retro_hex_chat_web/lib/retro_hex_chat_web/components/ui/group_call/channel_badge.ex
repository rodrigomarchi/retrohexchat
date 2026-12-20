defmodule RetroHexChatWeb.Components.UI.GroupCall.ChannelBadge do
  @moduledoc """
  Channel-level conference indicators.

  The conversation toolbar uses the icon entry with a popover. Tabs and the
  conversations sidebar use the compact glyph so all channel surfaces share the
  same summary derivation.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.EntryPopover
  import RetroHexChatWeb.Components.UI.NickFlag
  import RetroHexChatWeb.Components.UI.Popover
  import RetroHexChatWeb.Components.UI.ToolButton

  alias RetroHexChat.GroupCall.Policy
  alias RetroHexChatWeb.Components.UI.EntryPopover
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Params

  attr :channel, :string, required: true
  attr :active, :boolean, default: false
  attr :identified, :boolean, default: true
  attr :summary, :map, default: nil
  attr :on_open, :any, default: "group_call_open"

  attr :class, :any, default: nil

  @spec group_call_channel_entry(map()) :: Phoenix.LiveView.Rendered.t()
  def group_call_channel_entry(assigns) do
    assigns = assign_summary(assigns)

    ~H"""
    <%!-- Keyed: the strip gains and loses buttons as messages arrive, and an
          unkeyed entry would be rebuilt — closing its open summary. --%>
    <div
      id={"group-call-entry-#{@channel}"}
      class={classes(["conversation-toolbar-entry flex items-center gap-px", @class])}
    >
      <%!-- One shape and no second: the entry never goes anywhere. It opens
            the room if there is none and writes the room's card into the
            channel, and that card is the door. An anchor beside it was a
            second door that skipped the conversation — people walked into a
            conference the channel was never told about. --%>
      <%!-- The label is also where the state reaches a phone, which hides the
            words beside the glyph, and a screen reader there. --%>
      <.tool_button
        label={if @active, do: entry_text(true, @state), else: open_title(@identified)}
        named_by_content
        variant="flat"
        size="xs"
        class={["conversation-toolbar-button text-xs", active_text_class(@active, @state)]}
        phx-click={@on_open}
        disabled={!@identified}
        data-testid="group-call-open"
        data-channel={@channel}
        data-state={active_value(@active, Atom.to_string(@state))}
        data-participant-count={active_value(@active, @participant_count)}
        data-max-participants={active_value(@active, @max_participants)}
        data-started-at={active_value(@active, started_at_value(@started_at))}
      >
        <Icons.icon_toolbar_conference class="h-3.5 w-3.5 shrink-0" />
        <span class="conversation-toolbar-button__text">{entry_text(@active, @state)}</span>
        <span
          :if={@active}
          class={[
            "absolute bottom-0.5 right-0.5 h-1.5 w-1.5 border border-border",
            @state in [:active, :full] && "animate-pulse",
            state_dot_class(@state)
          ]}
          aria-hidden="true"
        />
      </.tool_button>

      <.popover
        :if={@active}
        label={dgettext("group_call", "Conference summary")}
        placement="above-end"
        trigger_class={
          tool_button_class(
            variant: "flat",
            size: "xs",
            class: "conversation-toolbar-button text-primary"
          )
        }
        trigger_testid="group-call-channel-popover-toggle"
        panel_testid="group-call-channel-popover"
        panel_attrs={["data-channel": @channel]}
        panel_class={EntryPopover.panel_class()}
        id={"group-call-popover-#{@channel}"}
        class="conversation-toolbar-entry"
      >
        <:trigger><Icons.icon_btn_info class="h-3.5 w-3.5" /></:trigger>
        <.entry_popover_header
          title={@channel}
          state_label={state_label(@state)}
          state_class={state_class(@state)}
        >
          <:icon><Icons.icon_protocol_conference_compact class="h-3.5 w-3.5 shrink-0" /></:icon>
          <:meta>
            <Icons.icon_clock class="h-3 w-3 shrink-0" />
            <span>{@duration}</span>
          </:meta>
        </.entry_popover_header>

        <div class="mt-2 grid grid-cols-2 gap-1 text-[11px]">
          <div class="border border-border bg-white px-1 py-px">
            <span class="font-bold">{dgettext("group_call", "Participants")}</span>
            <span class="float-right">{@participant_count}/{@max_participants || "?"}</span>
          </div>
          <div class="border border-border bg-white px-1 py-px">
            <span class="font-bold">{dgettext("group_call", "Speaker")}</span>
            <span class="float-right truncate max-w-[9ch]">{@speaker_name || "-"}</span>
          </div>
        </div>

        <div class="mt-2 border border-border bg-white p-1">
          <div class="mb-1 flex items-center gap-1 text-[10px] font-bold">
            <Icons.icon_status_user class="h-3 w-3" />
            <span>{dgettext("group_call", "In conference")}</span>
          </div>
          <div class="space-y-1">
            <div
              :for={participant <- @participants}
              class="flex min-w-0 items-center justify-between gap-1"
            >
              <span class="inline-flex min-w-0 items-center gap-1">
                <.nick_flag locale={Map.get(@nick_locales, participant.nickname)} />
                <span class="truncate">{participant.nickname}</span>
              </span>
              <span class="flex shrink-0 items-center gap-px text-muted-foreground">
                <Icons.icon_raise_hand :if={hand_raised?(participant)} class="h-3 w-3 text-warning" />
                <Icons.icon_microphone :if={media_enabled?(participant, :audio)} class="h-3 w-3" />
                <Icons.icon_camera :if={media_enabled?(participant, :video)} class="h-3 w-3" />
                <Icons.icon_screen_share :if={media_enabled?(participant, :screen)} class="h-3 w-3" />
              </span>
            </div>
            <div :if={@participants == []} class="text-muted-foreground">
              {dgettext("group_call", "Waiting for participants")}
            </div>
          </div>
        </div>
      </.popover>
    </div>
    """
  end

  attr :channel, :string, required: true
  attr :summary, :map, default: nil
  attr :testid, :string, default: nil
  attr :class, :any, default: nil

  @spec group_call_channel_glyph(map()) :: Phoenix.LiveView.Rendered.t()
  def group_call_channel_glyph(assigns) do
    assigns = assign_summary(assigns)

    ~H"""
    <span
      class={
        classes([
          "inline-flex h-4 shrink-0 items-center justify-center gap-[1px] text-success",
          @class
        ])
      }
      title={@title}
      data-testid={@testid}
      data-channel={@channel}
      data-state={Atom.to_string(@state)}
      data-participant-count={@participant_count}
    >
      <Icons.icon_protocol_conference_compact class="h-3.5 w-3.5" />
      <span :if={@participant_count > 0} class="text-[9px] font-bold leading-none">
        {@participant_count}
      </span>
    </span>
    """
  end

  defp assign_summary(assigns) do
    summary = normalize_summary(assigns[:summary], assigns.channel)
    participants = Enum.take(summary.participants, 6)
    participant_count = participant_count(summary)
    max_participants = max_participants(summary)
    state = state(summary, participant_count, max_participants)
    started_at = started_at(summary)
    duration = duration_label(started_at)
    speaker_name = speaker_name(summary)

    assigns
    |> assign(:room_token, Params.value(summary.room, :token))
    |> assign(:participants, participants)
    |> assign(:nick_locales, summary.nick_locales)
    |> assign(:participant_count, participant_count)
    |> assign(:max_participants, max_participants)
    |> assign(:state, state)
    |> assign(:started_at, started_at)
    |> assign(:duration, duration)
    |> assign(:speaker_name, speaker_name)
    |> assign(
      :title,
      title(assigns.channel, state, participant_count, max_participants, duration)
    )
  end

  defp normalize_summary(nil, channel) do
    %{
      status: nil,
      room: %{channel_name: channel, status: "open", max_participants: nil, metadata: %{}},
      participants: [],
      pending_participants: [],
      server_stats: %{},
      participant_quality: %{},
      nick_locales: %{}
    }
  end

  defp normalize_summary(summary, channel) when is_map(summary) do
    room = Params.value(summary, :room) || %{}

    %{
      status: Params.value(summary, :status),
      room: Map.put(room, :channel_name, Params.value(room, :channel_name) || channel),
      participants: normalize_participants(Params.value(summary, :participants)),
      pending_participants: normalize_participants(Params.value(summary, :pending_participants)),
      server_stats: Params.value(summary, :server_stats) || %{},
      participant_quality: Params.value(summary, :participant_quality) || %{},
      nick_locales: Params.value(summary, :nick_locales) || %{}
    }
  end

  defp normalize_participants(nil), do: []

  defp normalize_participants(participants) do
    participants
    |> Enum.map(fn participant ->
      %{
        id: Params.value(participant, :id),
        nickname: Params.value(participant, :nickname) || "?",
        status: Params.value(participant, :status),
        media_state: Params.value(participant, :media_state) || %{}
      }
    end)
    |> Enum.reject(&is_nil(&1.id))
  end

  # Who is in the call, from the summary's own list of them. A channel's
  # summary travels without the room's statistics, which then read as empty —
  # zeros that are no count at all; statistics are taken only once the room
  # has actually reported them.
  defp participant_count(summary) do
    room_stats = Params.value(summary.server_stats, :room) || %{}
    reported? = (Params.value(summary.server_stats, :updated_at_ms) || 0) > 0

    cond do
      summary.participants != [] ->
        length(summary.participants)

      reported? and is_integer(Params.value(room_stats, :participant_count)) ->
        Params.value(room_stats, :participant_count)

      true ->
        0
    end
  end

  defp max_participants(summary) do
    room_stats = Params.value(summary.server_stats, :room) || %{}
    Params.value(summary.room, :max_participants) || Params.value(room_stats, :max_participants)
  end

  defp state(summary, participant_count, max_participants) do
    status = Params.value(summary, :status) || Params.value(summary.room, :status)

    cond do
      Policy.locked?(summary.room) -> :locked
      status in [:error, "error", :failed, "failed"] -> :degraded
      status in [:reconnecting, "reconnecting", :disconnected, "disconnected"] -> :degraded
      status in [:closing, "closing"] -> :ending
      is_integer(max_participants) and participant_count >= max_participants -> :full
      true -> :active
    end
  end

  defp started_at(summary) do
    Params.value(summary.room, :activated_at) ||
      Params.value(summary.room, :opened_at) ||
      Params.value(summary.room, :inserted_at)
  end

  defp started_at_value(nil), do: nil
  defp started_at_value(%DateTime{} = value), do: DateTime.to_iso8601(value)
  defp started_at_value(value), do: to_string(value)

  defp duration_label(nil), do: dgettext("group_call", "0m")

  defp duration_label(%DateTime{} = started_at) do
    seconds =
      DateTime.utc_now()
      |> DateTime.diff(started_at, :second)
      |> max(0)

    minutes = div(seconds, 60)
    hours = div(minutes, 60)

    if hours > 0 do
      dgettext("group_call", "%{hours}h %{minutes}m", hours: hours, minutes: rem(minutes, 60))
    else
      dgettext("group_call", "%{minutes}m", minutes: minutes)
    end
  end

  defp duration_label(value) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, datetime, _offset} -> duration_label(datetime)
      _error -> dgettext("group_call", "0m")
    end
  end

  defp duration_label(_value), do: dgettext("group_call", "0m")

  defp speaker_name(summary) do
    quality = summary.participant_quality || %{}
    speaker_id = Params.value(quality, :active_speaker_participant_id)

    case Enum.find(summary.participants, &(to_string(&1.id) == to_string(speaker_id))) do
      nil -> nil
      participant -> participant.nickname
    end
  end

  defp media_enabled?(%{media_state: media}, key) when is_map(media) do
    case Params.value(media, key) do
      nil -> false
      value -> value == true
    end
  end

  defp media_enabled?(_participant, _key), do: false

  defp hand_raised?(%{media_state: media}) when is_map(media),
    do: Params.value(media, :hand_raised) == true

  defp hand_raised?(_participant), do: false

  defp open_title(true), do: dgettext("group_call", "Group Call")
  defp open_title(false), do: dgettext("group_call", "Identify with NickServ to use group calls")

  defp title(channel, state, participant_count, max_participants, duration) do
    dgettext(
      "group_call",
      "%{state} conference in %{channel}: %{count}/%{max} participants, %{duration}",
      state: state_label(state),
      channel: channel,
      count: participant_count,
      max: max_participants || "?",
      duration: duration
    )
  end

  defp state_label(:active), do: dgettext("group_call", "In progress")
  defp state_label(:full), do: dgettext("group_call", "Full")
  defp state_label(:locked), do: dgettext("group_call", "Locked")
  defp state_label(:degraded), do: dgettext("group_call", "Degraded")
  defp state_label(:ending), do: dgettext("group_call", "Ending")

  defp state_class(:active), do: "border-success text-success"
  defp state_class(:full), do: "border-warning text-warning"
  defp state_class(:locked), do: "border-warning text-warning"
  defp state_class(:degraded), do: "border-destructive text-destructive"
  defp state_class(:ending), do: "border-muted text-muted-foreground"

  # The words carry the state — "Group Call · Locked" — so it reads without
  # telling colours apart; the colour only repeats it.
  defp entry_text(false, _state), do: dgettext("group_call", "Group Call")

  defp entry_text(true, state),
    do: dgettext("group_call", "Group Call · %{state}", state: state_label(state))

  defp active_text_class(false, _state), do: nil
  defp active_text_class(true, state), do: state_text_class(state)

  defp state_text_class(:active), do: "text-success"
  defp state_text_class(:full), do: "text-warning"
  defp state_text_class(:locked), do: "text-warning"
  defp state_text_class(:degraded), do: "text-destructive"
  defp state_text_class(:ending), do: "text-muted-foreground"

  defp active_value(false, _value), do: nil
  defp active_value(true, value), do: value

  defp state_dot_class(:active), do: "bg-success"
  defp state_dot_class(:full), do: "bg-warning"
  defp state_dot_class(:locked), do: "bg-warning"
  defp state_dot_class(:degraded), do: "bg-destructive"
  defp state_dot_class(:ending), do: "bg-muted-foreground"
end
