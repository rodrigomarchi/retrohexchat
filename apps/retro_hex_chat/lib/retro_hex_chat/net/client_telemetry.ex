defmodule RetroHexChat.Net.ClientTelemetry do
  @moduledoc """
  Times every HTTP request the server makes to somebody else's service and
  reports it as `[:retro_hex_chat, :http_client, :request, :stop]`.

  Two things are said about a request, and nothing more: which of the server's
  clients made it (`:client`, a closed set named here) and how it ended
  (`:outcome`, a status class or the kind of failure). The address is never
  part of it: the scraper follows whatever links people paste, so a host or URL
  would turn one metric into an unbounded number of them.
  """

  @event [:retro_hex_chat, :http_client, :request, :stop]

  @clients [:rss, :scraper_page, :scraper_image, :radio, :index_now, :push, :s3]

  @type client :: :rss | :scraper_page | :scraper_image | :radio | :index_now | :push | :s3

  @doc "The clients a request can be reported under."
  @spec clients() :: [client()]
  def clients, do: @clients

  @doc "The event every measured request emits."
  @spec event() :: [atom()]
  def event, do: @event

  @doc """
  Runs `fun`, the request, and reports how long it took and how it ended.
  The result comes back untouched; an exception is reported and re-raised.
  """
  @spec measure(client(), (-> result)) :: result when result: term()
  def measure(client, fun) when client in @clients and is_function(fun, 0) do
    started_at = System.monotonic_time()

    try do
      result = fun.()
      emit(client, started_at, outcome(result))
      result
    rescue
      exception ->
        emit(client, started_at, "exception")
        reraise exception, __STACKTRACE__
    end
  end

  defp emit(client, started_at, outcome) do
    :telemetry.execute(
      @event,
      %{duration: System.monotonic_time() - started_at},
      %{client: client, outcome: outcome}
    )
  end

  defp outcome({:ok, %Req.Response{status: status}}), do: status_class(status)
  defp outcome({:ok, %Req.Response{status: status}, _url}), do: status_class(status)
  defp outcome({:ok, %{status_code: status}}), do: status_class(status)
  defp outcome({:error, {:http_error, status, _body}}), do: status_class(status)
  defp outcome({:error, %{status_code: status}}), do: status_class(status)
  defp outcome({:error, {:blocked, _reason}}), do: "blocked"
  defp outcome({:error, :too_many_redirects}), do: "redirect"
  defp outcome({:error, :redirect_without_location}), do: "redirect"
  defp outcome({:error, {:transport, error}}), do: outcome({:error, error})
  defp outcome({:error, %Req.TransportError{reason: :timeout}}), do: "timeout"
  defp outcome(_failure), do: "transport"

  defp status_class(status) when status in 200..299, do: "2xx"
  defp status_class(status) when status in 300..399, do: "3xx"
  defp status_class(status) when status in 400..499, do: "4xx"
  defp status_class(status) when status in 500..599, do: "5xx"
  defp status_class(_status), do: "other"
end
