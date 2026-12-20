defmodule RetroHexChat.Accounts.NickLocalesTest do
  @moduledoc """
  The language each person uses the chat in, answered from whoever is connected
  first, then from the visitors' registry, then from the nickname's own row.
  """
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Accounts.GuestNames
  alias RetroHexChat.Accounts.NickLocales
  alias RetroHexChat.Bots.Queries, as: BotQueries
  alias RetroHexChat.Presence.Tracker
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.NickServ
  alias RetroHexChat.Services.RegisteredNick
  alias RetroHexChat.Topics

  setup do
    nickname = "Loc#{System.unique_integer([:positive])}"
    {:ok, _nick} = NickServ.register(nickname, "password123")
    %{nickname: nickname}
  end

  # Presence belongs to the process that holds the connection; this one stands
  # in for it until the test ends.
  defp connect(nickname, locale) do
    test = self()

    pid =
      spawn(fn ->
        Tracker.track_user(Topics.presence(), nickname, %{locale: locale})
        send(test, :tracked)

        receive do
          :stop -> :ok
        end
      end)

    assert_receive :tracked, 1_000
    on_exit(fn -> send(pid, :stop) end)
  end

  # The presence reads `fun` makes, as `{function, args}`. A process cannot
  # trace its own calls, so `fun` runs in one of its own, traced from here.
  defp presence_reads(fun) do
    test = self()
    :erlang.trace_pattern({Tracker, :meta, 2}, true, [:local])
    :erlang.trace_pattern({Tracker, :list, 1}, true, [:local])

    on_exit(fn ->
      :erlang.trace_pattern({Tracker, :meta, 2}, false, [:local])
      :erlang.trace_pattern({Tracker, :list, 1}, false, [:local])
    end)

    pid =
      spawn(fn ->
        receive do
          :go -> send(test, {:result, fun.()})
        end
      end)

    :erlang.trace(pid, true, [:call])
    send(pid, :go)
    assert_receive {:result, result}, 5_000

    reads =
      Stream.repeatedly(fn ->
        receive do
          {:trace, ^pid, :call, {Tracker, fun_name, args}} -> {fun_name, args}
        after
          0 -> nil
        end
      end)
      |> Enum.take_while(&(&1 != nil))

    {result, reads}
  end

  defp stored(nickname), do: Repo.get_by!(RegisteredNick, nickname: nickname).locale

  describe "remember/3" do
    test "stores the language on the row of somebody who proved the name", ctx do
      assert :ok = NickLocales.remember(ctx.nickname, "pt_BR", store: true)
      assert stored(ctx.nickname) == "pt_BR"
    end

    # Typing a registered name without its password must not repaint its
    # owner's flag for everybody reading their messages.
    test "leaves the row alone unless asked to store", ctx do
      assert :ok = NickLocales.remember(ctx.nickname, "ja")
      assert stored(ctx.nickname) == nil
    end

    test "tells every session when the language changed", ctx do
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.profiles())
      nickname = ctx.nickname

      :ok = NickLocales.remember(nickname, "de", store: true)
      assert_receive {:locale_changed, %{nickname: ^nickname, locale: "de"}}

      # The same language again is no news.
      :ok = NickLocales.remember(nickname, "de", store: true)
      refute_receive {:locale_changed, %{nickname: ^nickname}}, 50
    end

    # Every screen that opens says its language; only a change is news, or
    # each visit would message every connected screen.
    test "says nothing when the language is the one already known", ctx do
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.profiles())
      nickname = ctx.nickname

      :ok = NickLocales.remember(nickname, "fr", previous: "fr")
      refute_receive {:locale_changed, %{nickname: ^nickname}}, 50

      :ok = NickLocales.remember(nickname, "fr", previous: "en")
      assert_receive {:locale_changed, %{nickname: ^nickname, locale: "fr"}}

      :ok = NickLocales.remember(nickname, "fr", previous: nil)
      assert_receive {:locale_changed, %{nickname: ^nickname, locale: "fr"}}
    end

    test "refuses what is not a locale", ctx do
      assert {:error, :invalid_locale} = NickLocales.remember(ctx.nickname, "<b>", store: true)
      assert {:error, :invalid_locale} = NickLocales.remember(ctx.nickname, nil, store: true)
      assert stored(ctx.nickname) == nil
    end
  end

  describe "adopt/1" do
    # Identifying from inside the chat happens after the chat opened, and the
    # opening could not store a language for a name it had not seen proved.
    test "identifying keeps the language of the screen already open", ctx do
      connect(ctx.nickname, "ru")

      assert {:ok, _} = NickServ.identify(ctx.nickname, "password123")
      assert stored(ctx.nickname) == "ru"
    end

    test "has nothing to keep for somebody not connected", ctx do
      assert :ok = NickLocales.adopt(ctx.nickname)
      assert stored(ctx.nickname) == nil
    end
  end

  describe "for_nicks/1" do
    test "answers from the row for somebody who is not here", ctx do
      :ok = NickLocales.remember(ctx.nickname, "fr", store: true)

      assert NickLocales.for_nicks([ctx.nickname, "Nobody"]) == %{ctx.nickname => "fr"}
    end

    # The screen open right now outranks the language the row remembers.
    test "answers from presence for somebody connected, registered or not", ctx do
      :ok = NickLocales.remember(ctx.nickname, "fr", store: true)
      unregistered = "Anon#{System.unique_integer([:positive])}"
      connect(ctx.nickname, "es")
      connect(unregistered, "it")

      assert NickLocales.for_nicks([ctx.nickname, unregistered]) == %{
               ctx.nickname => "es",
               unregistered => "it"
             }
    end

    test "answers for a visitor from the guest registry" do
      test = self()

      pid =
        spawn(fn ->
          name = GuestNames.claim("browser-#{System.unique_integer([:positive])}")
          :ok = GuestNames.put_locale("pl")
          send(test, {:guest, name})

          receive do
            :stop -> :ok
          end
        end)

      assert_receive {:guest, guest}, 1_000
      on_exit(fn -> send(pid, :stop) end)

      assert NickLocales.for_nick(guest) == "pl"
    end

    # A guest name is the registry's to answer: presence would be asked once per
    # visitor for a name it can never hold, and a screen asks about every
    # visitor in the room each time one arrives.
    test "never asks presence about a visitor" do
      test = self()

      pid =
        spawn(fn ->
          name = GuestNames.claim("browser-#{System.unique_integer([:positive])}")
          :ok = GuestNames.put_locale("pl")
          send(test, {:guest, name})

          receive do
            :stop -> :ok
          end
        end)

      assert_receive {:guest, guest}, 1_000
      on_exit(fn -> send(pid, :stop) end)
      connect(guest, "es")

      assert NickLocales.for_nicks([guest]) == %{guest => "pl"}
    end

    # Each presence read is a call to the tracker; a batch is one read.
    test "asks presence once for a whole batch", ctx do
      others = for n <- 1..3, do: "Batch#{n}#{System.unique_integer([:positive])}"
      Enum.each(others, &connect(&1, "it"))

      {answer, reads} = presence_reads(fn -> NickLocales.for_nicks([ctx.nickname | others]) end)

      assert Map.take(answer, others) == Map.new(others, &{&1, "it"})
      assert reads == [{:list, [Topics.presence()]}]
    end

    test "takes what the caller already read from presence", ctx do
      answer = NickLocales.for_nicks([ctx.nickname], live: %{ctx.nickname => "ko"})

      assert answer == %{ctx.nickname => "ko"}
    end

    test "keys the answer by the spelling it was asked with", ctx do
      :ok = NickLocales.remember(ctx.nickname, "nl", store: true)
      upper = String.upcase(ctx.nickname)

      assert NickLocales.for_nicks([upper]) == %{upper => "nl"}
    end

    # Nobody registers a bot's name; its row says what it speaks.
    test "answers for a bot from its row" do
      {:ok, bot} =
        BotQueries.create_bot(%{
          name: "LocBot#{System.unique_integer([:positive])}" |> String.slice(0, 16),
          nickname: "LocBot#{rem(System.unique_integer([:positive]), 10_000)}",
          created_by: "Admin",
          locale: "ja"
        })

      silent = "Quiet#{rem(System.unique_integer([:positive]), 10_000)}"

      assert NickLocales.for_nicks([bot.nickname, silent]) == %{bot.nickname => "ja"}

      upper = String.upcase(bot.nickname)
      assert NickLocales.for_nicks([upper]) == %{upper => "ja"}
    end

    test "says nothing when asked about nobody" do
      assert NickLocales.for_nicks([]) == %{}
      assert NickLocales.for_nick(nil) == nil
    end
  end
end
