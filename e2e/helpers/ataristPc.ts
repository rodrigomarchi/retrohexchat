/**
 * The Atari ST itself, as a person drives it in its tab: the page on the
 * static host (or ../retro-wasm-builder's `make serve`, with ATARIST_PC_BASE),
 * EstyJS (an Atari ST emulator written in JavaScript) booting EmuTOS.
 *
 * Every program is a floppy of its own, put in drive A as the ST boots
 * (`?disk=<id>`, the page's Disk list): its AUTO folder starts it. With no
 * disk the ST comes up at EmuTOS's green desktop.
 *
 * Positions are the ST's screen as the page's canvas holds it, 640x400,
 * (0, 0) its top left, whatever the resolution the ST runs in. The pointer
 * follows the page's mouse (EstyJS reads it against the canvas); its button
 * and keys are held a moment, as the ST reads them a frame at a time. Its
 * screen is read from the canvas, a 2D one EstyJS paints.
 */
import { CDPSession, expect, Page } from "@playwright/test";

export type Point = { x: number; y: number };
export type Region = { x: number; y: number; w: number; h: number };
export type Rgb = [number, number, number];

export const ATARIST_PC_BASE =
  process.env.ATARIST_PC_BASE ||
  "https://static.retrohexchat.app/arcade/atarist/";

/** The programs' disks, as the page's Disk list names them. */
export type Disk =
  | "uranus"
  | "nova"
  | "frog"
  | "core"
  | "rayoid"
  | "stepback"
  | "tstd0hmg";

/** Where things are on EmuTOS's desktop, in the canvas' 640x400. */
export const ST = {
  menu: {
    desk: { x: 80, y: 8 },
    file: { x: 176, y: 8 },
    view: { x: 274, y: 8 },
    options: { x: 393, y: 8 },
  },
  diskA: { x: 71, y: 61 },
  diskB: { x: 231, y: 61 },
  trash: { x: 71, y: 337 },
  // Desk's one item, Desktop info, and the OK of the box it opens.
  deskInfo: { x: 120, y: 30 },
  deskInfoOk: { x: 320, y: 336 },
  // The alert a double click on an empty drive A brings.
  alertCancel: { x: 239, y: 249 },
};

/** The ST's whole screen. */
export const ST_SCREEN: Region = { x: 0, y: 0, w: 640, h: 400 };
/** The desktop under the menu bar. */
export const DESKTOP: Region = { x: 0, y: 24, w: 640, h: 376 };

/** The Atari ST's page, started with a disk (or none: the desktop). */
export async function openAtaristPc(page: Page, disk?: Disk): Promise<Page> {
  await page.goto(
    ATARIST_PC_BASE + "index.html" + (disk ? `?disk=${disk}` : ""),
  );
  await waitForAtarist(page);
  return page;
}

/** A page on its way to the Atari ST: resolves once EstyJS runs and has drawn. */
export async function waitForAtarist(page: Page) {
  await page.waitForFunction(() => (window as any).rhcAtarist, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcAtarist.ready);
  // The screen is black until EmuTOS paints it.
  await expect
    .poll(async () => (await brightnessOn(page, ST_SCREEN)) > 8, {
      timeout: 60_000,
    })
    .toBe(true);
}

/** The desktop is up: its green fills the middle of the screen. */
export async function waitForDesktop(page: Page) {
  await expect
    .poll(async () => greenShare(await colorsOn(page, DESKTOP)), {
      timeout: 60_000,
    })
    .toBeGreaterThan(0.4);
  // Its icons are drawn a moment after the green.
  await page.waitForTimeout(1000);
}

/** A point of the ST's screen, on the page. */
export async function onPage(page: Page, at: Point): Promise<Point> {
  const box = (await page.locator("#EstyJsOutput").boundingBox())!;
  return {
    x: box.x + (at.x * box.width) / 640,
    y: box.y + (at.y * box.height) / 400,
  };
}

/** The pointer moved to a point of the ST's screen, as a hand moves a mouse. */
export async function pointOn(page: Page, at: Point, steps = 12) {
  const p = await onPage(page, at);
  await page.mouse.move(p.x, p.y, { steps });
  // The ST's pointer follows the mouse frames behind, farther the longer
  // the way: a click before it arrives lands where it still is.
  await page.waitForTimeout(500);
}

/** A click there, its button held a moment for the ST to see it. */
export async function clickOn(page: Page, at: Point) {
  await pointOn(page, at);
  await page.mouse.down();
  await page.waitForTimeout(100);
  await page.mouse.up();
  await page.waitForTimeout(300);
}

/** A double click there: two held clicks, inside GEM's double-click time. */
export async function doubleClickOn(page: Page, at: Point) {
  await pointOn(page, at);
  for (let i = 0; i < 2; i++) {
    await page.mouse.down();
    await page.waitForTimeout(60);
    await page.mouse.up();
    await page.waitForTimeout(80);
  }
  await page.waitForTimeout(400);
}

/** A key held a moment (Playwright's key name), for the ST to see it. */
export async function holdOn(page: Page, key: string, ms = 150) {
  await page.keyboard.down(key);
  await page.waitForTimeout(ms);
  await page.keyboard.up(key);
  await page.waitForTimeout(80);
}

/** The region's colours, every fourth pixel in rows four apart. */
export async function colorsOn(page: Page, r: Region): Promise<Rgb[]> {
  return page.evaluate((region) => {
    const canvas = document.getElementById("EstyJsOutput") as HTMLCanvasElement;
    const data = canvas
      .getContext("2d")!
      .getImageData(region.x, region.y, region.w, region.h).data;
    const out: [number, number, number][] = [];
    for (let y = 0; y < region.h; y += 4)
      for (let x = 0; x < region.w; x += 4) {
        const i = (y * region.w + x) * 4;
        out.push([data[i], data[i + 1], data[i + 2]]);
      }
    return out;
  }, r);
}

/** The region's mean brightness, 0 (black) to 255 (white). */
export async function brightnessOn(page: Page, r: Region): Promise<number> {
  const px = await colorsOn(page, r);
  if (!px.length) return 0;
  return px.reduce((a, [r1, g, b]) => a + (r1 + g + b) / 3, 0) / px.length;
}

/** The share of pixels that are clearly green (EmuTOS's desktop). */
export function greenShare(px: Rgb[]): number {
  if (!px.length) return 0;
  return (
    px.filter(([r, g, b]) => g > 150 && r < 120 && b < 120).length / px.length
  );
}

/** The share of pixels that differ between two readings of the same region. */
export function changes(before: Rgb[], after: Rgb[]): number {
  const n = Math.min(before.length, after.length);
  if (!n) return 0;
  let changed = 0;
  for (let i = 0; i < n; i++) {
    const [a, b] = [before[i], after[i]];
    if (
      Math.abs(a[0] - b[0]) + Math.abs(a[1] - b[1]) + Math.abs(a[2] - b[2]) >
      48
    )
      changed++;
  }
  return changed / n;
}

/** How much of the region changes within `ms`: a game moving, a demo playing. */
export async function changedWithin(page: Page, r: Region, ms: number) {
  const before = await colorsOn(page, r);
  await page.waitForTimeout(ms);
  return changes(before, await colorsOn(page, r));
}

/**
 * A finger on the ST's screen, held `ms` and lifted where it landed: the
 * page's phone pad turns it into the ST's left button, held while the finger
 * is down.
 */
export async function fingerOn(
  page: Page,
  cdp: CDPSession,
  at: Point,
  ms = 60,
) {
  const p = await onPage(page, at);
  await cdp.send("Input.dispatchTouchEvent", {
    type: "touchStart",
    touchPoints: [{ x: p.x, y: p.y }],
  });
  await page.waitForTimeout(ms);
  await cdp.send("Input.dispatchTouchEvent", {
    type: "touchEnd",
    touchPoints: [],
  });
}

/**
 * Two taps there, as a finger opens an icon: quick, inside GEM's double-click
 * time (the pad moves the pointer first and presses 200 ms later, both taps
 * alike).
 */
export async function fingerTwiceOn(page: Page, cdp: CDPSession, at: Point) {
  await fingerOn(page, cdp, at);
  await page.waitForTimeout(100);
  await fingerOn(page, cdp, at);
  await page.waitForTimeout(400);
}

/** One of the phone pad's buttons (FIRE, ESC, ENTER, KEYS). */
export const padButton = (page: Page, label: string) =>
  page.locator(".rhc-pad .rhc-btn", { hasText: new RegExp(`^${label}$`, "i") });

/** The phone pad's direction disc. */
export const padDisc = (page: Page) => page.locator(".rhc-pad .rhc-dpad");

/** A finger held on a pad button, or on one side of the disc, for `ms`. */
export async function fingerOnPad(
  page: Page,
  cdp: CDPSession,
  target: "fire" | "esc" | "enter" | "up" | "down" | "left" | "right",
  ms = 200,
) {
  let x: number, y: number;
  if (["up", "down", "left", "right"].includes(target)) {
    const b = (await padDisc(page).boundingBox())!;
    const dx = { left: -1, right: 1, up: 0, down: 0 }[target as "up"];
    const dy = { up: -1, down: 1, left: 0, right: 0 }[target as "up"];
    x = b.x + b.width / 2 + (dx * b.width) / 3;
    y = b.y + b.height / 2 + (dy * b.height) / 3;
  } else {
    const b = (await padButton(page, target).boundingBox())!;
    x = b.x + b.width / 2;
    y = b.y + b.height / 2;
  }
  await cdp.send("Input.dispatchTouchEvent", {
    type: "touchStart",
    touchPoints: [{ x, y }],
  });
  await page.waitForTimeout(ms);
  await cdp.send("Input.dispatchTouchEvent", {
    type: "touchEnd",
    touchPoints: [],
  });
  await page.waitForTimeout(100);
}

/**
 * A program's disk has booted into it: not the desktop, not EmuTOS's white
 * start screen, and drawn in its own colours, four or more (a floppy loading
 * shows one or two on a plain ground).
 */
export async function waitForProgram(page: Page) {
  await expect
    .poll(
      async () => {
        const px = await colorsOn(page, ST_SCREEN);
        const colours = new Set(
          px.map(([r, g, b]) => `${r >> 5},${g >> 5},${b >> 5}`),
        );
        const white =
          px.filter(([r, g, b]) => r + g + b > 600).length / px.length;
        return colours.size >= 4 && greenShare(px) < 0.3 && white < 0.4;
      },
      { timeout: 90_000 },
    )
    .toBe(true);
}

/**
 * A game's title takes its start key a few seconds after it is drawn, while
 * the game still loads: the key is pressed again, as a person would, until
 * `started` holds (by default, a screen far from the title's).
 */
export async function startGame(
  page: Page,
  press: () => Promise<void>,
  started?: () => Promise<boolean>,
) {
  const title = await colorsOn(page, ST_SCREEN);
  const isStarted =
    started ??
    (async () => changes(title, await colorsOn(page, ST_SCREEN)) > 0.05);
  await expect
    .poll(
      async () => {
        await press();
        await page.waitForTimeout(1500);
        return isStarted();
      },
      { timeout: 45_000, intervals: [1000] },
    )
    .toBe(true);
}

/** Frank the Frog is playing: its river (blue) fills the top of the screen. */
export async function frogPlaying(page: Page): Promise<boolean> {
  const px = await colorsOn(page, { x: 0, y: 40, w: 640, h: 40 });
  return px.filter(([r, , b]) => b > 150 && r < 80).length / px.length > 0.5;
}

/** Frank the Frog started with `press` (Space, or the phone pad's FIRE). */
export const startFrog = (page: Page, press: () => Promise<void>) =>
  startGame(page, press, () => frogPlaying(page));

/** Frank the Frog's score, under the road: a hop counts. */
export const FROG_SCORE: Region = { x: 100, y: 324, w: 120, h: 24 };

/**
 * Escape, pressed again until EmuTOS's desktop is back: a game may take the
 * first to leave its play for its title (Frank the Frog), the next to quit.
 */
export async function quitToDesktop(page: Page) {
  await expect
    .poll(
      async () => {
        await holdOn(page, "Escape");
        await page.waitForTimeout(2500);
        return greenShare(await colorsOn(page, DESKTOP));
      },
      { timeout: 30_000, intervals: [500] },
    )
    .toBeGreaterThan(0.4);
  await page.waitForTimeout(1000);
}

/** The share of a region's pixels that pass `test`. */
export async function shareOn(
  page: Page,
  r: Region,
  test: (px: Rgb) => boolean,
): Promise<number> {
  const px = await colorsOn(page, r);
  return px.length ? px.filter(test).length / px.length : 0;
}

/**
 * An icon opened with a double click, as a person does it: the pointer is
 * brought there first and given time to arrive (the ST's pointer follows
 * the mouse frames behind), and the double click is tried again if the
 * screen did not change.
 */
export async function openIcon(
  page: Page,
  at: Point,
  region: Region = DESKTOP,
) {
  await pointOn(page, at);
  await page.waitForTimeout(500);
  const before = await colorsOn(page, region);
  for (let attempt = 0; attempt < 3; attempt++) {
    await doubleClickOn(page, at);
    await page.waitForTimeout(1200);
    if (changes(before, await colorsOn(page, region)) > 0.05) return;
  }
  throw new Error(`the icon at ${at.x},${at.y} did not open`);
}

/** Uranus Lander's fuel bar, top middle: thrust burns it. */
export const URANUS_FUEL: Region = { x: 270, y: 4, w: 200, h: 14 };

/** Nova Defense's points, bottom left: a hit adds to them. */
export const NOVA_SCORE: Region = { x: 84, y: 380, w: 60, h: 18 };

/** Rayoïd's score, bottom left: a rock shot adds to it. */
export const RAYOID_SCORE: Region = { x: 0, y: 384, w: 110, h: 14 };

/** CORE is in its grid: its score bar lit across the top, the title's text gone from the middle. */
export const coreInGrid = async (page: Page) =>
  (await shareOn(
    page,
    { x: 0, y: 0, w: 640, h: 16 },
    ([r, g, b]) => r + g + b > 150,
  )) > 0.05 &&
  (await shareOn(
    page,
    { x: 120, y: 140, w: 400, h: 190 },
    ([r, g, b]) => r + g + b > 150,
  )) < 0.07;

/**
 * Keys pressed in turn until a region changes: a player's moves until they
 * score. `keys` is played round and round, each key held `ms`.
 */
export async function playUntil(
  page: Page,
  region: Region,
  keys: string[],
  ms = 120,
  timeout = 40_000,
) {
  const before = await colorsOn(page, region);
  const end = Date.now() + timeout;
  for (let i = 0; Date.now() < end; i++) {
    await holdOn(page, keys[i % keys.length], ms);
    if (changes(before, await colorsOn(page, region)) > 0.02) return;
  }
  throw new Error(`playing ${keys.join(", ")} changed nothing in the region`);
}

/**
 * Rayoïd from its title to a game: Down to Single player, Return, Return on
 * "I want to play!". Its menus read the arrows as keys (the page turns
 * EstyJS's arrow joystick off for its disk).
 */
export async function startRayoid(
  page: Page,
  press = (key: string) => holdOn(page, key),
  settleMs = 4000,
) {
  // Its title waits a few seconds after it is drawn (`settleMs`, 0 when the
  // caller has already waited).
  await page.waitForTimeout(settleMs);
  const menu: Region = { x: 100, y: 120, w: 440, h: 30 };
  const before = await colorsOn(page, menu);
  await press("ArrowDown");
  await expect
    .poll(async () => changes(before, await colorsOn(page, menu)), {
      timeout: 10_000,
    })
    .toBeGreaterThan(0.02);
  await press("Enter");
  await page.waitForTimeout(2000);
  await press("Enter");
  // The game: black space, the score at the bottom.
  await expect
    .poll(
      async () =>
        (await shareOn(
          page,
          { x: 0, y: 0, w: 640, h: 380 },
          ([r, g, b]) => r + g + b < 60,
        )) > 0.9,
      { timeout: 15_000 },
    )
    .toBe(true);
}
