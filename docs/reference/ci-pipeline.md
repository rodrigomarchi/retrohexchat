# CI pipeline, validation gates and browser E2E

Read when a check fails, when tuning partitions, when adding a check, or when you
need the browser-E2E workflow. The *rule* — `make ci` is the gate for a change,
`make ci.full` the deploy's — lives in `AGENTS.md`; this file is the mechanics
behind it.

The source of truth is `scripts/ci.exs`, `scripts/ci_impact.exs` and
`scripts/ci_test_selection.exs`. If this file and those disagree, the scripts win
and this file is the defect.

---

## The gate

**ALWAYS use `make ci`** to validate a change. It is `elixir scripts/ci.exs
--changed --base origin/main`, in three steps:

1. **The diff.** Committed since `origin/main`, staged, unstaged, untracked and
   deleted files.
2. **The checks** (`scripts/ci_impact.exs`): each changed file adds the checks it
   needs. A file no rule knows, or one everything depends on (the Makefile,
   `mix.exs`, `mix.lock`, `config/`, `test/support/`, `test_helper.exs`,
   migrations, the CI scripts), runs the full list. Browser smokes join only with
   `BROWSER=1`, since the full run never opens a browser either. Python tooling
   — any `scripts/**.py` outside the CI's own, and `mk/tooling.mk` — runs only
   the Python tests, so a report target belongs in `mk/tooling.mk`, never in the
   Makefile, whose every edit runs everything. Pixel-art source under
   `virtual.space/` runs `lint.css`, which rebuilds and compares what it feeds;
   the video director, the capture runs and the e2e scripts run nothing, since
   no CI step executes them. Served images under `priv/static` still run
   everything: modules read them. When `EXPLAIN=1` still says
   `Fallback: full` for a diff with no Elixir in it, give the file a rule here
   rather than paying for the full run.
3. **The tests** (`scripts/ci_test_selection.exs`), after compile, from the xref
   graph and the router: a test runs when it changed, is named after a changed
   file, names a module the change reaches by walking back through callers, or
   visits a route such a module serves. The walk stops at hubs — files with many
   callers, modules most tests name (`Channels.Server`, `NickServ`) and routes most
   tests visit (`/`) — which count only when the change is in them or next to
   them. A removed source file, or a template no module embeds, runs every test.

`make ci EXPLAIN=1` prints steps 1–2 without running anything; the run prints
the test list. `elixir scripts/ci.exs --changed --files a.ex,b.ex` plans for
those paths instead of the diff.

**`make ci.full`** (`elixir scripts/ci.exs`) runs every check in `@full_checks`
(`scripts/ci_impact.exs`) and the whole suite; `make deploy` runs it before
shipping. Measured against the last 400 commits, the selection kept 91% of the
test files those commits changed alongside their source, for a median of a
quarter of the suite's time — the rest is what `ci.full` exists to catch.

**NEVER** run checks individually or via manual parallel Bash calls — use the script.
If any check fails, the task is NOT complete.

## Pipeline (staged parallel execution)

```
Stage 1 (parallel):
  ├─ compile
  ├─ JS lint
  ├─ JS tests
  ├─ CI impact tests
  ├─ CI partition profile plan
  ├─ i18n tooling tests
  ├─ i18n quality
  ├─ LiveView hook contract
  ├─ Frontend bundle budget
  └─ E2E catalog sync

Stage 2 (parallel, after compile):
  ├─ format
  ├─ credo
  ├─ CSS lint
  ├─ i18n catalog coverage
  ├─ i18n catalog ready
  ├─ tests (mix test, partitioned)
  └─ feature tests (mix test --only liveview_feature, partitioned)

Stage 3 (isolated):
  └─ dialyzer
```

**Performance:** `make ci.full` measured `2m05s`–`2m09s` with a warm Dialyzer
PLT and an unchanged character creator; `make ci` took 26s–46s for one changed
source file, depending on how much of the suite reaches it. Nearly all of the
suite's time is in `async: false` LiveView modules, which run one at a time
within a partition, so the partition count is what bounds a full run: eight and
six fill a 14-core machine. A loaded machine also stretches how long a message
takes to arrive, which is why both test helpers set `assert_receive_timeout` to
a second — an arriving message is still matched at once. `make ci.serial` runs
the same checks with one partition per suite and takes roughly twice as long.

The normal ExUnit suite and LiveView feature suite are partitioned by default:
`CI_TEST_PARTITIONS=8`, `CI_FEATURE_PARTITIONS=6`, and
`CI_TEST_DB_POOL_SIZE=6`. Use `make ci.serial` only to diagnose
partition-specific issues. Partition/profile tooling writes reports under
`tmp/ci-partition-profile/`.
The two Python i18n checks need no third-party packages, so they run anywhere.
The third, catalog coverage, is `mix gettext.extract --check-up-to-date` and so
runs after compile: it fails when a translatable string exists in the code and
in no template, which is how sixty of them once came to render in English in
every locale.

The fourth, **catalog ready** (`make i18n.catalog.check`), asks the other half
of the question: not whether the `.pot` matches the code, but whether the
catalogues built from it are actually translated — no missing entry, no empty
one, no fuzzy leftover, no dropped placeholder, no English wearing another
locale's name. It sat red on `main` while coverage stayed green, which is how a
wave leaves drift for the next person to trip over. It is in the gate now, so
drift fails the commit that creates it.

Its first step is the one the other two could not do: every `msgid` in a `.pot`
exists in every `.po`. An entry that was never merged into a catalogue is not
empty — it does not exist — so both older checks passed while 65 strings
rendered in English in all thirteen locales.

## Options

- `make ci` — what the diff reaches (the gate for a change); `CI_BASE=ref`,
  `EXPLAIN=1`, `BROWSER=1`
- `make ci.full` — every check and the whole suite (what `make deploy` runs)
- `make ci.quick` — every check but dialyzer (iteration only)
- `make ci.serial` — diagnose partition-specific failures
- `make ci.partition-profile` — measure partition-count tradeoffs
- `elixir scripts/ci.exs --only compile,credo` — run specific checks only

**Coverage remains explicit:** `make ci` does not run coverage. Use
`make test.cover` or `make test.cover.all` when coverage is the requested signal,
then still finish with `make ci`.

## Cached checks

A check that is a pure function of files is skipped when none of them changed
since it last passed: `scripts/ci_cache.py NAME --input PATH... -- COMMAND`
hashes every file under each input, the command and the Python toolchain, and
keeps the digest of the last pass in `tmp/ci-cache/`. `space.creator.check`
uses it — rebuilding every character sheet to compare took five minutes of a
seven-minute run. `CI_CACHE=0` runs it regardless. Declare every file the check
reads, outputs included: an undeclared input is a pass that is never re-earned.

## Frontend bundle budget

`make lint.bundle` (`assets/scripts/bundle_budget.cjs`) is a stage-1 gate check.
It bundles `js/app.js` with esbuild and fails when an output exceeds its budget.

A budget is a **regression detector, not a description of today's size**. Each
number is roughly the current size plus 10% headroom, so an ordinary change passes
and a step-change has to be argued for:

| Output | Budget |
|---|---|
| `app.js` (raw / gzip) | 470kb / 130kb |
| locale chunk | 20kb |
| feature hook chunk | 50kb |
| any other async chunk | 85kb |

Two chunks carry a **named override** in `CHUNK_OVERRIDES`, because raising the
generic feature budget to fit them would let the next new hook ship at 100kb
unnoticed:

| Chunk | Budget | Why |
|---|---|---|
| `space_canvas_hook` | 120kb | isometric renderer: tile/sprite pipeline, collision, camera, animation clock |
| `group_call_webrtc_hook` | 85kb | SFU client: transport, simulcast, device management, layout engine |

**Adding an override requires a reason in the code**, not just a bigger number.
A budget raised without a rationale is a rubber stamp — it still goes green, and
it stops telling you anything. If a chunk outgrows its override, the honest moves
are to split it, lazy-load more of it, or write down why it legitimately grew.

### There is one app entry, and the measurement says keep it that way

Every surface that is not the chat — `/call/:token`, `/space/:slug`,
`/p2p/:token`, `/play/:game` — loads `app.js`. Whether they should get an
entry of their own was left open while they were being built, and answered by
measuring it, on 2026-08-31, from esbuild's metafile:

| Part of `app.js` | Raw bytes | Share |
|---|---|---|
| `phoenix_live_view` | 227_247 | 49.2% |
| everything the satellites also use (window manager, ui, connection, i18n, hooks) | 162_257 | 35.1% |
| **chat-only (`lib/chat` + `hooks/chat`)** | **65_852** | **14.3%** |
| — total | 461_837 | (451.0 kb raw / 103.7 kb gzip as built) |

So a `surface.js` entry would save a satellite **at most 14%** of the entry, and
only for somebody who lands on a satellite address without ever having loaded
the chat. For the common path it *costs*: these addresses are reached from the
chat's own "open in a tab", where `app.js` is already in cache and a second entry
is a fresh ~396 KB download.

**Decision: do not split.** Half the entry is LiveSocket, which every screen needs
and which is one cached URL for all of them. Revisit only if the chat-only share
grows past roughly a third — and measure again rather than assuming, because that
share is the whole argument.

**Hosted CI:** GitHub Actions is still `workflow_dispatch` while credits are
constrained. The workflow runs `Impact Plan` first, executes conditional jobs from
the same impact matrix as `make ci`, and reports through the single stable
`CI Report` job for branch protection.

---

## Browser E2E (Playwright)

**Browser E2E is NOT part of `make ci`** — it is local only, by
design. The "feature tests" worker is `mix test --only liveview_feature`, not
Playwright. `make ci BROWSER=1` adds the focused browser smokes for critical UI
surfaces, but those smokes are still local feedback, not the completion gate.

For critical UI diffs, prefer named smokes:

```bash
make e2e.smoke SURFACE=connect  # surfaces: connect, chat, dialogs, i18n, calls, mobile
make e2e.changed
make e2e.shard SHARD=1/2
```

After touching anything under `e2e/`, run that spec yourself:

```bash
MIX_ENV=e2e PGPORT=5433 mix assets.build   # skipping this serves stale CSS/JS
cd e2e && npx playwright test tests/<file>.spec.ts
```

Target a single file — never run the whole Playwright suite in one command.

### Sweeping the whole suite, in batches

A release still needs the browser exercised end to end. That happens batch by
batch, not in one run:

```bash
make e2e.prepare                  # wipe retro_hex_chat_e2e, rebuild assets — once
make e2e.batches                  # the twelve feature batches and their sections
make e2e.batch BATCH=channels     # one batch
make e2e.sweep                    # all twelve in order, each on a fresh database, e2e/.sweep/<batch>.log each
```

The batches are derived from the `@section` headers by `e2e/scripts/batches.mjs`
(`--check` proves every spec lands in exactly one), so a batch names a feature
where a `--shard` names a number.

Two things `make e2e.prepare` handles that nothing else does. It **kills
`E2E_PORT`** — `playwright.config.ts` sets `reuseExistingServer: true`, so a
stale `mix phx.server` silently validates old code, and it holds the connections
that would make `ecto.drop` fail. And it **drops the database**: nothing else in
this repo ever does, so it otherwise accumulates indefinitely, which is how
assertions come to pass on rows an earlier run left behind.

### The catalog is generated from the specs

Each `e2e/tests/*.spec.ts` documents its own flows in an `@flow` header, grouped
by `@section`. `e2e/TEST_CATALOG.md` is an index built from those headers, and
**E2E catalog sync** in stage 1 fails when the two disagree.

```bash
make e2e.catalog          # regenerate the index after editing a spec header
make e2e.catalog.check    # what CI runs
```

Add or change a flow in the spec, never in the catalog. A spec with no `@flow`
header is listed in the catalog as a gap — that list exists because specs were
running with no documentation at all while the catalog called itself the single
source of truth.

### Screenshots

**Never write a throwaway spec to capture one.** Visual evidence is
an opt-in step *inside* the real spec, via the `shot()` helper
(`e2e/helpers/screenshots.ts`). It is inert unless `E2E_SHOTS` is set, so a spec
carrying evidence points behaves exactly like one that does not on a normal run.

```bash
make e2e.shots FILE=tests/<file>.spec.ts   # → e2e/screenshots/<spec>/<test>/
```

Add `await shot(page, "state-name")` — or a `Locator` to frame one window — at
the moments worth seeing. A disposable spec deleted after the picture is a tool
thrown away; the same call left in the suite is evidence anyone can regenerate.

---

## Deploy

**ALWAYS use `make deploy`** (or `elixir scripts/deploy_all.exs`) to deploy unless
`make ci.full` just passed on the exact revision being deployed. The standard target
runs the full CI pipeline (`make ci.full`) first, then deploys to production.
NEVER use `make deploy-production` directly — it skips CI validation.

```
Phase 1: CI Validation (make ci.full — partitioned, ~2m)
    ↓ (only if all checks pass)
Phase 2: Deploy
    └─ production — scp + ssh deploy.sh
    ↓ (only if every target succeeded)
Phase 3: Rollout
    └─ wait until /version answers the new release 10 times in a row
    ↓ (only once confirmed)
Announce
    └─ ask Google to read the sitemap again (only where GOOGLE_SERVICE_ACCOUNT_FILE is set)
```

`deploy.sh` ends when the release is written; DeployEx swaps it in seconds and the
new nodes take traffic about a minute later, while haproxy still sends some
requests to the old one. So "deployed" means production answers
`https://retrohexchat.app/version` with the version `deploy.sh` printed
(`<mix-vsn>-<short-sha>`), ten times in a row — any other answer restarts the
count. Not confirmed within 5 minutes (`--rollout-timeout` seconds) is a failed
deploy: exit 1, nothing announced. The sitemap submission runs on the deploying
machine, never on the server, and a failure there is only a warning.

**Options:**
- `make deploy` — CI + deploy production (standard)
- `make deploy.skip-ci` — deploy production without CI (use only if CI was just run on this revision)
- `make deploy REF=some-tag` — deploy a specific git ref (default: main)

### A schema drop ships one deploy behind the code that stops using it

`scripts/deploy.sh` writes `"pre_commands": ["eval RetroHexChat.Release.migrate"]`,
so migrations run **before the new release starts** — while the *previous* release
is still serving. Ecto selects every field a schema declares, so a migration that
drops a column shipped alongside the edit removing that field runs against a
release that still asks for it, and every read of that table fails for the length
of the restart.

Split it in two: deploy the code that no longer declares the field, then deploy
the migration. Adding a column has no such constraint — the old release simply
ignores it.

---

## Umbrella boundaries

Do not extract a new umbrella app from intuition alone.
Run `make umbrella.boundary-audit`, inspect co-change frequency plus `mix xref`
cycles, and record a short decision/RFC before any extraction.
