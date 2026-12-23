/**
 * The Risc PC itself, as a person drives it in its tab: the page on the
 * static host (or ../retro-wasm-builder's `make serve`, with RISCOS_PC_BASE),
 * RPCEmu-WASM starting RISC OS 5 from its ROM to an 800x600 desktop.
 *
 * Not v86: RPCEmu is a Qt program, and its pointer follows the browser's, so
 * the mouse is the page's own (moved where RISC OS should see it). RPCEmu
 * reads its buttons and keys by polling, so each is held a moment. RISC OS's
 * mouse has three buttons: Select (left), Menu (middle), Adjust (right).
 * Positions are RISC OS's own pixels, (0, 0) its top left; its screen is
 * read from Qt's canvas, inside a shadow root.
 */
import { expect, Page } from "@playwright/test";

export type Point = { x: number; y: number };
export type Region = { x: number; y: number; w: number; h: number };

export const RISCOS_PC_BASE =
  process.env.RISCOS_PC_BASE ||
  "https://static.retrohexchat.app/arcade/riscos/";

/** Where things are on RISC OS's desktop, in its own pixels. */
export const RISC = {
  // The icon bar along the bottom.
  bar: {
    cd: { x: 27, y: 565 },
    hostfs: { x: 77, y: 565 },
    apps: { x: 210, y: 565 },
    display: { x: 723, y: 565 },
    logo: { x: 770, y: 565 },
  },
  // HostFS's root window, the first window opened (it opens at the left).
  root: {
    boot: { x: 47, y: 140 },
    apps: { x: 141, y: 140 },
    diversions: { x: 236, y: 140 },
    documents: { x: 330, y: 140 },
    utilities: { x: 236, y: 200 },
  },
  // Diversions, opened from the root window.
  diversions: {
    blocks: { x: 55, y: 155 },
    meteors: { x: 55, y: 218 },
    minehunt: { x: 152, y: 218 },
    patience: { x: 245, y: 218 },
    puzzle: { x: 340, y: 218 },
  },
  // Documents, opened from the root window; then UserGuide, then DrawTutor.
  documents: { music: { x: 57, y: 160 }, userGuide: { x: 150, y: 160 } },
  userGuide: { drawTutor: { x: 68, y: 175 }, paintTutor: { x: 160, y: 175 } },
  drawTutor: { lakeView: { x: 170, y: 190 }, map: { x: 265, y: 190 } },
};

/** RISC OS's whole screen, and its icon bar. */
export const RISCOS_SCREEN: Region = { x: 0, y: 0, w: 800, h: 600 };
export const ICON_BAR: Region = { x: 0, y: 535, w: 800, h: 65 };
/** The desktop above the icon bar. */
export const DESKTOP: Region = { x: 0, y: 0, w: 800, h: 530 };

/** RPCEmu's window: its menu bar, 24 px, over RISC OS's 800x600. */
const WINDOW = { w: 800, h: 624, menuBar: 24 };

/** The Risc PC's page, started from its ROM to its desktop. */
export async function openRiscosPc(page: Page): Promise<Page> {
  await page.goto(RISCOS_PC_BASE + "index.html");
  await waitForRiscos(page);
  return page;
}

/**
 * A page already on its way to the Risc PC: resolves once RISC OS's desktop is
 * up (its icon bar drawn) and has settled. The page reloads itself once, the
 * first time, for the cross-origin isolation RPCEmu's threads need.
 */
export async function waitForRiscos(page: Page, settleMs = 3000) {
  for (;;) {
    try {
      await page.waitForFunction(
        () => window.crossOriginIsolated && (window as any).rhcRiscos,
        null,
        { timeout: 90_000 },
      );
      await page.evaluate(() => (window as any).rhcRiscos.ready);
      break;
    } catch (error) {
      if (!/destroyed|navigat/i.test(String(error))) throw error;
    }
  }
  // The icon bar is a light grey strip; until the desktop, the screen is black.
  await expect
    .poll(async () => (await brightnessOn(page, ICON_BAR)) > 180, {
      timeout: 60_000,
    })
    .toBe(true);
  await page.waitForTimeout(settleMs);
}

/** Where RISC OS's (0, 0) is on the page, in the page's CSS pixels. */
async function origin(page: Page): Promise<Point> {
  return page.evaluate((win) => {
    const box = document.getElementById("screen")!.getBoundingClientRect();
    return {
      x: box.x + (box.width - win.w) / 2,
      y: box.y + (box.height - win.h) / 2 + win.menuBar,
    };
  }, WINDOW);
}

/** A point of RISC OS's screen, on the page. */
export async function onPage(page: Page, at: Point): Promise<Point> {
  const o = await origin(page);
  return { x: o.x + at.x, y: o.y + at.y };
}

/** The pointer moved to a point of RISC OS's screen, as a hand moves a mouse. */
export async function pointOn(page: Page, at: Point, steps = 12) {
  const p = await onPage(page, at);
  await page.mouse.move(p.x, p.y, { steps });
  // RPCEmu follows the pointer a frame or two behind.
  await page.waitForTimeout(250);
}

type Button = "left" | "middle" | "right";

/** A click there, its button held a moment for RPCEmu to see it. */
export async function clickOn(page: Page, at: Point, button: Button = "left") {
  await pointOn(page, at);
  await page.mouse.down({ button });
  await page.waitForTimeout(150);
  await page.mouse.up({ button });
  await page.waitForTimeout(300);
}

/** A double click there: two held clicks, inside RISC OS's double-click time. */
export async function doubleClickOn(page: Page, at: Point) {
  await pointOn(page, at);
  for (let i = 0; i < 2; i++) {
    await page.mouse.down();
    await page.waitForTimeout(80);
    await page.mouse.up();
    await page.waitForTimeout(80);
  }
  await page.waitForTimeout(300);
}

/** The middle button there: the menu of whatever is under the pointer. */
export const menuOn = (page: Page, at: Point) => clickOn(page, at, "middle");

/** A key held a moment (Playwright's key name), for RPCEmu to see it. */
export async function holdOn(page: Page, key: string, ms = 120) {
  await page.keyboard.down(key);
  await page.waitForTimeout(ms);
  await page.keyboard.up(key);
  await page.waitForTimeout(60);
}

/** The region's pixels, grey, read from Qt's canvas (RISC OS's own pixels). */
export async function pixelsOn(page: Page, r: Region): Promise<number[]> {
  return page.evaluate(
    ([region, win]) => {
      const screen = document.getElementById("screen")!;
      const canvas = screen.shadowRoot!.querySelector(
        "canvas.qt-window-content",
      ) as HTMLCanvasElement;
      const box = canvas.getBoundingClientRect();
      const scale = canvas.width / box.width;
      const ox = (box.width - win.w) / 2;
      const oy = (box.height - win.h) / 2 + win.menuBar;
      const w = Math.round(region.w * scale);
      const h = Math.round(region.h * scale);
      const data = canvas
        .getContext("2d")!
        .getImageData(
          Math.round((ox + region.x) * scale),
          Math.round((oy + region.y) * scale),
          w,
          h,
        ).data;
      const out: number[] = [];
      // Every fourth of RISC OS's pixels, in rows four apart: enough to see a change.
      for (let y = 0; y < region.h; y += 4)
        for (let x = 0; x < region.w; x += 4) {
          const i =
            (Math.min(h - 1, Math.round(y * scale)) * w +
              Math.min(w - 1, Math.round(x * scale))) *
            4;
          out.push((data[i] + data[i + 1] + data[i + 2]) / 3);
        }
      return out;
    },
    [r, WINDOW] as const,
  );
}

/** The region's mean brightness, 0 (black) to 255 (white). */
export async function brightnessOn(page: Page, r: Region): Promise<number> {
  const px = await pixelsOn(page, r);
  return px.length ? px.reduce((a, b) => a + b, 0) / px.length : 0;
}

/** The share, 0 to 1, of the region's pixels that differ from `before`. */
export async function changedSince(
  page: Page,
  before: number[],
  r: Region,
): Promise<number> {
  const now = await pixelsOn(page, r);
  let changed = 0;
  for (let i = 0; i < now.length; i++)
    if (Math.abs(now[i] - (before[i] ?? 0)) > 24) changed++;
  return now.length ? changed / now.length : 0;
}

/** Resolves once the region has changed by more than `share` since `before`. */
export async function changes(
  page: Page,
  before: number[],
  r: Region,
  share = 0.05,
  timeout = 20_000,
) {
  await expect
    .poll(async () => (await changedSince(page, before, r)) > share, {
      timeout,
    })
    .toBe(true);
}

/**
 * A program opened from a Filer window: a double click on it, then its
 * icon on the icon bar clicked when it waits there (most RISC OS programs
 * start as an icon). `opensItself` for one that opens its window at once.
 */
export async function openFromFiler(
  page: Page,
  at: Point,
  opensItself = false,
) {
  const bar = await pixelsOn(page, ICON_BAR);
  const desktop = await pixelsOn(page, DESKTOP);
  await doubleClickOn(page, at);
  if (opensItself) {
    await changes(page, desktop, DESKTOP, 0.1);
    return;
  }
  // An icon is a small part of the bar.
  await changes(page, bar, ICON_BAR, 0.003);
  const x = await newIconX(page, bar);
  await clickOn(page, { x, y: 565 });
}

/** The x of the icon a program just added to the icon bar. */
async function newIconX(page: Page, before: number[]): Promise<number> {
  const now = await pixelsOn(page, ICON_BAR);
  // pixelsOn samples every 4th of RISC OS's pixels, row by row.
  const cols = Math.ceil(ICON_BAR.w / 4);
  const changedIn: number[] = [];
  for (let i = 0; i < now.length; i++)
    if (Math.abs(now[i] - before[i]) > 24) changedIn.push((i % cols) * 4);
  if (!changedIn.length) throw new Error("no new icon on the icon bar");
  const xs = changedIn.sort((a, b) => a - b);
  return xs[Math.floor(xs.length / 2)];
}

/**
 * A finger on RISC OS's screen, on a phone: it lands where it touches (the
 * page is laid out wide enough for the whole screen). Held `ms`: a short
 * touch is a tap (a click), one held still past half a second opens a menu.
 */
export async function fingerOn(page: Page, at: Point, ms = 80) {
  const p = await onPage(page, at);
  const cdp = await page.context().newCDPSession(page);
  try {
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchStart",
      touchPoints: [{ x: p.x, y: p.y, id: 1 }],
    });
    await page.waitForTimeout(ms);
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
    // A tap's click is sent as the finger lifts, held a moment.
    await page.waitForTimeout(400);
  } finally {
    await cdp.detach().catch(() => {});
  }
}

/** A tap, then another: RISC OS's double click. */
export async function fingerTwiceOn(page: Page, at: Point) {
  await fingerOn(page, at);
  await fingerOn(page, at);
}
