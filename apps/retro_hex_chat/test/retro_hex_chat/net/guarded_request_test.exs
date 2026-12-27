defmodule RetroHexChat.Net.GuardedRequestTest do
  use ExUnit.Case, async: false

  @moduletag :unit

  alias RetroHexChat.Net.GuardedRequest

  @overrides :guarded_request_test_req_options
  @public "https://93.184.216.34"

  setup {Req.Test, :verify_on_exit!}

  setup do
    Application.put_env(:retro_hex_chat, @overrides, plug: {Req.Test, __MODULE__})
    on_exit(fn -> Application.delete_env(:retro_hex_chat, @overrides) end)
    :ok
  end

  defp get(url, opts \\ []) do
    GuardedRequest.get(
      url,
      Keyword.merge(
        [client: :rss, max_body_size: 1_000, deadline_ms: 5_000, overrides: @overrides],
        opts
      )
    )
  end

  defp redirect(conn, location) do
    conn |> Plug.Conn.put_resp_header("location", location) |> Plug.Conn.resp(302, "")
  end

  test "returns a non-redirect response with the address it came from" do
    Req.Test.expect(__MODULE__, &Plug.Conn.resp(&1, 404, "missing"))

    assert {:ok, %{status: 404, body: "missing"}, "#{@public}/a"} = get("#{@public}/a")
  end

  test "follows a relative redirect and reports the final address" do
    Req.Test.expect(__MODULE__, &redirect(&1, "/b"))
    Req.Test.expect(__MODULE__, &Plug.Conn.resp(&1, 200, "ok"))

    assert {:ok, %{status: 200, body: "ok"}, "#{@public}/b"} = get("#{@public}/a")
  end

  test "reports the whole fetch once, redirects included, under its client" do
    event = [:retro_hex_chat, :http_client, :request, :stop]
    ref = :telemetry_test.attach_event_handlers(self(), [event])
    on_exit(fn -> :telemetry.detach(ref) end)

    Req.Test.expect(__MODULE__, &redirect(&1, "/b"))
    Req.Test.expect(__MODULE__, &Plug.Conn.resp(&1, 200, "ok"))

    assert {:ok, _response, _url} = get("#{@public}/a", client: :scraper_page)

    assert_receive {^event, ^ref, _measurements, %{client: :scraper_page, outcome: "2xx"}}
    refute_receive {^event, ^ref, _measurements, _metadata}
  end

  test "refuses a fetch that does not say which client is asking" do
    assert_raise KeyError, fn ->
      GuardedRequest.get("#{@public}/a",
        max_body_size: 1_000,
        deadline_ms: 5_000,
        overrides: @overrides
      )
    end
  end

  test "refuses a fetch with no deadline" do
    assert_raise KeyError, fn ->
      GuardedRequest.get("#{@public}/a",
        client: :rss,
        max_body_size: 1_000,
        overrides: @overrides
      )
    end
  end

  # Stubs, not expectations: on a busy machine a short deadline can pass before
  # the fetch reaches the plug at all, and it is still a timeout.
  describe "the deadline" do
    test "abandons a fetch that outlasts it, as a transport timeout" do
      Req.Test.stub(__MODULE__, fn conn ->
        Process.sleep(1_000)
        Plug.Conn.resp(conn, 200, "late")
      end)

      {elapsed_us, result} = :timer.tc(fn -> get("#{@public}/slow", deadline_ms: 50) end)

      assert {:error, {:transport, %Req.TransportError{reason: :timeout}}} = result
      assert elapsed_us < 900_000
    end

    test "covers the redirects too, not each hop on its own" do
      Req.Test.stub(__MODULE__, fn conn ->
        Process.sleep(60)

        if conn.request_path == "/a",
          do: redirect(conn, "/b"),
          else: Plug.Conn.resp(conn, 200, "ok")
      end)

      assert {:error, {:transport, %Req.TransportError{reason: :timeout}}} =
               get("#{@public}/a", deadline_ms: 100)
    end

    test "raises in the caller what the fetch raised" do
      Req.Test.expect(__MODULE__, fn _conn -> raise ArgumentError, "broken plug" end)

      assert_raise ArgumentError, "broken plug", fn -> get("#{@public}/a") end
    end
  end

  test "checks every redirect target again" do
    Req.Test.expect(__MODULE__, &redirect(&1, "http://127.0.0.1/admin"))

    assert {:error, {:blocked, _reason}} = get("#{@public}/a")
  end

  test "stops after max_redirects" do
    Req.Test.expect(__MODULE__, 2, &redirect(&1, "/again"))

    assert {:error, :too_many_redirects} = get("#{@public}/a", max_redirects: 1)
  end

  test "a redirect without a location is an error" do
    Req.Test.expect(__MODULE__, &Plug.Conn.resp(&1, 301, ""))

    assert {:error, :redirect_without_location} = get("#{@public}/a")
  end

  test "reads the body only up to the cap" do
    Req.Test.expect(__MODULE__, &Plug.Conn.resp(&1, 200, String.duplicate("x", 5_000)))

    assert {:ok, %{body: body}, _url} = get("#{@public}/big", max_body_size: 100)
    assert byte_size(body) == 100
  end

  describe "an address written with characters a request line cannot carry" do
    # A publisher's feed spelled this image's name with a combining accent
    # (i + U+0301): the server stores that exact sequence, so it is encoded
    # byte for byte and never normalised.
    @accented "/foto-jornalística 1.jpg"

    test "sends them percent-encoded, byte for byte" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.request_path == "/foto-jornali%CC%81stica%201.jpg"
        Plug.Conn.resp(conn, 200, "img")
      end)

      assert {:ok, %{status: 200}, url} = get(@public <> @accented)
      assert url == "#{@public}/foto-jornali%CC%81stica%201.jpg"
    end

    test "leaves an address already encoded as it is" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.request_path == "/a%20b/%C3%A9.jpg"
        assert conn.query_string == "w=360&q=90"
        Plug.Conn.resp(conn, 200, "img")
      end)

      assert {:ok, %{status: 200}, _url} = get("#{@public}/a%20b/%C3%A9.jpg?w=360&q=90")
    end

    # A feed's broken markup put the rest of an article into an image address:
    # the HTTP client refused the request target before it was ever sent.
    test "encodes ASCII a request target may not carry" do
      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.request_path == "/a.mp4"
        assert conn.query_string == "_=1%22%3E%3C/p%3E%7Cx%7B%7D"
        Plug.Conn.resp(conn, 404, "")
      end)

      assert {:ok, %{status: 404}, _url} = get(~s(#{@public}/a.mp4?_=1"></p>|x{}))
    end

    test "encodes a redirect's location the same way" do
      Req.Test.expect(__MODULE__, &redirect(&1, "/é.jpg"))

      Req.Test.expect(__MODULE__, fn conn ->
        assert conn.request_path == "/%C3%A9.jpg"
        Plug.Conn.resp(conn, 200, "img")
      end)

      assert {:ok, %{status: 200}, _url} = get("#{@public}/a")
    end
  end

  test "refuses an address the guard rejects before any request" do
    assert {:error, {:blocked, _reason}} = get("http://localhost/")
  end

  describe "first_header/2" do
    test "reads Req's lower-case keys and a hand-built map's own spelling" do
      assert GuardedRequest.first_header(%{"etag" => ["v1", "v2"]}, "ETag") == "v1"
      assert GuardedRequest.first_header(%{"ETag" => "v1"}, "ETag") == "v1"
      assert GuardedRequest.first_header(%{}, "etag") == nil
    end
  end

  describe "redirect_url/2" do
    test "resolves a location against the current address" do
      assert GuardedRequest.redirect_url("https://a.example/x/y", " ../z ") ==
               "https://a.example/z"

      assert GuardedRequest.redirect_url("https://a.example/", nil) == nil
    end
  end
end
