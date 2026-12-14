defmodule RetroHexChat.Chat.Attachments.S3StorageTest do
  @moduledoc """
  The addresses the browser is handed are signed for the bucket's public
  address when the server reaches it at another one.
  """
  use ExUnit.Case, async: false

  alias RetroHexChat.Chat.Attachments.S3Storage

  setup do
    uploads = Application.get_env(:retro_hex_chat, :chat_uploads)
    on_exit(fn -> Application.put_env(:retro_hex_chat, :chat_uploads, uploads) end)
    %{uploads: uploads}
  end

  test "with no public endpoint, the browser gets the server's own address", %{uploads: uploads} do
    Application.put_env(
      :retro_hex_chat,
      :chat_uploads,
      Keyword.put(uploads, :public_endpoint, nil)
    )

    assert {:ok, url} = S3Storage.presigned_get_url("bucket", "a/b.png", [])
    assert URI.parse(url).host == ExAws.Config.new(:s3).host
  end

  test "with a public endpoint, the browser gets that one, for reading and writing", %{
    uploads: uploads
  } do
    endpoint = %{scheme: "https://", host: "chat.example.com", port: 443}

    Application.put_env(
      :retro_hex_chat,
      :chat_uploads,
      Keyword.put(uploads, :public_endpoint, endpoint)
    )

    assert {:ok, get} = S3Storage.presigned_get_url("bucket", "a/b.png", [])

    assert %URI{scheme: "https", host: "chat.example.com", path: "/bucket/a/b.png"} =
             URI.parse(get)

    assert {:ok, %{url: put, method: "PUT"}} =
             S3Storage.presigned_put_url("bucket", "a/b.png", content_type: "image/png")

    assert URI.parse(put).host == "chat.example.com"
  end
end
