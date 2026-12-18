/**
 * A graphical PC on v86 (ReactOS, KolibriOS, Damn Small Linux), driven in its
 * tab as a person drives it: its mouse moved through v86's own bus, one small
 * step at a time (the systems take small steps one pixel each, so the pointer
 * lands where it is sent); its keys sent as a keyboard sends them; its screen
 * read as pixels, since a graphical desktop has no text to read; and, on a
 * touch screen, a finger dragged as on a touchpad and a tap that clicks.
 *
 * Each system's own helper (`reactosPc.ts`, `kolibriosPc.ts`) knows where
 * its things are; positions are the PC's own pixels, (0, 0) its top left.
 */
import { Page } from "@playwright/test";

export type Point = { x: number; y: number };
export type Region = { x: number; y: number; w: number; h: number };

const pointers = new WeakMap<Page, Point>();

/**
 * Resolves once the page's PC (`window[global]`, e.g. rhcReactos) is running,
 * and makes its emulator the one these helpers drive. A reload (Restart)
 * needs this again.
 */
export async function waitForV86(page: Page, global: string) {
  pointers.delete(page);
  await page.waitForFunction((g) => (window as any)[g], global, {
    timeout: 60_000,
  });
  await page.evaluate(async (g) => {
    const pc = (window as any)[g];
    await pc.ready;
    (window as any).__v86 = pc.emulator;
  }, global);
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
        (window as any).__v86.bus.send("mouse-delta", [sx, sy]);
        restX -= sx;
        restY -= sy;
        await new Promise((resolve) => setTimeout(resolve, 6));
      }
    },
    [dx, dy, step],
  );
}

/** The PC's pointer moved to a point of its screen. */
export async function pointOn(page: Page, to: Point) {
  let at = pointers.get(page);
  if (!at) {
    // Home in the top-left corner first: the pointer stops at the edge
    // however far it is sent.
    await mouseBy(page, -4000, -4000, 50);
    at = { x: 0, y: 0 };
  }
  await mouseBy(page, to.x - at.x, to.y - at.y);
  pointers.set(page, { ...to });
  await page.waitForTimeout(150);
}

async function button(page: Page, down: boolean) {
  await page.evaluate(
    (d) => (window as any).__v86.bus.send("mouse-click", [d, false, false]),
    down,
  );
}

/** A click at a point of the PC's screen. */
export async function clickOn(page: Page, at: Point) {
  await pointOn(page, at);
  await button(page, true);
  await page.waitForTimeout(80);
  await button(page, false);
}

/** A click of the right button at a point of the PC's screen. */
export async function rightClickOn(page: Page, at: Point) {
  await pointOn(page, at);
  const right = (down: boolean) =>
    page.evaluate(
      (d) => (window as any).__v86.bus.send("mouse-click", [false, false, d]),
      down,
    );
  await right(true);
  await page.waitForTimeout(80);
  await right(false);
}

/** A double-click: both clicks inside the system's double-click time. */
export async function doubleClickOn(page: Page, at: Point) {
  await pointOn(page, at);
  await page.evaluate(async () => {
    const click = (down: boolean) =>
      (window as any).__v86.bus.send("mouse-click", [down, false, false]);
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
export async function dragOn(page: Page, path: Point[]) {
  await pointOn(page, path[0]);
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

/** Keys and chords, as a keyboard sends them (scancode set 1). */
export const CHORDS: Record<string, number[]> = {
  // Win down, R down, R up, Win up: the Run box's hotkey.
  "Win+R": [0xe0, 0x5b, 0x13, 0x93, 0xe0, 0xdb],
  Enter: [0x1c, 0x9c],
  Escape: [0x01, 0x81],
  Tab: [0x0f, 0x8f],
  Space: [0x39, 0xb9],
  ArrowUp: [0xe0, 0x48, 0xe0, 0xc8],
  ArrowDown: [0xe0, 0x50, 0xe0, 0xd0],
  ArrowLeft: [0xe0, 0x4b, 0xe0, 0xcb],
  ArrowRight: [0xe0, 0x4d, 0xe0, 0xcd],
  "Alt+F4": [0x38, 0x3e, 0xbe, 0xb8],
  "Alt+Tab": [0x38, 0x0f, 0x8f, 0xb8],
  "Alt+Space": [0x38, 0x39, 0xb9, 0xb8],
  "Alt+T": [0x38, 0x14, 0x94, 0xb8],
  "Ctrl+B": [0x1d, 0x30, 0xb0, 0x9d],
  "Ctrl+E": [0x1d, 0x12, 0x92, 0x9d],
  "Ctrl+A": [0x1d, 0x1e, 0x9e, 0x9d],
  F2: [0x3c, 0xbc],
  F1: [0x3b, 0xbb],
  Backspace: [0x0e, 0x8e],
  "Alt+F1": [0x38, 0x3b, 0xbb, 0xb8],
  // DSL's window manager opens a terminal on Ctrl+Alt+Enter.
  "Ctrl+Alt+Enter": [0x1d, 0x38, 0x1c, 0x9c, 0xb8, 0x9d],
  "Ctrl+Z": [0x1d, 0x2c, 0xac, 0x9d],
  "Ctrl+N": [0x1d, 0x31, 0xb1, 0x9d],
  "Ctrl+I": [0x1d, 0x17, 0x97, 0x9d],
  "Ctrl+F": [0x1d, 0x21, 0xa1, 0x9d],
};

/** A key or a chord, as a keyboard sends it. */
export async function pressOn(page: Page, chord: string) {
  const codes = CHORDS[chord];
  if (!codes) throw new Error(`no chord ${chord}`);
  await page.evaluate(
    (c) => (window as any).__v86.keyboard_send_scancodes(c),
    codes,
  );
}

/**
 * A key or a chord held: each scancode sent on its own, `gapMs` apart, for a
 * system that reads its hotkeys by polling (KolibriOS's @TASKBAR) and misses
 * a press and release sent together.
 */
export async function holdOn(page: Page, chord: string, gapMs = 150) {
  const codes = CHORDS[chord];
  if (!codes) throw new Error(`no chord ${chord}`);
  // Extended keys (0xe0 …) travel as one pair.
  const groups: number[][] = [];
  for (let i = 0; i < codes.length; i++)
    groups.push(codes[i] === 0xe0 ? [codes[i], codes[++i]] : [codes[i]]);
  for (const group of groups) {
    await page.evaluate(
      (c) => (window as any).__v86.keyboard_send_scancodes(c),
      group,
    );
    await page.waitForTimeout(gapMs);
  }
}

/** Text typed on the PC's keyboard, capitals and symbols included. */
export async function typeOn(page: Page, text: string) {
  await page.evaluate((t) => (window as any).__v86.keyboard_send_text(t), text);
}

/** The PC's screen in a region: its pixels' average red, green and blue, and how varied they are. */
export async function regionOn(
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
export async function brightnessOn(page: Page, region: Region) {
  const { r, g, b } = await regionOn(page, region);
  return (r + g + b) / 3;
}

/** A region's raw pixels (RGBA), to compare with later. */
export function pixelsOn(page: Page, region: Region): Promise<number[]> {
  return page.evaluate(({ x, y, w, h }) => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    return Array.from(canvas.getContext("2d")!.getImageData(x, y, w, h).data);
  }, region);
}

/** The share of a region's pixels that differ from a picture taken before, 0–1. */
export async function changedSince(
  page: Page,
  before: number[],
  region: Region,
): Promise<number> {
  const now = await pixelsOn(page, region);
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

/**
 * A finger dragged across the PC's screen on a touch screen, by (dx, dy) of
 * the page's pixels: v86 moves the pointer as a touchpad does, by as much as
 * the finger moved, so small steps move it one of the PC's pixels each.
 */
export async function fingerStroke(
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

/**
 * A tap on the PC's screen: a click where its pointer is. A system that
 * reads its mouse by polling (KolibriOS) misses a press shorter than its
 * poll: `holdMs` keeps the finger down that long.
 */
export async function fingerTap(page: Page, holdMs = 70) {
  const box = await page.locator("#screen_container canvas").boundingBox();
  if (!box) throw new Error("the PC's screen is not on the page");
  const cdp = await page.context().newCDPSession(page);
  try {
    const at = { x: box.x + box.width / 2, y: box.y + box.height / 2, id: 1 };
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchStart",
      touchPoints: [at],
    });
    await page.waitForTimeout(holdMs);
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
  } finally {
    await cdp.detach().catch(() => {});
  }
}

/**
 * The pointer taken by finger to the screen's bottom-left corner, then
 * nudged to `at`: quick strokes to the corner (the edge stops it, so their
 * speed does not matter), then small steps.
 */
export async function fingerToCornerThen(
  page: Page,
  at: { dx: number; dy: number },
  strokes = 4,
) {
  for (let i = 0; i < strokes; i++) await fingerStroke(page, -220, 160, 12);
  await fingerStroke(page, at.dx, at.dy);
}

/**
 * The pointer taken by finger from one point of the PC's screen to another
 * (the finger drags as far as the pointer goes), in strokes short enough to
 * fit a phone's screen.
 */
export async function fingerFromTo(page: Page, from: Point, to: Point) {
  let dx = to.x - from.x;
  let dy = to.y - from.y;
  while (dx || dy) {
    const sx = Math.sign(dx) * Math.min(160, Math.abs(dx));
    const sy = Math.sign(dy) * Math.min(160, Math.abs(dy));
    await fingerStroke(page, sx, sy);
    dx -= sx;
    dy -= sy;
  }
}
