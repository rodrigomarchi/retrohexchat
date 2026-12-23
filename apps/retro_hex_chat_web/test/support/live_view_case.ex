defmodule RetroHexChatWeb.LiveViewCase do
  @moduledoc """
  Test case template for LiveView tests that need database access
  and the full OTP tree running.
  """

  use ExUnit.CaseTemplate

  alias RetroHexChatWeb.App.BrowserIdCookie
  alias RetroHexChatWeb.App.TrustedDeviceCookie

  using do
    quote do
      @endpoint RetroHexChatWeb.Endpoint
      use RetroHexChatWeb, :verified_routes
      import Plug.Conn
      import Phoenix.ConnTest
      import Phoenix.LiveViewTest
      import RetroHexChatWeb.LiveViewCase
    end
  end

  setup tags do
    RetroHexChat.DataCase.setup_sandbox(tags)

    # Registered after the sandbox's own on_exit, so it runs first: a LiveView
    # still writes in `terminate/2` (DesktopLive records the session's end),
    # and it terminates on its own schedule once the test's client goes. The
    # sandbox's owner must outlive those writes, or they raise OwnershipError.
    test_pid = self()
    on_exit(fn -> await_views_of(test_pid) end)

    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end

  # A view's `terminate/2` queues for a database connection like everything
  # else, and in a loaded `make ci` partition that queue is seconds long. The
  # wait ends as soon as the view does; the ceiling only matters for one that
  # never ends, and that one is reported rather than left to fail as an
  # OwnershipError somewhere else.
  @view_exit_timeout 15_000

  # The processes a test started carry its pid in `$callers`.
  defp await_views_of(test_pid) do
    watched =
      for pid <- Process.list(),
          pid != self(),
          test_pid in callers(pid),
          do: {pid, Process.monitor(pid)}

    deadline = System.monotonic_time(:millisecond) + @view_exit_timeout
    Enum.each(watched, &await_down(&1, deadline))
  end

  defp callers(pid) do
    case Process.info(pid, :dictionary) do
      {:dictionary, dict} -> Keyword.get(dict, :"$callers", [])
      nil -> []
    end
  end

  defp await_down({pid, ref}, deadline) do
    timeout = max(deadline - System.monotonic_time(:millisecond), 0)

    receive do
      {:DOWN, ^ref, :process, _pid, _reason} -> :ok
    after
      timeout ->
        Process.demonitor(ref, [:flush])

        IO.warn(
          "#{inspect(pid)} was still running #{@view_exit_timeout}ms after its test ended; " <>
            "the sandbox owner stops now, so a database write it still makes will fail",
          []
        )
    end
  end

  @doc """
  Returns a short unique integer suitable for use in test nicknames.
  Capped at 5 digits to stay within the 16-char IRC nickname limit.
  """
  @spec uid() :: non_neg_integer()
  def uid, do: rem(System.unique_integer([:positive]), 100_000)

  @doc """
  Returns a connection with the chat session initialized for the given nickname.
  Use this instead of appending `?nickname=X` to the URL.
  """
  @spec chat_conn(Plug.Conn.t(), String.t(), keyword()) :: Plug.Conn.t()
  def chat_conn(conn, nickname, opts \\ []) do
    # Cookies, not session keys: the browser id is minted by a plug on the way
    # in, so a value planted in the session would simply be overwritten — which
    # is exactly what a real browser with no cookie gets.
    cookies =
      [
        {TrustedDeviceCookie.name(), Keyword.get(opts, :trusted_device_cookie)},
        {BrowserIdCookie.name(), Keyword.get(opts, :browser_id)}
      ]
      |> Enum.reject(fn {_name, value} -> is_nil(value) end)
      |> Enum.map_join("; ", fn {name, value} -> "#{name}=#{value}" end)

    conn =
      if cookies == "" do
        conn
      else
        Plug.Conn.put_req_header(conn, "cookie", cookies)
      end

    session = %{"chat_nickname" => nickname}

    session =
      if Keyword.get(opts, :pre_identified, false) do
        Map.put(session, "chat_pre_identified", true)
      else
        session
      end

    session =
      case Keyword.fetch(opts, :trusted_device_id) do
        {:ok, device_id} -> Map.put(session, "trusted_device_id", device_id)
        :error -> session
      end

    Phoenix.ConnTest.init_test_session(conn, session)
  end

  @doc """
  Submits a composer command and waits for it to be processed.

  The Composer bubbles commands to the LiveView via `send/2`, so the command
  runs AFTER `render_submit` returns; `render/1` is a synchronous call
  processed behind it in the mailbox — once it returns, the command completed.
  """
  @spec submit_command_sync(Phoenix.LiveViewTest.View.t(), String.t()) :: String.t()
  def submit_command_sync(view, command) do
    import Phoenix.LiveViewTest

    view
    |> element(~s([data-testid="chat-input-form"]))
    |> render_submit(%{"input" => command})

    render(view)
  end
end
