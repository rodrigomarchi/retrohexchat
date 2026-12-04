import { BrowserContext, expect, Locator, Page } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";

/**
 * The arcade on film: the Arcade window, and DOOM running in its own tab.
 *
 * The game is served by the public static host, not the app, so filming it
 * needs the internet. `/play/arcade/<game>` only redirects there, dropping any
 * query string; the engine reads its arguments from the query, so the tab is
 * sent straight to E1M1 instead of the title menus.
 */
const DOOM_E1M1 =
  "https://static.retrohexchat.app/arcade/doom_shareware/index.html?-warp&1&1&-skill&3";

/** DOOM as Play opens it: the title screen, then its menus. */
export const DOOM_TITLE =
  "https://static.retrohexchat.app/arcade/doom_shareware/index.html";

/** The window of the Arcade's First-Person Shooters folder, where DOOM is. */
export function shootersFolder(page: Page) {
  return page.getByTestId("desktop-launcher-window-arcade-fps");
}

/**
 * Double-clicks the desktop's Arcade icon and opens its First-Person
 * Shooters folder, whose cards DOOM is among.
 */
export async function openArcade(page: Page, chat: ChatPage) {
  await chat.openArcadeFolder();
  await chat.openCategoryOf(
    chat.arcadeFolderWindow,
    "arcade-game-doom_shareware",
  );
  await expect(shootersFolder(page)).toBeVisible();
}

/** Picks DOOM's card in the open folder, so the Arcade opens on its sheet. */
export async function previewDoom(page: Page) {
  await shootersFolder(page).getByTestId("arcade-game-doom_shareware").click();
  await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
}

/**
 * Presses Play and confirms the new tab, and sends that tab straight to E1M1.
 * Returns at once: the game loads while the scene goes on (`readyDoom`).
 */
export async function startDoom(
  page: Page,
  ctx: BrowserContext,
  options: { touch?: boolean; at?: "e1m1" | "title" } = {},
): Promise<Page> {
  const press = (target: Locator) =>
    options.touch ? target.tap() : target.click();
  await press(page.getByTestId("solo-game-start-doom_shareware"));
  const popup = ctx.waitForEvent("page");
  await press(page.getByTestId("open-tab-confirm-open"));
  const doom = await popup;
  if ((options.at ?? "e1m1") === "e1m1") await doom.goto(DOOM_E1M1);
  return doom;
}

/** The engine ignores input for a while after its data is in, setting up the map. */
const ENGINE_WARM_UP_MS = 3000;

/**
 * Waits until DOOM takes input. The page fits the picture to the window
 * itself (`touchpad.js`, `fitsDesktop`), so the camera films it as a player
 * sees it.
 */
export async function readyDoom(doom: Page) {
  await expect(doom.locator("#canvas")).toBeVisible({ timeout: 60_000 });
  await expect(doom.getByText(/Downloading/)).toHaveCount(0, {
    timeout: 60_000,
  });
  await doom.waitForTimeout(ENGINE_WARM_UP_MS);
}

/**
 * From DOOM's title into E1M1: Esc opens the main menu over the title's demo
 * (Enter alone does not), then Enter picks New Game, the episode and the skill.
 */
export async function newGameFromTitle(doom: Page) {
  for (const key of ["Escape", "Enter", "Enter", "Enter"]) {
    await doom.keyboard.down(key);
    await doom.waitForTimeout(150);
    await doom.keyboard.up(key);
    await doom.waitForTimeout(450);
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
 * Loads DOOM's 7.5 MB into the context's cache straight from the static host,
 * without an Arcade session, so Play on camera opens the game quickly.
 */
export async function warmDoom(ctx: BrowserContext, at = DOOM_E1M1) {
  const doom = await ctx.newPage();
  await doom.goto(at);
  await expect(doom.locator("#canvas")).toBeVisible({ timeout: 60_000 });
  await expect(doom.getByText(/Downloading/)).toHaveCount(0, {
    timeout: 60_000,
  });
  await doom.close();
}

/**
 * Off camera: leaves the Arcade and its folders closed, with no session in
 * progress — a session left "playing" reopens on its own state, without a
 * Play button. Picking DOOM shows that state, or DOOM's sheet when there is
 * none (a finished session starts afresh on a pick).
 */
export async function resetArcade(page: Page, chat: ChatPage) {
  const window = page.getByTestId("arcade-games-window");
  if (!(await window.isVisible())) {
    await openArcade(page, chat);
    await shootersFolder(page)
      .getByTestId("arcade-game-doom_shareware")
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
  for (const folder of [shootersFolder(page), chat.arcadeFolderWindow]) {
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
export async function readyDoomOnPhone(doom: Page) {
  await expect(doom.locator(".rhc-pad")).toBeVisible({ timeout: 60_000 });
  await expect(doom.locator("#canvas")).toBeVisible({ timeout: 60_000 });
  await expect(doom.getByText(/Downloading/)).toHaveCount(0, {
    timeout: 60_000,
  });
  await doom.waitForTimeout(ENGINE_WARM_UP_MS);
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
 * the title plays — with its cursor on New Game.
 */
export async function mainMenuOnPad(doom: Page) {
  await thumbOnPad(doom, "Esc", 140);
  await doom.waitForTimeout(400);
}

/** From the main menu, the pad's Enter three times — New Game, the episode, the skill — into E1M1. */
export async function newGameOnPad(doom: Page) {
  for (let i = 0; i < 3; i++) {
    await thumbOnPad(doom, "Enter", 140);
    await doom.waitForTimeout(260);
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
  const pad: Record<string, string> = {
    w: "up",
    ArrowLeft: "left",
    ArrowRight: "right",
    Control: "Fire",
  };
  for (const [key, hold] of E1M1_ROUTE.slice(from, to)) {
    await thumbOnPad(doom, pad[key], hold);
    await doom.waitForTimeout(150);
  }
}
