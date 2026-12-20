Code.require_file("ci_impact.exs", __DIR__)

ExUnit.start()

defmodule CIImpactTest do
  use ExUnit.Case, async: true

  test "documentation-only changes select no technical checks" do
    plan = CIImpact.plan(["docs/plans/guardiao-ci-evolucao.md"])

    assert plan.checks == []
    assert plan.fallback == nil
    assert "docs" in plan.surfaces
  end

  test "global files fall back to the full guard" do
    plan = CIImpact.plan(["config/test.exs"])

    assert plan.fallback.level == :full
    assert plan.checks == CIImpact.full_checks()
    assert "full" in plan.surfaces
  end

  test "GitHub CI plan script changes fall back to the full guard" do
    plan = CIImpact.plan(["scripts/ci_github_plan.exs"])

    assert plan.fallback.level == :full
    assert plan.checks == CIImpact.full_checks()
  end

  test "umbrella boundary audit script changes fall back to the full guard" do
    plan = CIImpact.plan(["scripts/umbrella_boundary_audit.exs"])

    assert plan.fallback.level == :full
    assert plan.checks == CIImpact.full_checks()
  end

  test "Python tooling runs the Python tests, not the full guard" do
    plan =
      CIImpact.plan([
        "scripts/analytics_console.py",
        "scripts/analytics/ga.py",
        "scripts/seo/google.py",
        "mk/tooling.mk"
      ])

    assert plan.fallback == nil
    assert plan.checks == ["py_tests"]
    assert "script_tooling" in plan.surfaces
  end

  test "art generators and fixtures run the Python tests; the pixel-art tools also lint.css" do
    art =
      CIImpact.plan([
        "apps/retro_hex_chat_web/assets/art/cards/build_deck.py",
        "e2e/scripts/make_cake_fixture.py"
      ])

    assert art.fallback == nil
    assert art.checks == ["py_tests"]

    tools = CIImpact.plan(["virtual.space/tools/author_ui.py"])
    assert tools.fallback == nil
    assert "lint_css" in tools.checks
    assert "py_tests" in tools.checks
  end

  test "video director and capture tooling select no check; the catalog script its own" do
    video =
      CIImpact.plan([
        "e2e/director/ep01-overview.director.ts",
        "e2e/capture/dos.capture.ts",
        "e2e/scripts/batches.mjs"
      ])

    assert video.fallback == nil
    assert video.checks == []
    assert "e2e_tooling" in video.surfaces

    assert CIImpact.plan(["e2e/scripts/catalog.mjs"]).checks == ["e2e_catalog"]
  end

  test "pixel-art source selects lint.css" do
    plan =
      CIImpact.plan(["virtual.space/characters/creator/body/a.png", "virtual.space/ui/kit.json"])

    assert plan.fallback == nil
    assert plan.checks == ["lint_css"]
  end

  test "served images still fall back to the full guard: modules read them" do
    assert CIImpact.plan(["apps/retro_hex_chat_web/priv/static/images/dos/x.webp"]).fallback.level ==
             :full
  end

  test "the Makefile and the CI's own Python still fall back to the full guard" do
    for file <- ["Makefile", "scripts/ci_cache.py"] do
      assert CIImpact.plan([file]).fallback.level == :full, file
    end
  end

  test "domain source protects domain and web consumers" do
    plan = CIImpact.plan(["apps/retro_hex_chat/lib/retro_hex_chat/chat/message.ex"])

    assert "compile" in plan.checks
    assert "format" in plan.checks
    assert "credo" in plan.checks
    assert "test_domain" in plan.checks
    assert "test_web" in plan.checks
    assert "test_feature" in plan.checks
    assert plan.fallback == nil
  end

  test "source that calls gettext checks the .pot templates, never the catalogues" do
    file = "apps/retro_hex_chat_web/lib/retro_hex_chat_web/live/app/chat_live.ex"
    plan = CIImpact.plan([file], gettext?: fn ^file -> true end)

    assert "i18n_coverage" in plan.checks
    refute "i18n_catalog" in plan.checks
  end

  test "source without gettext leaves the i18n checks out" do
    plan =
      CIImpact.plan(["apps/retro_hex_chat/lib/retro_hex_chat/chat/message.ex"],
        gettext?: fn _file -> false end
      )

    refute "i18n_coverage" in plan.checks
    refute "i18n_catalog" in plan.checks
  end

  test "plain domain tests run the domain test check" do
    plan = CIImpact.plan(["apps/retro_hex_chat/test/retro_hex_chat/chat/message_test.exs"])

    assert plan.checks == ["format", "test_domain"]
  end

  test "web LiveView source runs web and feature tests" do
    plan = CIImpact.plan(["apps/retro_hex_chat_web/lib/retro_hex_chat_web/live/app/chat_live.ex"])

    assert "compile" in plan.checks
    assert "format" in plan.checks
    assert "credo" in plan.checks
    assert "test_web" in plan.checks
    assert "test_feature" in plan.checks
    assert "lint_css" in plan.checks
  end

  test "web feature tests run feature tests only plus formatting" do
    plan =
      CIImpact.plan([
        "apps/retro_hex_chat_web/test/retro_hex_chat_web/live/address_book_feature_test.exs"
      ])

    assert plan.checks == ["format", "test_feature"]
  end

  test "frontend hook changes run JS checks and focused E2E smokes" do
    plan =
      CIImpact.plan([
        "apps/retro_hex_chat_web/assets/js/hooks/ui/window_manager_hook.js"
      ])

    assert "lint_js" in plan.checks
    assert "js_tests" in plan.checks
    assert "e2e_smoke_chat" in plan.checks
    assert "e2e_smoke_dialogs" in plan.checks
    assert "e2e_smoke_mobile" in plan.checks
    refute "e2e" in plan.checks
  end

  test "any frontend JavaScript change runs the hooks contract, which reads every JS file" do
    # The contract rejects a dynamic import outside its approved sites and
    # mutable module scope in js/lib, not only rules about hooks.
    plan = CIImpact.plan(["apps/retro_hex_chat_web/assets/js/lib/games/hex_raid/index.js"])

    assert "lint_hooks" in plan.checks
  end

  test "critical chat CSS changes run CSS, bundle, and chat smoke checks" do
    plan =
      CIImpact.plan([
        "apps/retro_hex_chat_web/assets/css/retrohex/components/chat-formatting.css"
      ])

    # Order follows @check_order: lint_bundle is a stage-1 gate check, so it
    # sorts ahead of the stage-2 CSS lint.
    assert plan.checks == ["lint_bundle", "lint_css", "e2e_smoke_chat"]
  end

  test "dialog CSS changes run dialog smoke checks" do
    plan =
      CIImpact.plan([
        "apps/retro_hex_chat_web/assets/css/retrohex/dialogs/address-book.css"
      ])

    assert "lint_css" in plan.checks
    assert "lint_bundle" in plan.checks
    assert "e2e_smoke_dialogs" in plan.checks
  end

  test "frontend i18n changes run tooling and browser i18n smoke checks" do
    plan =
      CIImpact.plan([
        "apps/retro_hex_chat_web/assets/js/lib/i18n_catalogs/pt_BR.js"
      ])

    assert "lint_js" in plan.checks
    assert "js_tests" in plan.checks
    assert "py_tests" in plan.checks
    assert "i18n_quality" in plan.checks
    assert "e2e_smoke_i18n" in plan.checks
  end

  test "i18n catalog changes run i18n checks" do
    plan = CIImpact.plan(["apps/retro_hex_chat_web/priv/gettext/es/LC_MESSAGES/connect.po"])

    assert "py_tests" in plan.checks
    assert "i18n_quality" in plan.checks
  end

  test "unknown paths fall back to the full guard" do
    plan = CIImpact.plan(["unknown/tool.output"])

    assert plan.fallback.level == :full
    assert plan.checks == CIImpact.full_checks()
  end
end
