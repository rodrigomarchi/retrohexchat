/**
 * The ReactOS PC itself, as a person drives it in its tab: the page on the
 * static host (or ../retro-wasm-builder's `make serve`, with REACTOS_PC_BASE),
 * restored at its desktop (800x600); its mouse moved through v86's own bus,
 * one small step at a time (ReactOS takes small steps one pixel each, so the
 * pointer lands where it is sent); its keys sent as a keyboard sends them
 * (Playwright's keys do not reach ReactOS's Start menu); and its screen read
 * as pixels, since a graphical desktop has no text to read.
 *
 * Positions are the PC's own pixels: (0, 0) is the top left of its screen.
 */
import { expect, Page } from "@playwright/test";

export const REACTOS_PC_BASE =
  process.env.REACTOS_PC_BASE ||
  "https://static.retrohexchat.app/arcade/reactos/";

/** Where things are on the PC's desktop, in its own pixels. */
export const DESKTOP = {
  start: { x: 20, y: 588 },
  myComputer: { x: 37, y: 112 },
  // Start menu rows (the menu rises from the Start button).
  programs: { x: 80, y: 324 },
  settings: { x: 80, y: 388 },
  run: { x: 80, y: 484 },
  // Programs ▸ …, the submenu beside it.
  accessories: { x: 265, y: 318 },
  games: { x: 265, y: 354 },
  // Programs ▸ Games ▸ Solitaire, the first row of the games' submenu.
  solitaire: { x: 440, y: 354 },
  // Inside programs maximized (maximizeOnReactos), where they always sit.
  solitaireDeck: { x: 59, y: 120 },
  paintCanvas: { x: 60, y: 100, w: 380, h: 280 },
};

type Point = { x: number; y: number };

const pointers = new WeakMap<Page, Point>();

/** The PC's page, restored at its desktop (window.rhcReactos.ready). */
export async function openReactosPc(page: Page): Promise<Page> {
  pointers.delete(page);
  await page.goto(REACTOS_PC_BASE + "index.html");
  await waitForReactos(page);
  return page;
}

/** A page already on its way to the PC (a tab Open the PC opened): its desktop restored. */
export async function waitForReactos(page: Page) {
  await page.waitForFunction(() => (window as any).rhcReactos, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcReactos.ready);
  // The desktop draws its icons a moment after the state is restored.
  await page.waitForTimeout(2500);
}

/** The PC's mouse moved by (dx, dy) of its pixels, y down, `step` at most per move. */
async function mouseBy(page: Page, dx: number, dy: number, step = 4) {
  await page.evaluate(
    async ([x, y, size]) => {
      // v86's mouse counts y upwards.
      let restX = Math.round(x);
      let restY = -Math.round(y);
      while (restX || restY) {
        const sx = Math.sign(restX) * Math.min(size, Math.abs(restX));
        const sy = Math.sign(restY) * Math.min(size, Math.abs(restY));
        (window as any).rhcReactos.emulator.bus.send("mouse-delta", [sx, sy]);
        restX -= sx;
        restY -= sy;
        await new Promise((resolve) => setTimeout(resolve, 6));
      }
    },
    [dx, dy, step],
  );
}

/** The PC's pointer moved to a point of its screen. */
export async function pointOnReactos(page: Page, to: Point) {
  let at = pointers.get(page);
  if (!at) {
    // Home in the top-left corner first: the pointer stops at the edge
    // however far it is sent.
    await mouseBy(page, -2000, -2000, 50);
    at = { x: 0, y: 0 };
  }
  await mouseBy(page, to.x - at.x, to.y - at.y);
  pointers.set(page, { ...to });
  await page.waitForTimeout(150);
}

async function button(page: Page, down: boolean, which = 0) {
  await page.evaluate(
    ([d, w]) =>
      (window as any).rhcReactos.emulator.bus.send("mouse-click", [
        w === 0 && d,
        w === 1 && d,
        w === 2 && d,
      ]),
    [down, which] as [boolean, number],
  );
}

/** A click at a point of the PC's screen. */
export async function clickOnReactos(page: Page, at: Point) {
  await pointOnReactos(page, at);
  await button(page, true);
  await page.waitForTimeout(80);
  await button(page, false);
}

/** A double-click: both clicks inside the system's double-click time. */
export async function doubleClickOnReactos(page: Page, at: Point) {
  await pointOnReactos(page, at);
  await page.evaluate(async () => {
    const click = (down: boolean) =>
      (window as any).rhcReactos.emulator.bus.send("mouse-click", [
        down,
        false,
        false,
      ]);
    const wait = (ms: number) => new Promise((r) => setTimeout(r, ms));
    click(true);
    await wait(40);
    click(false);
    await wait(80);
    click(true);
    await wait(40);
    click(false);
  });
}

/** The left button held from one point to another, as a stroke of a pen or a card dragged. */
export async function dragOnReactos(page: Page, path: Point[]) {
  await pointOnReactos(page, path[0]);
  await button(page, true);
  await page.waitForTimeout(80);
  for (const point of path.slice(1)) {
    const at = pointers.get(page)!;
    await mouseBy(page, point.x - at.x, point.y - at.y, 2);
    pointers.set(page, { ...point });
  }
  await page.waitForTimeout(80);
  await button(page, false);
}

const CHORDS: Record<string, number[]> = {
  // Win down, R down, R up, Win up: Explorer's Run hotkey.
  "Win+R": [0xe0, 0x5b, 0x13, 0x93, 0xe0, 0xdb],
  Enter: [0x1c, 0x9c],
  Escape: [0x01, 0x81],
  Tab: [0x0f, 0x8f],
  "Alt+F4": [0x38, 0x3e, 0xbe, 0xb8],
  "Alt+Space": [0x38, 0x39, 0xb9, 0xb8],
  "Alt+T": [0x38, 0x14, 0x94, 0xb8],
  "Ctrl+B": [0x1d, 0x30, 0xb0, 0x9d],
  "Ctrl+E": [0x1d, 0x12, 0x92, 0x9d],
  "Ctrl+A": [0x1d, 0x1e, 0x9e, 0x9d],
  F2: [0x3c, 0xbc],
};

/** A key or a chord, as a keyboard sends it. */
export async function pressOnReactos(page: Page, chord: keyof typeof CHORDS) {
  const codes = CHORDS[chord];
  if (!codes) throw new Error(`no chord ${chord}`);
  await page.evaluate(
    (c) => (window as any).rhcReactos.emulator.keyboard_send_scancodes(c),
    codes,
  );
}

/** Text typed on the PC's keyboard, capitals and symbols included. */
export async function typeOnReactos(page: Page, text: string) {
  await page.evaluate(
    (t) => (window as any).rhcReactos.emulator.keyboard_send_text(t),
    text,
  );
}

/** A program started from the Run box: Win+R, its command, Enter. */
export async function runOnReactos(page: Page, command: string) {
  await pressOnReactos(page, "Win+R");
  await expect.poll(() => runBoxOpen(page), { timeout: 15_000 }).toBe(true);
  await typeOnReactos(page, command);
  await page.waitForTimeout(400);
  await pressOnReactos(page, "Enter");
}

/** The program in front maximized (its window menu's Maximize), so its insides sit where they always do. */
export async function maximizeOnReactos(page: Page) {
  await pressOnReactos(page, "Alt+Space");
  await page.waitForTimeout(600);
  await typeOnReactos(page, "x");
  await page.waitForTimeout(1300);
}

type Region = { x: number; y: number; w: number; h: number };

/** The PC's screen in a region: its pixels' average red, green and blue, and how varied they are. */
export async function regionOnReactos(
  page: Page,
  region: Region,
): Promise<{ r: number; g: number; b: number; spread: number }> {
  return page.evaluate(({ x, y, w, h }) => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    const data = canvas.getContext("2d")!.getImageData(x, y, w, h).data;
    let r = 0;
    let g = 0;
    let b = 0;
    const n = data.length / 4;
    for (let i = 0; i < data.length; i += 4) {
      r += data[i];
      g += data[i + 1];
      b += data[i + 2];
    }
    r /= n;
    g /= n;
    b /= n;
    let spread = 0;
    for (let i = 0; i < data.length; i += 4)
      spread +=
        Math.abs(data[i] - r) +
        Math.abs(data[i + 1] - g) +
        Math.abs(data[i + 2] - b);
    return { r, g, b, spread: spread / n };
  }, region);
}

/** How bright a region is, 0–255. */
export async function brightnessOnReactos(page: Page, region: Region) {
  const { r, g, b } = await regionOnReactos(page, region);
  return (r + g + b) / 3;
}

/** The share of a region's pixels that differ from a picture taken before, 0–1. */
export async function changedSince(
  page: Page,
  before: number[],
  region: Region,
): Promise<number> {
  const now = await pixelsOnReactos(page, region);
  let changed = 0;
  for (let i = 0; i < now.length; i += 4)
    if (
      Math.abs(now[i] - before[i]) +
        Math.abs(now[i + 1] - before[i + 1]) +
        Math.abs(now[i + 2] - before[i + 2]) >
      48
    )
      changed++;
  return changed / (now.length / 4);
}

/** A region's raw pixels (RGBA), to compare with later. */
export function pixelsOnReactos(page: Page, region: Region): Promise<number[]> {
  return page.evaluate(({ x, y, w, h }) => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    return Array.from(canvas.getContext("2d")!.getImageData(x, y, w, h).data);
  }, region);
}

/** The taskbar's strip where open programs get their buttons. */
export const TASKBAR_BUTTONS: Region = { x: 46, y: 582, w: 160, h: 12 };

/**
 * Whether a program's button stands on the taskbar: the strip is one flat
 * colour when no program is open, and a button's icon and name vary it.
 */
export async function programOnTaskbar(page: Page): Promise<boolean> {
  return (await regionOnReactos(page, TASKBAR_BUTTONS)).spread > 60;
}

/**
 * The middle of the pure yellow on the screen (WineMine's smiley, the only
 * such yellow on the desktop), or null when there is none.
 */
export function yellowOnReactos(page: Page): Promise<Point | null> {
  return page.evaluate(() => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    const { width, height } = canvas;
    const data = canvas
      .getContext("2d")!
      .getImageData(0, 0, width, height).data;
    let sx = 0;
    let sy = 0;
    let n = 0;
    for (let i = 0; i < data.length; i += 4)
      if (data[i] > 240 && data[i + 1] > 240 && data[i + 2] < 20) {
        const p = i / 4;
        sx += p % width;
        sy += Math.floor(p / width);
        n++;
      }
    return n > 20 ? { x: Math.round(sx / n), y: Math.round(sy / n) } : null;
  });
}

/** Whether the Run box is open: a light dialog over the Start button's corner. */
export async function runBoxOpen(page: Page): Promise<boolean> {
  return (
    (await brightnessOnReactos(page, { x: 20, y: 470, w: 160, h: 40 })) > 150
  );
}

/** The whole screen, for comparing before and after. */
export const SCREEN: Region = { x: 0, y: 0, w: 800, h: 600 };

/**
 * A finger dragged across the PC's screen on a touch screen, by (dx, dy) of
 * the page's pixels: v86 moves the pointer as a touchpad does, by as much as
 * the finger moved, so small steps move it one of the PC's pixels each.
 */
export async function fingerStrokeOnReactos(
  page: Page,
  dx: number,
  dy: number,
  stepPx = 4,
) {
  const box = await page.locator("#screen_container canvas").boundingBox();
  if (!box) throw new Error("the PC's screen is not on the page");
  const cdp = await page.context().newCDPSession(page);
  try {
    let x = box.x + box.width / 2 - dx / 2;
    let y = box.y + box.height / 2 - dy / 2;
    const send = (type: string) =>
      cdp.send("Input.dispatchTouchEvent", {
        type,
        touchPoints: type === "touchEnd" ? [] : [{ x, y, id: 1 }],
      } as never);
    await send("touchStart");
    const steps = Math.ceil(Math.max(Math.abs(dx), Math.abs(dy)) / stepPx);
    for (let i = 0; i < steps; i++) {
      x += dx / steps;
      y += dy / steps;
      await send("touchMove");
      await page.waitForTimeout(10);
    }
    await send("touchEnd");
    await page.waitForTimeout(150);
  } finally {
    await cdp.detach().catch(() => {});
  }
}

/** A tap on the PC's screen: a click where its pointer is. */
export async function fingerTapOnReactos(page: Page) {
  const box = await page.locator("#screen_container canvas").boundingBox();
  if (!box) throw new Error("the PC's screen is not on the page");
  const cdp = await page.context().newCDPSession(page);
  try {
    const at = { x: box.x + box.width / 2, y: box.y + box.height / 2, id: 1 };
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchStart",
      touchPoints: [at],
    });
    await page.waitForTimeout(70);
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
  } finally {
    await cdp.detach().catch(() => {});
  }
}

/**
 * The pointer taken by finger to the Start button: quick strokes down to the
 * corner (the edge stops it, so their speed does not matter), then a nudge
 * in small steps.
 */
export async function fingerToStartOnReactos(page: Page) {
  for (let i = 0; i < 4; i++) await fingerStrokeOnReactos(page, -220, 160, 12);
  await fingerStrokeOnReactos(page, 20, -12);
}

/**
 * The pointer taken by finger from one point of the PC's screen to another
 * (the finger drags as far as the pointer goes), in strokes short enough to
 * fit a phone's screen.
 */
export async function fingerFromToOnReactos(
  page: Page,
  from: Point,
  to: Point,
) {
  let dx = to.x - from.x;
  let dy = to.y - from.y;
  while (dx || dy) {
    const sx = Math.sign(dx) * Math.min(160, Math.abs(dx));
    const sy = Math.sign(dy) * Math.min(160, Math.abs(dy));
    await fingerStrokeOnReactos(page, sx, sy);
    dx -= sx;
    dy -= sy;
  }
}
