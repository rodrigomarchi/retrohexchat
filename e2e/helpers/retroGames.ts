import {
  APIRequestContext,
  Browser,
  BrowserContext,
  expect,
  Locator,
  Page,
} from "@playwright/test";
import { closeUsers, newSignedInUser, TestUser } from "./chatUsers";
import { shot } from "./screenshots";
import { waitForView } from "./liveView";
import { enterViaCard, followCard } from "./surfaceEntry";

/**
 * A Retro Game played to its end with nobody at the keyboard: each seat's keys
 * pressed by the game's own computer player, the matches every game's spec
 * proves the same way — one against the computer, one between two people in
 * the game's channel.
 */

/**
 * Every game this context opens has its seat played by the game's own computer
 * player, through the seat's keys (`games/core/autopilot.js`, e2e server only).
 * Set before any game loads.
 */
export async function autopilot(
  ctx: BrowserContext,
  difficulty: "easy" | "normal" | "hard" = "hard",
  seed?: number,
): Promise<void> {
  await ctx.addInitScript(
    ({ level, deal }) => {
      (window as unknown as { __rhcAutopilot: object }).__rhcAutopilot = {
        difficulty: level,
        ...(deal ? { seed: deal } : {}),
      };
    },
    { level: difficulty, deal: seed },
  );
}

/**
 * How far the match on `game` has gone, as its seat's autopilot last saw it
 * (`reportSeen`): its round and the rounds each side has won, or null before
 * the match's first step.
 */
export async function matchSeen(
  game: Page,
): Promise<{ round: number; roundWins1: number; roundWins2: number } | null> {
  return game.evaluate(() => {
    const seen = (
      window as unknown as {
        __rhcAutopilot?: {
          seen?: { round: number; roundWins1: number; roundWins2: number };
        };
      }
    ).__rhcAutopilot?.seen;
    return seen
      ? {
          round: seen.round,
          roundWins1: seen.roundWins1,
          roundWins2: seen.roundWins2,
        }
      : null;
  });
}

/**
 * How a Hex Skiing descent stands, as the seat's autopilot last saw it: how
 * far down the leading skier is, where the avalanche's front is on the
 * screen (above it while negative; the skiers sit at 380), and the phase.
 */
export async function slopeSeen(
  game: Page,
): Promise<{ distance: number; avalancheY: number; phase: number } | null> {
  return game.evaluate(() => {
    const seen = (
      window as unknown as {
        __rhcAutopilot?: {
          seen?: {
            p1: { distance: number };
            p2: { distance: number };
            avalancheY: number;
            scrollY: number;
            phase: number;
          };
        };
      }
    ).__rhcAutopilot?.seen;
    return seen?.p1
      ? {
          distance: Math.max(seen.p1.distance, seen.p2.distance),
          avalancheY: seen.avalancheY - seen.scrollY,
          phase: seen.phase,
        }
      : null;
  });
}

/**
 * How a Sudoku stands, as its autopilot last saw it: the phase, and how many
 * of the 81 squares show a digit.
 */
export async function sudokuSeen(
  game: Page,
): Promise<{ phase: number; filled: number } | null> {
  return game.evaluate(() => {
    const seen = (
      window as unknown as {
        __rhcAutopilot?: {
          seen?: { phase: number; board: { values: number[] } | null };
        };
      }
    ).__rhcAutopilot?.seen;
    if (!seen?.board) return null;
    return {
      phase: seen.phase,
      filled: seen.board.values.filter(Boolean).length,
    };
  });
}

/**
 * How a Hex Blocks match stands, as its autopilot last saw it: the phase,
 * the rows cleared, whether it was won and the clock, in ticks.
 */
export async function blocksSeen(game: Page): Promise<{
  phase: number;
  lines: number;
  won: boolean;
  ticks: number;
} | null> {
  return game.evaluate(() => {
    const seen = (
      window as unknown as {
        __rhcAutopilot?: {
          seen?: {
            phase: number;
            lines: number;
            won: boolean;
            clock: { ticks: number };
          };
        };
      }
    ).__rhcAutopilot?.seen;
    if (!seen || typeof seen.lines !== "number") return null;
    return {
      phase: seen.phase,
      lines: seen.lines,
      won: seen.won,
      ticks: seen.clock.ticks,
    };
  });
}

/**
 * How a card table stands, as its autopilot last saw it: the phase, the
 * score, whether it was won, and the table itself as text — the same text a
 * moment later means nothing moved.
 */
export async function cardTableSeen(game: Page): Promise<{
  phase: number;
  score: number;
  won: boolean;
  table: string;
} | null> {
  return game.evaluate(() => {
    const seen = (
      window as unknown as {
        __rhcAutopilot?: {
          seen?: { phase: number; score: number; won: boolean; table: object };
        };
      }
    ).__rhcAutopilot?.seen;
    if (!seen?.table) return null;
    const { geometry: _geometry, ...table } = seen.table as {
      geometry?: unknown;
    };
    return {
      phase: seen.phase,
      score: seen.score,
      won: seen.won,
      table: JSON.stringify(table),
    };
  });
}

/**
 * How a Hex Jungle expedition stands, as the explorer's autopilot last saw
 * it: the screen (its byte: bits 3–5 say what its ground holds), the floor,
 * where the explorer is, the treasures found (and the record of those taken, a
 * bit each), the score and the phase.
 */
export async function jungleSeen(game: Page): Promise<{
  screen: number;
  underground: boolean;
  x: number;
  y: number;
  climbing: boolean;
  onVine: boolean;
  treasures: number;
  taken: number;
  score: number;
  phase: number;
} | null> {
  return game.evaluate(() => {
    const seen = (
      window as unknown as {
        __rhcAutopilot?: {
          seen?: {
            screen: number;
            taken: number;
            underground: boolean;
            treasures: number;
            score: number;
            phase: number;
            player: {
              x: number;
              y: number;
              climbing: boolean;
              onVine: boolean;
            };
          };
        };
      }
    ).__rhcAutopilot?.seen;
    return seen?.player
      ? {
          screen: seen.screen,
          underground: seen.underground,
          x: seen.player.x,
          y: seen.player.y,
          climbing: seen.player.climbing,
          onVine: seen.player.onVine,
          treasures: seen.treasures,
          taken: seen.taken,
          score: seen.score,
          phase: seen.phase,
        }
      : null;
  });
}

/**
 * How a Hex Frost round stands, as the seat's autopilot last saw it: each
 * igloo's pieces, whether either is complete, the temperature, the phase,
 * and whether a finished igloo's builder is back on the shore.
 */
export async function iceSeen(game: Page): Promise<{
  pieces1: number;
  pieces2: number;
  complete: boolean;
  homeward: boolean;
  temperature: number;
  phase: number;
} | null> {
  return game.evaluate(() => {
    const seen = (
      window as unknown as {
        __rhcAutopilot?: {
          seen?: {
            p1: { iglooPieces: number; iglooComplete: boolean; row: number };
            p2: { iglooPieces: number; iglooComplete: boolean; row: number };
            temperature: number;
            phase: number;
          };
        };
      }
    ).__rhcAutopilot?.seen;
    return seen?.p1
      ? {
          pieces1: seen.p1.iglooPieces,
          pieces2: seen.p2.iglooPieces,
          complete: seen.p1.iglooComplete || seen.p2.iglooComplete,
          homeward: [seen.p1, seen.p2].some(
            (p) => p.iglooComplete && p.row === -1,
          ),
          temperature: seen.temperature,
          phase: seen.phase,
        }
      : null;
  });
}

/**
 * The side a score names the winner: the higher, or — even scores being a
 * co-op pair's — 0, a board they cleared together.
 */
export function winnerOf(score: { p1: number; p2: number }): 0 | 1 | 2 {
  if (score.p1 === score.p2) return 0;
  return score.p1 > score.p2 ? 1 : 2;
}

/**
 * The game's channel set up the way the provisioning script sets it up —
 * registered, founded by `founder`, with Scoreboard announcing in it — by a
 * match of `founder`'s against the computer in the ledger. A founder who is
 * not a player of the match under test: a player is news in the room once
 * every few minutes, and a match of theirs just before keeps the next one out.
 */
export async function provisionGameChannel(
  request: APIRequestContext,
  gameId: string,
  founder: string,
  score: { p1: number; p2: number } = { p1: 420, p2: 510 },
): Promise<void> {
  const response = await request.post("/api/e2e/game-results", {
    data: {
      game_id: gameId,
      duration_seconds: 95,
      p1: founder,
      payload: { score, winner: winnerOf(score) },
      difficulty: "normal",
    },
  });
  expect(response.ok(), await response.text()).toBeTruthy();
}

/** The game's home, at its address (`/games/hex-pong`). */
export async function openHome(user: TestUser, slug: string): Promise<void> {
  await user.page.goto(`/games/${slug}`);
  await expect(user.page.getByTestId("game-home")).toBeVisible();
  await waitForView(user.page);
}

/** A way's Against the computer, from the home: the game in a tab of its own. */
export async function playFromHome(user: TestUser, way: string): Promise<Page> {
  await user.page.bringToFront();
  await user.page
    .getByTestId(`game-way-${way}`)
    .getByTestId("game-play")
    .click();
  const [game] = await Promise.all([
    user.ctx.waitForEvent("page"),
    user.page.getByTestId("open-tab-confirm-open").click(),
  ]);
  await game.waitForLoadState("domcontentloaded");
  await expect(game).toHaveURL(new RegExp(`/play/${way}$`));
  return game;
}

/**
 * Play vs AI on a game's stage, the seat's AI at the keys: the match runs to
 * its end and the result comes up in the menu.
 */
export async function playToTheResult(
  game: Page,
  name: string,
  timeout: number,
): Promise<void> {
  const menu = game.getByTestId("game-stage-menu");
  await game.getByTestId("retro-game-start-ai").click();
  await expect(menu).toBeHidden();
  await game.waitForTimeout(8_000);
  await shot(game, `${name}-playing`);
  const result = game.getByTestId("retro-game-result");
  await expect(result).toBeVisible({ timeout });
  await expect(result.getByTestId("retro-game-verdict")).toBeVisible();
  await shot(game, `${name}-result`);
}

/**
 * A match being played, found where the game's people already are: on the
 * game's line under its channel's topic, and opened in a tab of its own to
 * watch. The watch page, once the host's frames reach it.
 */
export async function watchFromTheChannel(
  user: TestUser,
  slug: string,
  token: string,
): Promise<Page> {
  await user.page.goto(`/c/${slug}`);
  await user.chat.waitUntilConnected();
  const live = user.page
    .getByTestId("game-channel-bar")
    .locator(`[data-testid="live-match-link"][data-token="${token}"]`);
  await expect(live).toBeVisible({ timeout: 15_000 });
  await live.click();
  const [watch] = await Promise.all([
    user.ctx.waitForEvent("page"),
    user.page.getByTestId("open-tab-confirm-open").click(),
  ]);
  await expect(watch).toHaveURL(new RegExp(`/watch/${token}$`));
  const canvas = watch.getByTestId("watch-canvas");
  await expect
    .poll(async () => Number(await canvas.getAttribute("data-frames")), {
      timeout: 30_000,
    })
    .toBeGreaterThan(0);
  return watch;
}

/**
 * Find a partner — on a way's row of the game's home, or on the game's line
 * under its channel's topic (`from: "channel"`) — puts a seat's card in the
 * game's channel; a friend already there takes the seat with Join, both are
 * ready, the match runs while somebody with no seat watches it, and Scoreboard
 * says the result in the channel with both names on its card. With
 * `watchFrom: "channel"` the watcher is the channel's regular, who finds the
 * match under the topic, and the host's menu over the match says so.
 * Returns the two players' nicknames.
 */
export async function matchInTheChannel(
  browser: Browser,
  game: {
    id: string;
    name: string;
    slug: string;
    way: string;
    /** A plausible score of this game, for the match that sets the channel up. */
    score?: { p1: number; p2: number };
  },
  name: string,
  timeout: number,
  from: "home" | "channel" = "home",
  options: { watchFrom?: "address" | "channel" } = {},
): Promise<{ host: string; guest: string }> {
  // Nicknames are 16 characters at most: five of the name, a role, six random.
  const nick = name.slice(0, 5);
  const host = await newSignedInUser(browser, `${nick}host`);
  const guest = await newSignedInUser(browser, `${nick}guest`);
  const regular = await newSignedInUser(browser, `${nick}reg`);
  const watcherCtx = await browser.newContext();
  try {
    await autopilot(host.ctx);
    await autopilot(guest.ctx);
    await provisionGameChannel(
      regular.page.request,
      game.id,
      regular.nick,
      game.score,
    );

    // The friend is in the channel already, where the card will land.
    await guest.page.goto(`/c/${game.slug}`);
    await guest.chat.waitUntilConnected();
    await expect(guest.page.getByTestId("game-channel-bar")).toBeVisible();

    // Find a partner takes the host to the channel, card and all.
    if (from === "home") {
      await openHome(host, game.slug);
      await host.page
        .getByTestId(`game-way-${game.way}`)
        .getByTestId("game-lfg")
        .click();
    } else {
      await host.page.goto(`/c/${game.slug}`);
      await host.chat.waitUntilConnected();
      await host.page
        .getByTestId("game-channel-bar")
        .getByTestId("game-channel-lfg")
        .click();
    }
    const seat = host.chat.messageRowByText(
      `${host.nick} is looking for a partner in ${game.name}`,
    );
    await expect(seat).toBeVisible({ timeout: 15_000 });
    await expect(host.page).toHaveURL(new RegExp(`/c/${game.slug}`));
    await shot(host.page, `${name}-seat-card`);

    const address = (await seat
      .getByTestId("share-message-enter")
      .getAttribute("href")) as string;
    // The host waits in the room their card opened; the friend's Join takes
    // the one seat left.
    const hostRoom = await followCard(host.page, host.ctx, address);
    await expect(hostRoom.getByTestId("p2p-room-game")).toBeVisible();
    const guestRoom = await enterViaCard(guest.page, guest.ctx);
    await expect(guestRoom.getByTestId("p2p-room-game")).toBeVisible();
    const token = new URL(hostRoom.url()).pathname.split("/").pop();

    await hostRoom.getByTestId("p2p-room-ready").click();
    await guestRoom.getByTestId("p2p-room-ready").click();
    await expect(hostRoom.getByTestId("p2p-room-start")).toBeEnabled({
      timeout: 30_000,
    });
    await hostRoom.getByTestId("p2p-room-start").click();
    for (const room of [hostRoom, guestRoom]) {
      await expect(
        room.locator(`#lobby-game-canvas[data-game-id="${game.way}"] canvas`),
      ).toBeVisible({ timeout: 30_000 });
    }

    // Somebody with no seat watches it live.
    let watcher: Page;
    if (options.watchFrom === "channel") {
      watcher = await watchFromTheChannel(regular, game.slug, token as string);
      // The players are told, in the menu over their match.
      await hostRoom.getByTestId("game-stage-menu-key").click();
      await expect(hostRoom.getByTestId("lobby-game-watchers")).toContainText(
        "1 watching",
        { timeout: 15_000 },
      );
      await shot(hostRoom, `${name}-host-sees-the-watcher`);
      await hostRoom.getByTestId("lobby-game-resume").click();
      await expect(hostRoom.getByTestId("lobby-game-watchers")).toBeHidden();
    } else {
      watcher = await watcherCtx.newPage();
      await watcher.goto(`/watch/${token}`);
      const canvas = watcher.getByTestId("watch-canvas");
      await expect
        .poll(async () => Number(await canvas.getAttribute("data-frames")), {
          timeout: 30_000,
        })
        .toBeGreaterThan(0);
    }
    await hostRoom.waitForTimeout(8_000);
    await shot(hostRoom, `${name}-versus-host`);
    await shot(guestRoom, `${name}-versus-guest`);
    await shot(watcher, `${name}-versus-watched`);

    // Both seats play it out; the room's bot says how it went.
    const card = guest.page
      .locator('[data-testid^="game-result-card-"]')
      .filter({ hasText: host.nick })
      .last();
    await expect(card).toBeVisible({ timeout });
    await expect(card).toContainText(guest.nick);
    await shot(guest.page, `${name}-result-in-channel`);
    return { host: host.nick, guest: guest.nick };
  } finally {
    await watcherCtx.close();
    await closeUsers([host, guest, regular]);
  }
}

/** A match made with Find a partner, under way: both rooms and its token. */
export type SeatedMatch = {
  host: TestUser;
  guest: TestUser;
  hostRoom: Page;
  guestRoom: Page;
  token: string;
};

/**
 * Find a partner on a way's row of the game's home puts `host`'s seat in the
 * game's channel; `guest`, already there, takes it with Join; both ready and
 * the host starts. Returns the match once both screens show it.
 */
export async function startSeatMatch(
  host: TestUser,
  guest: TestUser,
  game: { slug: string; way: string; name: string },
): Promise<SeatedMatch> {
  await openHome(host, game.slug);
  await host.page
    .getByTestId(`game-way-${game.way}`)
    .getByTestId("game-lfg")
    .click();
  // The newest seat: the host may have offered one before.
  const seat = host.chat.messageRows
    .filter({
      hasText: `${host.nick} is looking for a partner in ${game.name}`,
    })
    .last();
  await expect(seat).toBeVisible({ timeout: 15_000 });
  const address = (await seat
    .getByTestId("share-message-enter")
    .getAttribute("href")) as string;
  const hostRoom = await followCard(host.page, host.ctx, address);
  await expect(guest.page.locator(`[href="${address}"]`).last()).toBeVisible({
    timeout: 15_000,
  });
  const guestRoom = await enterViaCard(guest.page, guest.ctx);
  const token = new URL(hostRoom.url()).pathname.split("/").pop() as string;

  await hostRoom.getByTestId("p2p-room-ready").click();
  await guestRoom.getByTestId("p2p-room-ready").click();
  await expect(hostRoom.getByTestId("p2p-room-start")).toBeEnabled({
    timeout: 30_000,
  });
  await hostRoom.getByTestId("p2p-room-start").click();
  for (const room of [hostRoom, guestRoom]) {
    await expect(
      room.locator(`#lobby-game-canvas[data-game-id="${game.way}"] canvas`),
    ).toBeVisible({ timeout: 30_000 });
  }
  return { host, guest, hostRoom, guestRoom, token };
}

/**
 * A match under way played to its end on both screens, then its session ended
 * and its rooms closed. Returns who won.
 */
export async function finishSeatMatch(
  match: SeatedMatch,
  name: string,
  timeout = 6 * 60_000,
): Promise<{ winner: TestUser; loser: TestUser }> {
  const { host, guest, hostRoom, guestRoom } = match;
  for (const room of [hostRoom, guestRoom]) {
    await expect(room.getByTestId("lobby-game-result")).toBeVisible({
      timeout,
    });
  }
  const hostWon =
    (await hostRoom.getByTestId("lobby-game-outcome").textContent())?.trim() ===
    "You win!";
  await shot(hostRoom, `${name}-result`);
  await hostRoom.getByTestId("p2p-console-end-session").click();
  await hostRoom.getByTestId("p2p-confirm-dialog-confirm").click();
  await hostRoom.close();
  await guestRoom.close();
  return hostWon
    ? { winner: host, loser: guest }
    : { winner: guest, loser: host };
}

/**
 * Find a partner on a way's row of the game's home puts `host`'s seat in the
 * game's channel; `guest`, already there, takes it with Join; both ready,
 * the host starts, and the match is played to its end, then its session
 * ended and its rooms closed. Returns who won.
 */
export async function seatMatch(
  host: TestUser,
  guest: TestUser,
  game: { slug: string; way: string; name: string },
  name: string,
  timeout = 6 * 60_000,
): Promise<{ winner: TestUser; loser: TestUser }> {
  const match = await startSeatMatch(host, guest, game);
  await match.hostRoom.waitForTimeout(8_000);
  await shot(match.hostRoom, `${name}-host`);
  return finishSeatMatch(match, name, timeout);
}

/**
 * On a phone held upright the pad stands in a strip of its own under the
 * game: nothing of the game's picture is behind it.
 */
export async function expectPadUnderGame(
  canvas: Locator,
  pad: Locator,
): Promise<void> {
  const [game, keys] = [await canvas.boundingBox(), await pad.boundingBox()];
  if (!game || !keys) throw new Error("the game or its pad has no box");
  expect(game.y + game.height).toBeLessThanOrEqual(keys.y + 0.5);
}
