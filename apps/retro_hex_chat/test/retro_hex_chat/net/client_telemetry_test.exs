defmodule RetroHexChat.Net.ClientTelemetryTest do
  use ExUnit.Case, async: false

  @moduletag :unit

  alias RetroHexChat.Net.ClientTelemetry

  @event [:retro_hex_chat, :http_client, :request, :stop]

  setup do
    ref = :telemetry_test.attach_event_handlers(self(), [@event])
    on_exit(fn -> :telemetry.detach(ref) end)
    :ok
  end

  defp outcome_of(result) do
    assert ClientTelemetry.measure(:rss, fn -> result end) == result
    assert_receive {@event, _ref, %{duration: duration}, %{client: :rss, outcome: outcome}}
    assert is_integer(duration) and duration >= 0
    outcome
  end

  test "names a Req response by its status class" do
    assert outcome_of({:ok, %Req.Response{status: 200}}) == "2xx"
    assert outcome_of({:ok, %Req.Response{status: 304}}) == "3xx"
    assert outcome_of({:ok, %Req.Response{status: 404}}) == "4xx"
    assert outcome_of({:ok, %Req.Response{status: 503}}) == "5xx"
  end

  test "names a guarded fetch by the status of the response it settled on" do
    assert outcome_of({:ok, %Req.Response{status: 200}, "https://example.com/feed"}) == "2xx"
  end

  test "names an S3 answer by its status, success or refusal" do
    assert outcome_of({:ok, %{status_code: 204}}) == "2xx"
    assert outcome_of({:error, {:http_error, 403, %{}}}) == "4xx"
  end

  test "tells a timeout apart from any other transport failure" do
    assert outcome_of({:error, %Req.TransportError{reason: :timeout}}) == "timeout"
    assert outcome_of({:error, {:transport, %Req.TransportError{reason: :timeout}}}) == "timeout"

    assert outcome_of({:error, {:transport, %Req.TransportError{reason: :econnrefused}}}) ==
             "transport"

    assert outcome_of({:error, :anything_else}) == "transport"
  end

  test "names a request the guard refused and a redirect that went nowhere" do
    assert outcome_of({:error, {:blocked, "private address"}}) == "blocked"
    assert outcome_of({:error, :too_many_redirects}) == "redirect"
    assert outcome_of({:error, :redirect_without_location}) == "redirect"
  end

  test "reports a request that raised, then lets the exception through" do
    assert_raise RuntimeError, fn ->
      ClientTelemetry.measure(:push, fn -> raise "boom" end)
    end

    assert_receive {@event, _ref, _measurements, %{client: :push, outcome: "exception"}}
  end

  test "accepts only the clients it names, so the label stays a closed set" do
    assert :s3 in ClientTelemetry.clients()

    # Built at run time: a literal would be refused by the compiler first.
    address = String.to_atom("https://example.com")

    assert_raise FunctionClauseError, fn ->
      ClientTelemetry.measure(address, fn -> :ok end)
    end
  end
end
