defmodule RetroHexChat.Net.HTTPRetry do
  @moduledoc """
  Shared retry policy for server-side HTTP work scheduled through Oban.
  """

  @type reason :: atom() | {:http_status, pos_integer()} | term()

  # Transport failures that say nothing about the next attempt: the host was
  # slow, busy or briefly unreachable. Anything else the transport reports — a
  # certificate for another name, a refused handshake, a malformed exchange —
  # fails the same way every time.
  @transient_transport_reasons [
    :timeout,
    :closed,
    :econnrefused,
    :econnreset,
    :ehostunreach,
    :enetunreach,
    :etimedout
  ]

  @spec retryable?(reason()) :: boolean()
  def retryable?({:http_status, status}) when status in [408, 425, 429], do: true
  def retryable?({:http_status, status}) when status in 500..599, do: true
  def retryable?(:fetch_failed), do: true
  def retryable?(:server_error), do: true
  def retryable?(:timeout), do: true

  def retryable?(%Req.TransportError{reason: reason}),
    do: reason in @transient_transport_reasons

  def retryable?(_reason), do: false
end
