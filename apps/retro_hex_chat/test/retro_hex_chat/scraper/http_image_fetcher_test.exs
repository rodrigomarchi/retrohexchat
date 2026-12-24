defmodule RetroHexChat.Scraper.HTTPImageFetcherTest do
  @moduledoc """
  Image download guardrails for scraper thumbnails.
  """

  use ExUnit.Case, async: false

  alias RetroHexChat.Scraper.HTTPImageFetcher

  @moduletag :unit

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(:retro_hex_chat, :scraper_image_req_options, plug: {Req.Test, __MODULE__})

    on_exit(fn -> Application.delete_env(:retro_hex_chat, :scraper_image_req_options) end)
    :ok
  end

  test "accepts raster image bytes" do
    Req.Test.expect(__MODULE__, fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("image/png")
      |> Plug.Conn.resp(200, <<0x89, "PNG", 0x0D, 0x0A, 0x1A, 0x0A, "rest">>)
    end)

    assert {:ok, image} = HTTPImageFetcher.fetch("https://93.184.216.34/story.png")

    assert image.content_type == "image/png"
    assert image.final_url == "https://93.184.216.34/story.png"
    assert image.byte_size > 0
  end

  test "rejects non-raster image bodies" do
    Req.Test.expect(__MODULE__, fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("image/svg+xml")
      |> Plug.Conn.resp(200, "<svg></svg>")
    end)

    assert {:error, :unsupported_image_type} =
             HTTPImageFetcher.fetch("https://93.184.216.34/story.svg")
  end

  describe "a transport failure" do
    test "a timeout or a dropped connection is worth another attempt" do
      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :timeout))
      assert {:error, :fetch_failed} = HTTPImageFetcher.fetch("https://93.184.216.34/a.jpg")

      Req.Test.expect(__MODULE__, &Req.Test.transport_error(&1, :closed))
      assert {:error, :fetch_failed} = HTTPImageFetcher.fetch("https://93.184.216.34/a.jpg")
    end

    # cdn.republika.co.id served the certificate of its CDN, for another name:
    # every attempt failed the same way and each one counted as a job failure.
    test "a certificate for another name is not retried" do
      Req.Test.expect(__MODULE__, fn conn ->
        Req.Test.transport_error(
          conn,
          {:tls_alert, {:bad_certificate, ~c"TLS client: hostname_check_failed"}}
        )
      end)

      assert {:error, :connection_rejected} =
               HTTPImageFetcher.fetch("https://93.184.216.34/a.jpg")
    end
  end

  test "a host slower than the deadline is abandoned as a timeout" do
    Req.Test.expect(__MODULE__, fn conn ->
      Process.sleep(1_000)
      Plug.Conn.resp(conn, 200, "late")
    end)

    {elapsed_us, result} =
      :timer.tc(fn -> HTTPImageFetcher.fetch("https://93.184.216.34/a.jpg", deadline: 50) end)

    assert {:error, :fetch_failed} = result
    assert elapsed_us < 900_000
  end
end
