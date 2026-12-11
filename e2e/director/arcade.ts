import { BrowserContext, expect, Locator, Page } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { pastRatingCard } from "../helpers/wolfensteinTitle";
import { inTavern, introShowing } from "../helpers/drascula";
import { inPlay } from "../helpers/dreamweb";
import { inPlay as fotaqInPlay } from "../helpers/fotaq";
import { inCell } from "../helpers/lure";
import { inPlay as soltysInPlay, yardSettled } from "../helpers/soltys";
import { pictureBox } from "../helpers/scummvmPicture";
import { startArcadeMirror } from "./arcade-mirror";

/**
 * The arcade on film: the Arcade window, and DOOM running in its own tab.
 *
 * The game is served by the public static host, not the app, so filming it
 * needs the internet. `/play/arcade/<game>` only redirects there, dropping any
 * query string; the engine reads its arguments from the query, so a scene
 * that starts in play sends the tab straight to the first map.
 */
const ARCADE = "https://static.retrohexchat.app/arcade";

// The camera's browser reaches the static host through this machine's mirror
// (arcade-mirror.ts): up before any scene opens a game. A failure to start
// surfaces where a scene awaits it (warmDoom).
startArcadeMirror().catch(() => {});

/**
 * A game on the DOOM engine, as the director drives it: its catalogue id, the
 * keys from its title into a game of the player's own (empty when it starts
 * on a map by itself, as FreeDM does), the engine arguments that skip the
 * menus straight to the first map, and a rehearsed walk from that map's start.
 */
/**
 * One step of a game's rehearsed play: a key held for `ms`, or, for a
 * point-and-click game, a click ("click" left, "rclick" right) at a point of
 * the picture given as fractions of its width and height, then `after` ms.
 */
export type RouteStep =
  | [key: string, ms: number]
  | [kind: "click" | "rclick", x: number, y: number, after: number];

export type DoomEngineGame = {
  id: string;
  /**
   * The page under the arcade's address, when it is not `<id>/index.html`:
   * ScummVM's one page takes the game in its address.
   */
  page?: string;
  /** The Arcade's shelf the game sits on, when it is not the shooters'. */
  category?: "fps" | "adventure";
  /**
   * A data file the engine fetches only once it runs (ScummVM's SKY.DSK):
   * the game is ready, and warmed, when the page has it whole.
   */
  dataFile?: string;
  /**
   * The shape of the picture the engine draws centred in its canvas, black
   * bars round it (ScummVM's 4:3): click points are fractions of the picture.
   */
  pictureAspect?: number;
  /**
   * How long the first scene takes to hand over control after the menus,
   * when the engine prints nothing to wait for (Beneath a Steel Sky).
   */
  sceneMs?: number;
  menu: string[];
  warp: string;
  route: RouteStep[];
  /** The walk on the touch pad, when a thumb's touch turns further than the key does. */
  padRoute?: RouteStep[];
  /**
   * The walk from where the menus lead, when that is not the map `warp` opens
   * (LibreQuake's New Game starts in its skill hall, not a level).
   */
  titleRoute?: RouteStep[];
  /**
   * The title comes after a rating card that Esc only skips (Wolfenstein 3D):
   * wait for the card to go before the menu keys (`pastRatingCard`).
   */
  ratingCard?: boolean;
  /**
   * What the engine prints once a new game is on its map (ECWolf: "MAP01"),
   * when keys pressed before then are lost to a fade ("Get Psyched!").
   */
  levelLog?: string;
  /** The pause between menu keys, when its menus fade in slower than DOOM's. */
  menuGapMs?: number;
  /**
   * Where the cold open's walk breaks for its first two sentences, when equal
   * thirds by step would not fit them (steps of very different lengths).
   */
  coldOpenSplit?: [number, number];
  /**
   * The cold open's walk, when it is not `route` (Wolfenstein 3D: gunfire
   * wakes guards that would end the shot before its last sentence).
   */
  coldOpenRoute?: RouteStep[];
  /** Where the desktop scene's walk breaks between its two sentences, likewise. */
  desktopSplit?: number;
  /**
   * True once the introduction is on screen and takes its skip key, read from
   * the picture: before it, a key is lost (Drascula, while ScummVM starts it).
   */
  introShowing?: (tab: Page) => Promise<boolean>;
  /**
   * The answer to the question a skip key may ask once play has begun,
   * pressed a moment after each one: Lure's Esc in its cell asks "Are you
   * sure (y/n)?", which N (the pad's No) answers.
   */
  /**
   * Whether the skip key still has something to skip, when it would also
   * cut what play opens with: Soltys's Esc closes the line its yard opens on,
   * so it is pressed only until the panel shows.
   */
  skipWhile?: (tab: Page) => Promise<boolean>;
  /** How long to keep pressing the skip key before giving up (six presses' worth by default). */
  skipForMs?: number;
  skipAnswer?: { key: string; pad: string };
  /**
   * True once play has begun, read from the picture: the first menu key is
   * then pressed again until it has (Drascula's introduction drops an Esc
   * that lands on some of its screens).
   */
  playing?: (tab: Page) => Promise<boolean>;
  /**
   * How long to watch for play after each skip key before pressing it again:
   * long when a key that lands in play would do something (Drascula's quit
   * prompt), short when play ignores it (Dreamweb).
   */
  skipEveryMs?: number;
};

/** Waits until the introduction is on screen, and a moment into it. */
async function untilIntroShowing(tab: Page, game: DoomEngineGame) {
  await expect
    .poll(() => game.introShowing!(tab), { timeout: 60_000, intervals: [300] })
    .toBe(true);
  await tab.waitForTimeout(1000);
}

/**
 * Presses the key that skips the introduction until the picture says play
 * has begun, waiting long enough after each press for the first room to fade
 * in: a press too soon after a skip that worked would land in play.
 */
async function skipUntilPlaying(
  tab: Page,
  game: DoomEngineGame,
  press: () => Promise<void>,
) {
  // Six presses, or as many as fit in `skipForMs` when a game's opening is
  // long and its skips quick (Soltys: credits, a film, then the yard).
  const deadline =
    Date.now() + (game.skipForMs ?? 6 * (game.skipEveryMs ?? 9000));
  while (Date.now() < deadline) {
    if (!game.skipWhile || (await game.skipWhile(tab))) await press();
    const until = Date.now() + (game.skipEveryMs ?? 9000);
    while (Date.now() < until) {
      if (await game.playing!(tab)) return;
      await tab.waitForTimeout(400);
    }
  }
  throw new Error(`${game.id} never reached play`);
}

/**
 * Resolves once a new game is on its map and takes keys: arm it before the
 * menu keys, await it after. A game without `levelLog` resolves at once.
 */
export function levelStarts(tab: Page, game: DoomEngineGame): Promise<void> {
  if (!game.levelLog) {
    return game.sceneMs ? tab.waitForTimeout(game.sceneMs) : Promise.resolve();
  }
  const log = game.levelLog;
  return tab
    .waitForEvent("console", {
      predicate: (m) => m.text().includes(log),
      timeout: 60_000,
    })
    .then(() => tab.waitForTimeout(1200));
}

/** The game as Play opens it: the title screen, then its menus. */
export const titleUrl = (game: DoomEngineGame) =>
  `${ARCADE}/${game.page ?? `${game.id}/index.html`}`;

/** The game sent straight to its first map, for a scene that starts in play. */
const warpUrl = (game: DoomEngineGame) =>
  `${titleUrl(game)}${game.warp ? `?${game.warp}` : ""}`;

/** The window of the Arcade's First-Person Shooters folder, where DOOM is. */
export function shootersFolder(page: Page, game?: DoomEngineGame) {
  return page.getByTestId(
    `desktop-launcher-window-arcade-${game?.category ?? "fps"}`,
  );
}

/**
 * Double-clicks the desktop's Arcade icon and opens its First-Person
 * Shooters folder, whose cards the DOOM-engine games are among.
 */
export async function openArcade(
  page: Page,
  chat: ChatPage,
  game: DoomEngineGame = DOOM_GAME,
) {
  await chat.openArcadeFolder();
  await chat.openCategoryOf(chat.arcadeFolderWindow, `arcade-game-${game.id}`);
  await expect(shootersFolder(page, game)).toBeVisible();
}

/** Picks the game's card in the open folder, so the Arcade opens on its sheet. */
export async function previewGame(page: Page, game: DoomEngineGame) {
  await shootersFolder(page, game)
    .getByTestId(`arcade-game-${game.id}`)
    .click();
  await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
}

export const previewDoom = (page: Page) => previewGame(page, DOOM_GAME);

/**
 * Presses Play and confirms the new tab, and sends that tab straight to the
 * first map unless `at: "title"`. Returns at once: the game loads while the
 * scene goes on (`readyDoom`).
 */
export async function startGame(
  page: Page,
  ctx: BrowserContext,
  game: DoomEngineGame,
  options: { touch?: boolean; at?: "map" | "title" } = {},
): Promise<Page> {
  const press = (target: Locator) =>
    options.touch ? target.tap() : target.click();
  await press(page.getByTestId(`solo-game-start-${game.id}`));
  const popup = ctx.waitForEvent("page");
  await press(page.getByTestId("open-tab-confirm-open"));
  const tab = await popup;
  if ((options.at ?? "map") === "map") await tab.goto(warpUrl(game));
  return tab;
}

export const startDoom = (
  page: Page,
  ctx: BrowserContext,
  options: { touch?: boolean; at?: "e1m1" | "title" } = {},
) =>
  startGame(page, ctx, DOOM_GAME, {
    touch: options.touch,
    at: options.at === "title" ? "title" : "map",
  });

/** The engine ignores input for a while after its data is in, setting up the map. */
const ENGINE_WARM_UP_MS = 3000;

/**
 * How long a game's data may take to arrive on a slow link: Freedoom's 10 MB
 * took half a minute and LibreQuake's ~110 MB (gzipped) six minutes and more
 * when the static host was far away; the margin stays for bad connections.
 */
export const DOWNLOAD_MS = 12 * 60_000;

/**
 * Until the engine runs: Emscripten's `Module.calledRun`, set once every file
 * the game needs is in. DOOM's page says "Downloading..." until then; FTEQW's
 * (LibreQuake) draws its own bar, with no such words.
 */
async function engineRunning(tab: Page) {
  await tab.waitForFunction(
    () =>
      (window as unknown as { Module?: { calledRun?: boolean } }).Module
        ?.calledRun === true,
    null,
    { timeout: DOWNLOAD_MS },
  );
}

/**
 * Waits until DOOM takes input. The page fits the picture to the window
 * itself (`touchpad.js`, `fitsDesktop`), so the camera films it as a player
 * sees it.
 */
export async function readyDoom(doom: Page, game?: DoomEngineGame) {
  await expect(doom.locator("#canvas")).toBeVisible({ timeout: DOWNLOAD_MS });
  await expect(doom.getByText(/Downloading/)).toHaveCount(0, {
    timeout: DOWNLOAD_MS,
  });
  await engineRunning(doom);
  await dataFetched(doom, game);
  if (game?.ratingCard) await pastRatingCard(doom);
  else if (game?.introShowing) await untilIntroShowing(doom, game);
  else await doom.waitForTimeout(ENGINE_WARM_UP_MS);
}

/**
 * From DOOM's title into E1M1: Esc opens the main menu over the title's demo
 * (Enter alone does not), then Enter picks New Game, the episode and the skill.
 */
export async function newGameFromTitle(
  doom: Page,
  game: DoomEngineGame = DOOM_GAME,
) {
  if (game.playing) {
    const key = game.menu[0];
    await skipUntilPlaying(doom, game, async () => {
      await doom.keyboard.down(key);
      await doom.waitForTimeout(150);
      await doom.keyboard.up(key);
      if (game.skipAnswer) {
        await doom.waitForTimeout(1500);
        await doom.keyboard.down(game.skipAnswer.key);
        await doom.waitForTimeout(150);
        await doom.keyboard.up(game.skipAnswer.key);
      }
    });
    return;
  }
  for (const key of game.menu) {
    await doom.keyboard.down(key);
    await doom.waitForTimeout(150);
    await doom.keyboard.up(key);
    await doom.waitForTimeout(game.menuGapMs ?? 450);
  }
}

/**
 * A walk through E1M1 from where every new game starts: into the nukage room,
 * across it to the left and on, firing now and then — rehearsed so that no
 * frame stares into a wall. `from`/`to` pick a stretch of it, so a scene can
 * play it a sentence at a time. Keys only: a click on the canvas would leave
 * the drawn pointer in the middle of the picture.
 */
export const E1M1_ROUTE: [string, number][] = [
  ["w", 450],
  ["ArrowRight", 380],
  ["w", 400],
  ["Control", 250],
  ["ArrowLeft", 650],
  ["w", 500],
  ["Control", 250],
  ["ArrowLeft", 450],
  ["w", 300],
  ["Control", 250],
  ["ArrowRight", 300],
];

/** DOOM, the shareware episode: Esc and Enter three times, E1M1 at skill 3. */
export const DOOM_GAME: DoomEngineGame = {
  id: "doom_shareware",
  menu: ["Escape", "Enter", "Enter", "Enter"],
  warp: "-warp&1&1&-skill&3",
  route: E1M1_ROUTE,
};

/**
 * Freedoom: Phase 1: the same menus as DOOM (New Game, the episode, the
 * skill). Its E1M1 walk goes through the first room into the long corridor
 * and stays there, firing at what comes down it: rehearsed twice, since the
 * monsters push the player about and a walk further on ends against a wall.
 */
export const FREEDOOM_1: DoomEngineGame = {
  id: "freedoom1",
  menu: ["Escape", "Enter", "Enter", "Enter"],
  warp: "-warp&1&1&-skill&3",
  route: [
    ["w", 450],
    ["w", 450],
    ["w", 450],
    ["Control", 250],
    ["Control", 250],
    ["w", 250],
    ["Control", 250],
    ["Control", 250],
    ["Control", 250],
    ["Control", 250],
  ],
};

/**
 * Freedoom: Phase 2: one campaign, so its menus are New Game and the skill.
 * Its MAP01 walk turns left into the room with the blue wall and stands
 * firing at the soldiers that come at it: rehearsed twice.
 */
export const FREEDOOM_2: DoomEngineGame = {
  id: "freedoom2",
  menu: ["Escape", "Enter", "Enter"],
  warp: "-warp&1&-skill&3",
  route: [
    ["w", 400],
    ["w", 300],
    ["ArrowLeft", 500],
    ["w", 400],
    ["Control", 250],
    ["Control", 250],
    ["Control", 250],
    ["ArrowLeft", 200],
    ["Control", 250],
    ["ArrowRight", 400],
    ["Control", 250],
  ],
};

/**
 * FreeDM: no menus, the page starts it on MAP01 by itself (`-warp 1` is
 * baked in, so its title address is already the map). No monsters either,
 * so its walk is the same every time: out of the arena to the armour in the
 * yard, then round past the FreeDM poster.
 */
export const FREEDM: DoomEngineGame = {
  id: "freedm",
  menu: [],
  warp: "",
  route: [
    ["w", 400],
    ["w", 400],
    ["w", 400],
    ["Control", 250],
    ["ArrowRight", 500],
    ["w", 500],
    ["ArrowLeft", 900],
    ["w", 500],
    ["Control", 250],
  ],
};

/**
 * Chex Quest: Esc, then New Game goes straight to the skill (one episode, no
 * episode menu). Its first map starts behind a lamp post, so the walk turns
 * left first, out into the yard towards the red ships: rehearsed twice.
 */
export const CHEX_QUEST: DoomEngineGame = {
  id: "chex_quest",
  menu: ["Escape", "Enter", "Enter"],
  warp: "-warp&1&1&-skill&3",
  route: [
    ["ArrowLeft", 400],
    ["w", 450],
    ["w", 450],
    ["Control", 250],
    ["ArrowRight", 700],
    ["w", 400],
    ["Control", 250],
    ["w", 400],
    ["Control", 250],
  ],
};

/** DOOM as Play opens it: the title screen, then its menus. */
export const DOOM_TITLE = titleUrl(DOOM_GAME);

/** A stretch of the game's rehearsed walk, steps `from` to `to`. */
export async function walkRoute(
  tab: Page,
  game: DoomEngineGame,
  from = 0,
  to = game.route.length,
  route = game.route,
) {
  for (const step of route.slice(from, to)) {
    if (step.length === 4) {
      // A click on the picture: the pointer travels there, as a hand moves it.
      const [kind, fx, fy, after] = step;
      const at = await pictureAt(tab, fx, fy, game.pictureAspect);
      await tab.mouse.move(at.x, at.y, { steps: 14 });
      await tab.waitForTimeout(200);
      // Held a moment, as a finger does: Drascula reads whether the button
      // is down, and an instant click comes and goes between two looks.
      const button = kind === "rclick" ? "right" : "left";
      await tab.mouse.down({ button });
      await tab.waitForTimeout(160);
      await tab.mouse.up({ button });
      await tab.waitForTimeout(after);
      continue;
    }
    const [key, hold] = step;
    await tab.keyboard.down(key);
    await tab.waitForTimeout(hold);
    await tab.keyboard.up(key);
    await tab.waitForTimeout(150);
  }
}

/**
 * A point of the game's picture, from fractions of its width and height: the
 * canvas, or (with `aspect`) ScummVM's picture, wherever it is drawn in it.
 */
async function pictureAt(tab: Page, fx: number, fy: number, aspect?: number) {
  if (aspect) {
    // ScummVM's picture, found from its pixels: centred on a desktop, at the
    // top of the canvas on some phones.
    const { x, y, width, height } = await pictureBox(tab);
    return { x: x + width * fx, y: y + height * fy };
  }
  const box = await tab.locator("#canvas").boundingBox();
  if (!box) throw new Error("the game has no picture on screen");
  return { x: box.x + box.width * fx, y: box.y + box.height * fy };
}

/** A finger's tap on the game's picture, at fractions of its size. */
async function tapPicture(tab: Page, fx: number, fy: number, aspect?: number) {
  const at = await pictureAt(tab, fx, fy, aspect);
  const cdp = await tab.context().newCDPSession(tab);
  try {
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchStart",
      touchPoints: [{ ...at, id: 1 }],
    });
    await tab.waitForTimeout(120);
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
  } finally {
    await cdp.detach().catch(() => {});
  }
}

export async function doomRoute(doom: Page, from = 0, to = E1M1_ROUTE.length) {
  for (const [key, hold] of E1M1_ROUTE.slice(from, to)) {
    await doom.keyboard.down(key);
    await doom.waitForTimeout(hold);
    await doom.keyboard.up(key);
    await doom.waitForTimeout(150);
  }
}

/**
 * Plays for about `ms`: walk, turn, fire, in a loop. W walks — on Dwasm the
 * up and down arrows only move through the menus.
 */
export async function playDoom(doom: Page, ms: number) {
  await doom.locator("#canvas").click();
  const moves: [string, number][] = [
    ["w", 1200],
    ["ArrowLeft", 450],
    ["Control", 250],
    ["w", 800],
    ["ArrowRight", 600],
    ["Control", 250],
  ];
  const until = Date.now() + ms;
  for (let i = 0; Date.now() < until; i++) {
    const [key, hold] = moves[i % moves.length];
    await doom.keyboard.down(key);
    await doom.waitForTimeout(Math.min(hold, Math.max(0, until - Date.now())));
    await doom.keyboard.up(key);
  }
}

/**
 * Closes the game tab and ends the session (which closes the Arcade window),
 * so the next visit offers Play again.
 * The chat cannot see a tab on another origin: closing it leaves the session
 * "in progress", and the next pick would open on "Game in progress" with no
 * Play button.
 */
export async function closeDoom(page: Page, doom: Page) {
  await doom.close();
  await page.getByTestId("solo-session-end").click();
  // Ending the session closes the Arcade window with it.
  await expect(page.getByTestId("arcade-games-window")).toBeHidden();
}

/** Closes the Arcade window. */
export async function closeArcade(page: Page) {
  await page
    .getByTestId("arcade-games-window")
    .locator('[data-window-control="close"]')
    .click();
  await expect(page.getByTestId("arcade-games-window")).toBeHidden();
}

/**
 * Loads the game's files once, off camera, into this machine's mirror of the
 * static host (arcade-mirror.ts), so Play on camera opens the game as quickly
 * as a returning player's browser does.
 */
export async function warmDoom(
  ctx: BrowserContext,
  at = warpUrl(DOOM_GAME),
  game?: DoomEngineGame,
) {
  await startArcadeMirror();
  const doom = await ctx.newPage();
  await doom.goto(at);
  await expect(doom.locator("#canvas")).toBeVisible({ timeout: DOWNLOAD_MS });
  await expect(doom.getByText(/Downloading/)).toHaveCount(0, {
    timeout: DOWNLOAD_MS,
  });
  await engineRunning(doom);
  await dataFetched(doom, game);
  await doom.close();
}

/**
 * Until the page holds the game's late data file whole (`dataFile`): its
 * resource timing entry has ended. Nothing to wait for without one.
 */
async function dataFetched(tab: Page, game?: DoomEngineGame) {
  if (!game?.dataFile) return;
  await tab.waitForFunction(
    (file) =>
      performance
        .getEntriesByType("resource")
        .some(
          (e) =>
            e.name.endsWith(`/${file}`) &&
            (e as PerformanceResourceTiming).responseEnd > 0,
        ),
    game.dataFile,
    { timeout: DOWNLOAD_MS, polling: 500 },
  );
}

/**
 * Off camera: leaves the Arcade and its folders closed, with no session in
 * progress — a session left "playing" reopens on its own state, without a
 * Play button. Picking DOOM shows that state, or DOOM's sheet when there is
 * none (a finished session starts afresh on a pick).
 */
export async function resetArcade(
  page: Page,
  chat: ChatPage,
  game: DoomEngineGame = DOOM_GAME,
) {
  const window = page.getByTestId("arcade-games-window");
  if (!(await window.isVisible())) {
    await openArcade(page, chat, game);
    await shootersFolder(page, game)
      .getByTestId(`arcade-game-${game.id}`)
      .click();
    await expect(window).toBeVisible();
  }
  if (await page.getByTestId("arcade-game-preview").isVisible()) {
    await closeArcade(page);
  } else {
    // A game in progress: ending it closes the window with the session.
    await page.getByTestId("solo-session-end").click();
    await expect(window).toBeHidden();
  }
  for (const folder of [shootersFolder(page, game), chat.arcadeFolderWindow]) {
    if (await folder.isVisible()) {
      await toFront(page, chat, folder);
      await folder.locator('[data-window-control="close"]').click();
      await expect(folder).toBeHidden();
    }
  }
}

/**
 * Brings a window in front through its taskbar button, as a person reaches a
 * window the chat covers — opening the button's group first when the taskbar
 * stacks several windows under one.
 */
async function toFront(page: Page, chat: ChatPage, window: Locator) {
  const id = await window.getAttribute("data-window-id");
  if (!id) return;
  // The focused window is the one the window manager has not blurred; a
  // taskbar click on it would minimize it instead.
  const blurred = await window.evaluate((el) =>
    el.classList.contains("desktop-window--blurred"),
  );
  if (!blurred) return;
  const button = chat.taskbarButton(id);
  if (!(await button.isVisible())) {
    await page
      .locator(`[data-taskbar-group]:has([data-window-taskbar="${id}"])`)
      .locator("[data-taskbar-group-trigger]")
      .click();
  }
  await button.click();
}

// ── On a phone ───────────────────────────────────────────────────────────
//
// On a touch screen the static host's page draws its own pad (touchpad.js:
// `.rhc-pad`, a `.rhc-dpad` whose up walks forward, `.rhc-btn` buttons named
// Fire, Use, Esc, Enter) and lays the picture out above it, so the canvas is
// left as the page sizes it.

/** Waits until DOOM on a phone takes input: its data in, its pad drawn. */
export async function readyDoomOnPhone(doom: Page, game?: DoomEngineGame) {
  await expect(doom.locator(".rhc-pad")).toBeVisible({ timeout: DOWNLOAD_MS });
  await expect(doom.locator("#canvas")).toBeVisible({ timeout: DOWNLOAD_MS });
  await expect(doom.getByText(/Downloading/)).toHaveCount(0, {
    timeout: DOWNLOAD_MS,
  });
  await engineRunning(doom);
  await dataFetched(doom, game);
  if (game?.ratingCard) await pastRatingCard(doom);
  else if (game?.introShowing) await untilIntroShowing(doom, game);
  else await doom.waitForTimeout(ENGINE_WARM_UP_MS);
}

/** A button of the pad, by its label. */
export function padButton(doom: Page, label: string): Locator {
  return doom
    .locator(".rhc-pad .rhc-btn")
    .filter({ hasText: new RegExp(`^${label}$`) });
}

/**
 * A thumb on the pad for `ms`: a button by its label, or the d-pad pressed
 * towards one edge. A real touch, so the drawn fingertip shows on film and the
 * pad captures its pointer.
 */
export async function thumbOnPad(
  doom: Page,
  where: "up" | "down" | "left" | "right" | string,
  ms: number,
) {
  const dpad = ["up", "down", "left", "right"].includes(where);
  const target = dpad
    ? doom.locator(".rhc-pad .rhc-dpad")
    : padButton(doom, where);
  const box = await target.boundingBox();
  if (!box) throw new Error(`DOOM's pad has no ${where} on screen`);
  const cx = box.x + box.width / 2;
  const cy = box.y + box.height / 2;
  const reach = 0.36;
  const x =
    where === "left"
      ? cx - box.width * reach
      : where === "right"
        ? cx + box.width * reach
        : cx;
  const y =
    where === "up"
      ? cy - box.height * reach
      : where === "down"
        ? cy + box.height * reach
        : cy;
  const cdp = await doom.context().newCDPSession(doom);
  try {
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchStart",
      touchPoints: [{ x, y, id: 1 }],
    });
    await doom.waitForTimeout(ms);
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
  } finally {
    await cdp.detach().catch(() => {});
  }
}

/**
 * Opens DOOM's main menu with the pad's Esc — on the title or over the demo
 * the title plays — with its cursor on New Game. A game whose title already
 * shows its menu (LibreQuake: Esc there opens the console) has no Esc first.
 */
export async function mainMenuOnPad(
  doom: Page,
  game: DoomEngineGame = DOOM_GAME,
) {
  if (game.menu[0] !== "Escape") return;
  if (game.playing) {
    await skipUntilPlaying(doom, game, async () => {
      await thumbOnPad(doom, "Esc", 140);
      if (game.skipAnswer) {
        await doom.waitForTimeout(1500);
        await thumbOnPad(doom, game.skipAnswer.pad, 140);
      }
    });
    return;
  }
  await thumbOnPad(doom, "Esc", 140);
  await doom.waitForTimeout(400);
}

/**
 * From the main menu, the rest of the game's menu keys on the pad's Enter —
 * for DOOM three times: New Game, the episode, the skill — into its first map
 * (all of them when the game needs no Esc to reach its menu).
 */
export async function newGameOnPad(
  doom: Page,
  game: DoomEngineGame = DOOM_GAME,
) {
  const onPad: Record<string, string> = { Escape: "Esc", ArrowUp: "up" };
  for (const key of game.menu.slice(game.menu[0] === "Escape" ? 1 : 0)) {
    await thumbOnPad(doom, onPad[key] ?? key, 140);
    await doom.waitForTimeout(game.menuGapMs ?? 260);
  }
}

/** Plays for about `ms` with the pad: walk, turn, fire, in a loop. */
export async function playDoomOnPad(doom: Page, ms: number) {
  const moves: [string, number][] = [
    ["up", 1100],
    ["left", 420],
    ["Fire", 220],
    ["up", 800],
    ["right", 520],
    ["Fire", 220],
  ];
  const until = Date.now() + ms;
  for (let i = 0; Date.now() < until; i++) {
    const [where, hold] = moves[i % moves.length];
    await thumbOnPad(
      doom,
      where,
      Math.max(60, Math.min(hold, until - Date.now())),
    );
    await doom.waitForTimeout(90);
  }
}

/**
 * `E1M1_ROUTE` on the pad: the disc's up walks (W), its sides turn, and the
 * big button fires — the same rehearsed walk, so no frame stares into a wall.
 */
export async function doomRouteOnPad(
  doom: Page,
  from = 0,
  to = E1M1_ROUTE.length,
) {
  await routeOnPad(doom, DOOM_GAME, from, to);
}

/** A stretch of the game's rehearsed walk on the pad. */
export async function routeOnPad(
  doom: Page,
  game: DoomEngineGame,
  from = 0,
  to = game.route.length,
) {
  const pad: Record<string, string> = {
    w: "up",
    ArrowUp: "up",
    " ": "Open",
    ArrowLeft: "left",
    ArrowRight: "right",
    Control: "Fire",
  };
  for (const step of (game.padRoute ?? game.route).slice(from, to)) {
    if (step.length === 4) {
      // A tap on the picture is a left click; the pad's Action makes the
      // next one a right click.
      const [kind, fx, fy, after] = step;
      if (kind === "rclick") {
        await thumbOnPad(doom, "Action", 120);
        await doom.waitForTimeout(250);
      }
      await tapPicture(doom, fx, fy, game.pictureAspect);
      await doom.waitForTimeout(after);
      continue;
    }
    const [key, hold] = step;
    // A key the pad has no mapping for is a button by its label (Lure's ▼).
    await thumbOnPad(doom, pad[key] ?? key, hold);
    await doom.waitForTimeout(150);
  }
}

/**
 * HacX, MAP01 (Doom II's format: no episode menu). Rehearsed twice: two steps toward the lit
 * street, a turn right, and fire at the thugs coming out of it.
 */
export const HACX: DoomEngineGame = {
  id: "hacx",
  menu: ["Escape", "Enter", "Enter"],
  warp: "-warp&1&-skill&3",
  route: [
    ["w", 400],
    ["w", 400],
    ["ArrowRight", 300],
    ["w", 300],
    ["Control", 250],
    ["Control", 250],
    ["Control", 250],
    ["ArrowLeft", 150],
    ["Control", 250],
    ["ArrowRight", 250],
    ["Control", 250],
  ],
};

/**
 * REKKR, E1M1 (Ultimate DOOM's format: New Game, the episode, the skill). Rehearsed twice: a
 * turn right out of the first corridor, into the courtyard, and the bow loosed at the
 * skeletons that come at it. The cold open warps in at its easiest skill (half the damage):
 * the skeletons kept coming after the walk, and at skill 3 they killed the player on camera.
 */
export const REKKR: DoomEngineGame = {
  id: "rekkr",
  menu: ["Escape", "Enter", "Enter", "Enter"],
  warp: "-warp&1&1&-skill&1",
  route: [
    ["ArrowRight", 300],
    ["w", 400],
    ["w", 400],
    ["Control", 250],
    ["w", 300],
    ["Control", 250],
    ["ArrowLeft", 200],
    ["Control", 250],
    ["w", 300],
    ["Control", 250],
  ],
  // On the pad the first turn overshot into the corridor's wall: a shorter touch.
  padRoute: [
    ["ArrowRight", 120],
    ["w", 400],
    ["w", 400],
    ["Control", 250],
  ],
};

/**
 * LibreQuake on FTEQW. Its title opens on the main menu (Esc there opens the
 * console): Enter picks Solo, Enter New Game, into the skill hall. The cold
 * open warps to E2M2, "Dirge of the Depths", lit and furnished from its first
 * frame — E1M1 is a dark prison — and its walk stays inside the first room:
 * the player runs by default, and two strides reach its far wall. Rehearsed
 * twice. After the menus, the walk crosses the Normal portal into the hub and
 * looks over its four episode doors without stepping into one.
 */
export const LIBREQUAKE: DoomEngineGame = {
  id: "librequake",
  menu: ["Enter", "Enter"],
  warp: "+skill%201%20+map%20lq_e2m2",
  route: [
    ["w", 300],
    ["Control", 250],
    ["ArrowLeft", 200],
    ["Control", 250],
    ["ArrowRight", 400],
    ["Control", 250],
    ["w", 250],
    ["ArrowLeft", 200],
    ["Control", 250],
    ["Control", 250],
  ],
  titleRoute: [
    ["w", 1200],
    ["w", 300],
    ["ArrowLeft", 200],
    ["Control", 250],
    ["ArrowRight", 400],
    ["Control", 250],
    ["ArrowLeft", 250],
    ["Control", 250],
  ],
  padRoute: [
    ["w", 1200],
    ["w", 300],
    ["Control", 250],
    ["ArrowLeft", 120],
    ["Control", 250],
  ],
};

/**
 * Wolfenstein 3D on ECWolf. No argument sends it to a map: from the title, Esc
 * opens the menu and Enter picks New Game and the first episode, after the
 * rating card that Esc only skips (`ratingCard`); the skill is the easiest
 * ("Can I play, Daddy?"), so the guards the gunfire wakes do not end a take.
 * Floor 1 starts in the cell: the up arrow walks to its door, Space opens it,
 * the walk crosses the corridor beyond, opens its far door, and from that
 * doorway looks over the cells and down the long corridor, firing. Rehearsed.
 */
export const WOLFENSTEIN_3D: DoomEngineGame = {
  id: "wolfenstein_3d",
  menu: ["Escape", "Enter", "Enter", "ArrowUp", "ArrowUp", "Enter"],
  warp: "",
  ratingCard: true,
  levelLog: "MAP01",
  menuGapMs: 800,
  // About 2.5 s, 2.5 s, then the look round under the longer sentences.
  coldOpenSplit: [4, 9],
  desktopSplit: 4,
  // Space, a short step and Space again: how far a held key walks varies with
  // the frame rate, and the second press opens a door the first fell short of.
  coldOpenRoute: [
    ["ArrowUp", 600],
    ["ArrowUp", 500],
    [" ", 150],
    ["ArrowUp", 600],
    ["ArrowUp", 600],
    [" ", 150],
    ["ArrowUp", 300],
    [" ", 150],
    ["ArrowUp", 500],
    ["ArrowRight", 300],
    ["ArrowLeft", 600],
    ["ArrowRight", 300],
    ["ArrowUp", 200],
  ],
  route: [
    ["ArrowUp", 600],
    ["ArrowUp", 500],
    [" ", 150],
    ["ArrowUp", 600],
    ["ArrowUp", 600],
    [" ", 150],
    ["ArrowUp", 300],
    [" ", 150],
    ["ArrowUp", 500],
    ["ArrowRight", 300],
    ["Control", 250],
    ["ArrowLeft", 600],
    ["Control", 250],
    ["Control", 250],
    ["ArrowRight", 300],
    ["Control", 250],
  ],
};

/**
 * Quake's shareware episode on Qwasm. Its title plays a demo: Esc opens the
 * main menu, Enter picks Single Player and New Game, into the start hall. The
 * cold open warps to E1M1, "The Slipgate Complex", at the easiest skill: the
 * player runs by default, so its steps are short and stay in the first rooms.
 * After the menus, the walk crosses the start hall toward the Normal skill's
 * passage. Rehearsed.
 */
export const QUAKE: DoomEngineGame = {
  id: "quake_shareware",
  menu: ["Escape", "Enter", "Enter", "Enter"],
  warp: "+skill&0&+map&e1m1",
  route: [
    ["w", 600],
    ["w", 600],
    ["ArrowLeft", 250],
    ["Control", 250],
    ["ArrowRight", 500],
    ["Control", 250],
    ["w", 300],
    ["Control", 250],
    ["ArrowLeft", 400],
    ["Control", 250],
    ["ArrowRight", 200],
    ["Control", 250],
  ],
  titleRoute: [
    ["w", 1200],
    ["ArrowLeft", 300],
    ["Control", 250],
    ["ArrowRight", 600],
    ["Control", 250],
    ["ArrowLeft", 300],
    ["w", 400],
  ],
};

/**
 * The Quake II demo on Qwasm2. Its title plays a demo: Esc opens the main
 * menu, Enter picks Game, then Easy, into the first level, Outer Base. The
 * cold open warps there at the easiest skill. The player runs by default, and
 * how far a held key carries him varies with the frame rate, so the walk is a
 * short step, then a look left and right across the hall, firing, back to
 * where it began — turns in place never meet a wall.
 */
export const QUAKE2: DoomEngineGame = {
  id: "quake2_shareware",
  menu: ["Escape", "Enter", "Enter"],
  warp: "+set&skill&0&+map&demo1",
  // Its first sentence after the menus is short: three steps under it.
  desktopSplit: 3,
  route: [
    ["w", 300],
    ["ArrowLeft", 300],
    ["Control", 250],
    ["ArrowRight", 600],
    ["Control", 250],
    ["ArrowLeft", 300],
    ["Control", 250],
    ["w", 250],
    ["Control", 250],
  ],
};

/**
 * Beneath a Steel Sky on ScummVM, the Arcade's adventure shelf. One page runs
 * every ScummVM game, named in its address; it fetches the CD's SKY.DSK only
 * once the engine runs. Esc skips the comic-book introduction into the first
 * scene: Foster on a steel walkway. A left click walks, looks and talks; a
 * right click uses (the pad's Action on a phone). The walk crosses the
 * walkway, rests the pointer on the door so its name shows, uses it, and
 * comes back. Rehearsed.
 */
export const STEEL_SKY: DoomEngineGame = {
  id: "scummvm_bass",
  page: "scummvm/index.html#-p /data/games/bass/ sky",
  category: "adventure",
  dataFile: "SKY.DSK",
  pictureAspect: 4 / 3,
  sceneMs: 6500,
  // The walk under the left click's sentence, the use and the return under
  // the right click's.
  desktopSplit: 1,
  // The walk under the cold open's long first sentence, the use and the
  // return under its last two.
  coldOpenSplit: [1, 1],
  menu: ["Escape"],
  warp: "",
  route: [
    ["click", 0.31, 0.47, 3000],
    ["rclick", 0.85, 0.33, 3500],
    ["click", 0.56, 0.47, 2500],
  ],
  // Taps and the pad's Action take longer than clicks: shorter rests.
  padRoute: [
    ["click", 0.31, 0.47, 2500],
    ["rclick", 0.85, 0.33, 2800],
    ["click", 0.56, 0.47, 1200],
  ],
};

/**
 * Drascula: The Vampire Strikes Back on ScummVM. Its introduction runs
 * minutes; Esc skips it once it is on screen (`introShowing`), and is pressed
 * again until the tavern shows (`playing`), as some of its screens drop it.
 * Play starts in the tavern with a verb still chosen, on which a click on the
 * floor does nothing: the walk opens the verbs and closes them first.
 */
export const DRASCULA: DoomEngineGame = {
  id: "scummvm_drascula",
  page: "scummvm/index.html#-p /data/games/drascula/ drascula",
  category: "adventure",
  dataFile: "packet.001",
  pictureAspect: 4 / 3,
  introShowing,
  playing: inTavern,
  sceneMs: 1500,
  // The verbs opened and closed under the first sentence, the walks under the second.
  desktopSplit: 2,
  // The cold open's second sentence is short: the verbs under the first, the
  // walks under the third.
  coldOpenSplit: [2, 2],
  menu: ["Escape"],
  warp: "",
  route: [
    ["rclick", 0.5, 0.72, 2000],
    ["rclick", 0.5, 0.72, 500],
    ["click", 0.55, 0.72, 3500],
    ["click", 0.3, 0.76, 2000],
  ],
  padRoute: [
    ["rclick", 0.5, 0.72, 2400],
    ["rclick", 0.5, 0.72, 1000],
    ["click", 0.55, 0.72, 2500],
  ],
};

/**
 * Dreamweb on ScummVM. Its data comes as the game asks for it, so it starts
 * at once; Esc skips its introduction a part at a time (the Revelation
 * quote, the keepers' temple, the credits) until Ryan wakes in Eden's
 * bedroom (`playing`). A click on a thing names it in the box at the bottom
 * left with what the click does.
 */
export const DREAMWEB: DoomEngineGame = {
  id: "scummvm_dreamweb",
  page: "scummvm/index.html#-p /data/games/dreamweb/ dreamweb",
  category: "adventure",
  pictureAspect: 4 / 3,
  playing: inPlay,
  // Esc means nothing in play: press it again soon.
  skipEveryMs: 3000,
  sceneMs: 1500,
  desktopSplit: 1,
  coldOpenSplit: [1, 2],
  menu: ["Escape"],
  warp: "",
  route: [
    ["click", 0.62, 0.75, 3000],
    ["click", 0.55, 0.4, 3000],
    ["click", 0.6, 0.86, 2500],
  ],
  padRoute: [
    ["click", 0.62, 0.75, 2200],
    ["click", 0.55, 0.4, 2000],
    ["click", 0.6, 0.86, 600],
  ],
};

/**
 * Flight of the Amazon Queen on ScummVM: its 51 MB queen.1c, voices and
 * music in MP3, comes whole before it starts. Esc skips its introduction a
 * scene at a time (and only a scene in play), into Joe's hotel room
 * (`playing`). The verbs are in the panel under the picture.
 */
export const FOTAQ: DoomEngineGame = {
  id: "scummvm_fotaq",
  page: "scummvm/index.html#-p /data/games/fotaq/ queen",
  category: "adventure",
  dataFile: "queen.1c",
  pictureAspect: 4 / 3,
  playing: fotaqInPlay,
  skipEveryMs: 3000,
  sceneMs: 300,
  // The walks under the first sentence, the look under the second.
  desktopSplit: 2,
  coldOpenSplit: [1, 2],
  menu: ["Escape"],
  warp: "",
  route: [
    ["click", 0.7, 0.72, 1800],
    ["click", 0.3, 0.72, 1800],
    ["click", 0.31, 0.93, 700],
    ["click", 0.55, 0.5, 3500],
  ],
  padRoute: [
    ["click", 0.7, 0.72, 2500],
    ["click", 0.31, 0.93, 600],
    ["click", 0.55, 0.5, 2500],
  ],
};

/**
 * Lure of the Temptress on ScummVM. Esc skips its introduction, but one
 * pressed in a fade is lost, so it is pressed again until Diermot's cell
 * shows (`playing`); one that lands in the cell asks "Are you sure (y/n)?",
 * which N answers. A click on the straw walks him to it and says what it is,
 * a right click opens a menu of actions that the arrows move through.
 */
export const LURE: DoomEngineGame = {
  id: "scummvm_lure",
  page: "scummvm/index.html#-p /data/games/lure/ lure",
  category: "adventure",
  pictureAspect: 4 / 3,
  playing: inCell,
  skipEveryMs: 3000,
  skipAnswer: { key: "n", pad: "No" },
  sceneMs: 300,
  // The look and the walk under the first sentence, the menu under the second.
  desktopSplit: 3,
  coldOpenSplit: [1, 3],
  // The cold open's sentences are short: the same walk, its rests shorter.
  coldOpenRoute: [
    ["click", 0.62, 0.8, 3800],
    ["click", 0.5, 0.5, 500],
    ["click", 0.4, 0.75, 2000],
    ["rclick", 0.5, 0.85, 1200],
    ["ArrowDown", 500],
    ["click", 0.5, 0.5, 1500],
  ],
  menu: ["Escape"],
  warp: "",
  route: [
    ["click", 0.62, 0.8, 4500],
    ["click", 0.5, 0.5, 700],
    ["click", 0.4, 0.75, 2500],
    ["rclick", 0.5, 0.85, 1500],
    ["ArrowDown", 600],
    ["click", 0.5, 0.5, 3500],
  ],
  padRoute: [
    ["rclick", 0.5, 0.85, 3000],
    ["▼", 600],
    ["click", 0.5, 0.5, 3000],
  ],
};

/**
 * Soltys on ScummVM (its CGE engine). Esc skips its opening credits a screen
 * at a time into the chief's yard (`playing`), where a voice from the house
 * sends him off before he takes orders; Esc then closes that line. A left
 * click on the shed's door walks him to it, a right click opens it, and a
 * right click from afar gets "I can't do anything from that range!".
 */
export const SOLTYS: DoomEngineGame = {
  id: "scummvm_soltys",
  page: "scummvm/index.html#-p /data/games/soltys/ soltys",
  category: "adventure",
  // 8 MB, fetched as the engine starts: warmed whole, off camera.
  dataFile: "vol.dat",
  pictureAspect: 4 / 3,
  // The panel shows before the yard's opening has played (the chief
  // thrown out of the house): play begins once it has.
  playing: yardSettled,
  skipWhile: async (tab) => !(await soltysInPlay(tab)),
  skipEveryMs: 2500,
  skipForMs: 40_000,
  // Play begins as the voice from the house speaks; the walk's first Esc
  // closes its line.
  sceneMs: 500,
  // The walk under the first sentence, the door and the bowl under the second.
  desktopSplit: 2,
  coldOpenSplit: [2, 3],
  menu: ["Escape"],
  warp: "",
  route: [
    ["Escape", 300],
    ["click", 0.36, 0.4, 3500],
    ["rclick", 0.36, 0.4, 3000],
    ["rclick", 0.575, 0.6, 3000],
  ],
  padRoute: [
    ["Esc", 300],
    ["click", 0.36, 0.4, 3000],
    ["rclick", 0.36, 0.4, 2200],
  ],
};
