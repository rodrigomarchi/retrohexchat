defmodule RetroHexChat.Chat.Attachments.S3Storage do
  @moduledoc """
  S3-compatible implementation for chat attachment object storage.

  The server reads and writes the bucket at the configured endpoint; the
  addresses it signs for the browser use the public endpoint instead, when
  one is set (`:chat_uploads, :public_endpoint`), so a bucket reached
  privately by the server can still be reached by the reader.
  """

  @behaviour RetroHexChat.Chat.Attachments.Storage

  alias RetroHexChat.Net.ClientTelemetry

  @impl true
  def put_file(path, key, opts) do
    bucket = Keyword.fetch!(opts, :bucket)
    content_type = Keyword.get(opts, :content_type, "application/octet-stream")

    with {:ok, body} <- File.read(path),
         {:ok, _result} <-
           request(ExAws.S3.put_object(bucket, key, body, content_type: content_type)) do
      {:ok, %{bucket: bucket, key: key}}
    end
  end

  @impl true
  def delete_file(bucket, key, _opts) do
    bucket
    |> ExAws.S3.delete_object(key)
    |> request()
    |> case do
      {:ok, _result} -> :ok
      {:error, {:http_error, 404, _body}} -> :ok
      {:error, %{status_code: 404}} -> :ok
      {:error, reason} -> {:error, reason}
    end
  end

  @impl true
  def presigned_put_url(bucket, key, opts) do
    expires_in = Keyword.get(opts, :expires_in, 300)
    content_type = Keyword.get(opts, :content_type, "application/octet-stream")
    headers = [{"content-type", content_type}]

    ExAws.S3.presigned_url(browser_config(), :put, bucket, key,
      expires_in: expires_in,
      headers: headers
    )
    |> case do
      {:ok, url} -> {:ok, %{url: url, headers: encode_headers(headers), method: "PUT"}}
      {:error, reason} -> {:error, reason}
    end
  end

  @impl true
  def presigned_get_url(bucket, key, opts) do
    expires_in = Keyword.get(opts, :expires_in, 300)

    ExAws.S3.presigned_url(browser_config(), :get, bucket, key, expires_in: expires_in)
  end

  @doc "The S3 configuration the addresses signed for a browser are built from."
  @spec browser_config() :: map()
  def browser_config do
    case Application.get_env(:retro_hex_chat, :chat_uploads, [])[:public_endpoint] do
      %{scheme: _, host: _, port: _} = endpoint -> ExAws.Config.new(:s3, Map.to_list(endpoint))
      _none -> ExAws.Config.new(:s3)
    end
  end

  defp encode_headers(headers) do
    Enum.map(headers, fn {key, value} -> [key, value] end)
  end

  defp request(operation), do: ClientTelemetry.measure(:s3, fn -> ExAws.request(operation) end)
end
