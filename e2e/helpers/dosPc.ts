/**
 * The DOS Prompt's PC itself, as a person drives it in its tab: the page on
 * the static host (or ../retro-wasm-builder's `make serve`, with DOS_PC_BASE),
 * its text screen read row by row, keys typed through v86's own keyboard
 * (scancodes, as a keyboard sends them: some programs never see
 * keyboard_send_text) and the PS/2 mouse moved in small steps (CTMOUSE speeds
 * a large one up).
 */
import { expect, Page } from "@playwright/test";

export const DOS_PC_BASE =
  process.env.DOS_PC_BASE || "https://static.retrohexchat.app/arcade/freedos/";

/** The PC's page, booted to its prompt (window.rhcDos.ready). */
export async function openDosPc(
  page: Page,
  { embed = false } = {},
): Promise<Page> {
  await page.goto(DOS_PC_BASE + "index.html" + (embed ? "?embed=1" : ""));
  await page.waitForFunction(() => (window as any).rhcDos, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcDos.ready);
  return page;
}

/** The text screen, its rows without trailing blanks. */
export function screenRows(page: Page): Promise<string[]> {
  return page.evaluate(() =>
    (window as any).rhcDos.emulator.screen_adapter
      .get_text_screen()
      .map((row: string) => row.trimEnd()),
  );
}

export async function screenText(page: Page): Promise<string> {
  return (await screenRows(page)).join("\n");
}

const SCAN: Record<string, [number, boolean]> = {};
"1234567890-=".split("").forEach((k, i) => (SCAN[k] = [0x02 + i, false]));
"qwertyuiop[]".split("").forEach((k, i) => (SCAN[k] = [0x10 + i, false]));
"asdfghjkl;'".split("").forEach((k, i) => (SCAN[k] = [0x1e + i, false]));
"zxcvbnm,./".split("").forEach((k, i) => (SCAN[k] = [0x2c + i, false]));
"!@#$%^&*()_+".split("").forEach((k, i) => (SCAN[k] = [0x02 + i, true]));
Object.assign(SCAN, {
  ":": [0x27, true],
  "{": [0x1a, true],
  "}": [0x1b, true],
  "|": [0x2b, true],
  "~": [0x29, true],
  "`": [0x29, false],
  '"': [0x28, true],
  "<": [0x33, true],
  ">": [0x34, true],
  "?": [0x35, true],
  "\\": [0x2b, false],
  " ": [0x39, false],
  "\n": [0x1c, false],
});

async function scancodes(page: Page, codes: number[]) {
  await page.evaluate(
    (c) => (window as any).rhcDos.emulator.keyboard_send_scancodes(c, 30),
    codes,
  );
}

/** Text typed key by key, Shift for capitals and symbols, as a person types. */
export async function typeOnPc(page: Page, text: string, gapMs = 40) {
  for (const ch of text) {
    const lower = ch.toLowerCase();
    const [code, shifted] = SCAN[ch] ?? SCAN[lower] ?? [0, false];
    if (!code) throw new Error(`no key for ${JSON.stringify(ch)}`);
    const shift = shifted || (ch !== lower && /[A-Z]/.test(ch));
    await scancodes(
      page,
      shift ? [0x2a, code, code | 0x80, 0xaa] : [code, code | 0x80],
    );
    await page.waitForTimeout(gapMs);
  }
}

const SHIFT_HOLD_MS = 150;

/**
 * Text typed with the page's own keyboard, as a phone's keyboard types (one
 * character apart, slowly enough to film). Playwright types a symbol on a
 * shifted key, such as _, without Shift; a phone's keyboard sends Shift with
 * it, and so does this.
 */
export async function typeOnPhone(page: Page, text: string, gapMs = 80) {
  const SHIFTED: Record<string, string> = { _: "Minus" };
  for (const ch of text) {
    if (SHIFTED[ch]) {
      // The PC takes key bytes a gap apart: Shift is held long enough to
      // reach it before the key, and let go only after.
      await page.keyboard.down("Shift");
      await page.waitForTimeout(SHIFT_HOLD_MS);
      await page.keyboard.press(SHIFTED[ch]);
      await page.waitForTimeout(SHIFT_HOLD_MS);
      await page.keyboard.up("Shift");
    } else if (ch === "\n") await page.keyboard.press("Enter");
    else await page.keyboard.type(ch);
    await page.waitForTimeout(gapMs);
  }
}

const KEYS: Record<string, number[]> = {
  Enter: [0x1c, 0x9c],
  Escape: [0x01, 0x81],
  Space: [0x39, 0xb9],
  ArrowDown: [0xe0, 0x50, 0xe0, 0xd0],
  ArrowUp: [0xe0, 0x48, 0xe0, 0xc8],
  ArrowLeft: [0xe0, 0x4b, 0xe0, 0xcb],
  ArrowRight: [0xe0, 0x4d, 0xe0, 0xcd],
  Tab: [0x0f, 0x8f],
  F1: [0x3b, 0xbb],
  F2: [0x3c, 0xbc],
  F3: [0x3d, 0xbd],
  F6: [0x40, 0xc0],
  F9: [0x43, 0xc3],
  F10: [0x44, 0xc4],
  Alt: [0x38, 0xb8],
  "Ctrl+F9": [0x1d, 0x43, 0xc3, 0x9d],
  "Alt+F5": [0x38, 0x3f, 0xbf, 0xb8],
  "Alt+X": [0x38, 0x2d, 0xad, 0xb8],
  "Alt+Q": [0x38, 0x10, 0x90, 0xb8],
  "Alt+F": [0x38, 0x21, 0xa1, 0xb8],
  "Ctrl+Q": [0x1d, 0x10, 0x90, 0x9d],
};

/** A key, or a chord such as Alt+X. */
export async function pressOnPc(page: Page, key: keyof typeof KEYS | string) {
  const codes = KEYS[key];
  if (!codes) throw new Error(`no key ${key}`);
  await scancodes(page, codes);
}

/** A command typed at the prompt; resolves once the prompt is back. */
export async function commandOnPc(page: Page, line: string, timeout = 30_000) {
  await typeOnPc(page, line + "\n");
  await promptBack(page, timeout);
}

/** Resolves once the last line of the screen is a prompt (C:\GAMES>). */
export async function promptBack(page: Page, timeout = 30_000) {
  await expect
    .poll(
      async () =>
        ((await screenRows(page)).filter((r) => r).pop() || "").trim(),
      { timeout },
    )
    .toMatch(/^[A-Z]:\\[^>]*>$/);
}

// CTMOUSE's text-mode pointer: 8 mickeys a column and 16 a row (a cell is
// 8x8 of its virtual pixels, two mickeys a pixel down), as long as each step
// stays small (a large one is accelerated). Steps are whole mickeys: a
// fraction is dropped on the way and the pointer ends a row off. From the
// corner, the pointer reads half a cell further than the mickeys sent, so a
// cell is aimed at a couple of mickeys past its top-left corner.
const MICKEYS_PER_COLUMN = 8;
const MICKEYS_PER_ROW = 16;
const AIM = 2;

/** The PC's mouse moved by whole mickeys, a step of at most `size` an axis (y up). */
export async function mouseDelta(page: Page, dx: number, dy: number, step = 4) {
  // In the page, step by step: a call per step costs a round trip each.
  await page.evaluate(
    async ([x, y, size]) => {
      let restX = Math.round(x);
      let restY = Math.round(y);
      while (restX || restY) {
        const sx = Math.sign(restX) * Math.min(size, Math.abs(restX));
        const sy = Math.sign(restY) * Math.min(size, Math.abs(restY));
        (window as any).rhcDos.emulator.bus.send("mouse-delta", [sx, sy]);
        restX -= sx;
        restY -= sy;
        await new Promise((resolve) => setTimeout(resolve, 4));
      }
    },
    [dx, dy, step],
  );
}

/** The PC's mouse pointer moved onto a text cell (column, row from 0) and clicked. */
export async function clickCellOnPc(page: Page, column: number, row: number) {
  // To the top-left corner first, wherever the pointer was: large steps,
  // since the pointer stops at the edge however fast it goes.
  await mouseDelta(page, -800, 800, 80);
  await mouseDelta(
    page,
    column * MICKEYS_PER_COLUMN + AIM,
    -(row * MICKEYS_PER_ROW + AIM),
  );
  await page.waitForTimeout(300);
  const send = (down: boolean) =>
    page.evaluate(
      (d) =>
        (window as any).rhcDos.emulator.bus.send("mouse-click", [
          d,
          false,
          false,
        ]),
      down,
    );
  await send(true);
  await page.waitForTimeout(120);
  await send(false);
}

/** Where a text first appears on the screen, as a cell (column, row). */
export async function findOnPc(
  page: Page,
  text: string,
): Promise<{ column: number; row: number }> {
  const rows = await screenRows(page);
  for (let row = 0; row < rows.length; row++) {
    const column = rows[row].indexOf(text);
    if (column >= 0) return { column, row };
  }
  throw new Error(`${text} is not on the PC's screen`);
}

// In a graphics mode (OpenGEM's 640x480), CTMOUSE moves the pointer a pixel a
// mickey. The pointer's place is kept per page, so a move goes straight from
// where it is, as a hand would; the first move starts from the top-left corner.
const pointers = new WeakMap<Page, { x: number; y: number }>();

/** The PC's pointer moved onto a pixel of a graphics screen. */
export async function pointAtPixel(page: Page, x: number, y: number) {
  let at = pointers.get(page);
  if (!at) {
    // To the corner along the left edge, then down it: a diagonal would pass
    // over the menu bar, and OpenGEM drops a menu down under a passing pointer.
    await mouseDelta(page, -3000, 0, 80);
    await mouseDelta(page, 0, 3000, 80);
    await mouseDelta(page, 0, -y);
    at = { x: 0, y };
  }
  await mouseDelta(page, x - at.x, -(y - at.y));
  pointers.set(page, { x, y });
  // A program reads the pointer between clicks: let it settle first.
  await page.waitForTimeout(700);
}

/** A click (or a double-click) of the PC's left button where the pointer is. */
export async function clickOnPc(page: Page, { double = false } = {}) {
  const send = (down: boolean) =>
    page.evaluate(
      (d) =>
        (window as any).rhcDos.emulator.bus.send("mouse-click", [
          d,
          false,
          false,
        ]),
      down,
    );
  for (let i = 0; i < (double ? 2 : 1); i++) {
    await send(true);
    await page.waitForTimeout(40);
    await send(false);
    await page.waitForTimeout(40);
  }
}

/** How many pixels of a colour family a graphics screen has (OpenGEM's red bars). */
export function redPixelsOnPc(page: Page): Promise<number> {
  return page.evaluate(() => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    const d = canvas
      .getContext("2d")!
      .getImageData(0, 0, canvas.width, canvas.height).data;
    let n = 0;
    for (let i = 0; i < d.length; i += 4)
      if (d[i] > 150 && d[i + 1] < 60 && d[i + 2] < 60) n++;
    return n;
  });
}

// OpenGEM's desktop, in its 640x480 pixels.
export const GEM = {
  empty: [300, 300],
  driveC: [596, 131],
  // The full box of the C drive's window where it opens (lower left).
  fullBox: [533, 328],
  // README.TXT in the window once it fills the screen, and the viewer's close box.
  readme: [537, 115],
  viewerClose: [9, 65],
  // The File menu's title on the bar, and its Quit item once it drops down.
  fileMenu: [40, 9],
  quit: [40, 187],
} as const;

/**
 * The PC's mouse moved slowly, two mickeys a step: a program that redraws
 * as it goes (GrafX2) drops a fast move's steps.
 */
export async function slowMouseDelta(page: Page, dx: number, dy: number) {
  await page.evaluate(
    async ([x, y]) => {
      let restX = Math.round(x);
      let restY = Math.round(y);
      while (restX || restY) {
        const sx = Math.sign(restX) * Math.min(2, Math.abs(restX));
        const sy = Math.sign(restY) * Math.min(2, Math.abs(restY));
        (window as any).rhcDos.emulator.bus.send("mouse-delta", [sx, sy]);
        restX -= sx;
        restY -= sy;
        await new Promise((resolve) => setTimeout(resolve, 12));
      }
    },
    [dx, dy],
  );
}

/** The PC's left button pressed or let go, for a drag. */
export function buttonOnPc(page: Page, down: boolean) {
  return page.evaluate(
    (d) =>
      (window as any).rhcDos.emulator.bus.send("mouse-click", [
        d,
        false,
        false,
      ]),
    down,
  );
}

// GrafX2 (320x200): about 2.85 mickeys a pixel across and 5.65 down, but not
// evenly, so a click on a small target is aimed by looking (aimInGraphics).
export const GRAFX2_MICKEYS = { x: 2.85, y: 5.65 };

/**
 * The pointer of a graphics screen brought onto a pixel by looking where it
 * is: the pixels that change when it is nudged and brought back, then a
 * correction, a few times over.
 */
export async function aimInGraphics(
  page: Page,
  x: number,
  y: number,
  mickeys = GRAFX2_MICKEYS,
  // How close is close enough, in pixels: a palette cell is about eight wide.
  tolerance = 1.5,
) {
  // Inside the page: two pictures, the pointer nudged between them, and only
  // the box of what changed comes back (a whole picture each way is slow).
  const where = () =>
    page.evaluate(async () => {
      const c = document.querySelector(
        "#screen_container canvas",
      ) as HTMLCanvasElement;
      const bus = (window as any).rhcDos.emulator.bus;
      const picture = () =>
        c.getContext("2d")!.getImageData(0, 0, c.width, c.height).data;
      const nudge = async (dx: number) => {
        for (let i = 0; i < 4; i++) {
          bus.send("mouse-delta", [dx, 0]);
          await new Promise((r) => setTimeout(r, 12));
        }
        await new Promise((r) => setTimeout(r, 250));
      };
      const a = picture();
      await nudge(2);
      const b = picture();
      await nudge(-2);
      let minX = Infinity,
        minY = Infinity,
        maxX = -1,
        maxY = -1;
      for (let i = 0; i < a.length; i += 4) {
        const changed =
          Math.abs(a[i] - b[i]) +
            Math.abs(a[i + 1] - b[i + 1]) +
            Math.abs(a[i + 2] - b[i + 2]) >
          60;
        if (!changed) continue;
        const x = (i / 4) % c.width;
        const y = Math.floor(i / 4 / c.width);
        minX = Math.min(minX, x);
        maxX = Math.max(maxX, x);
        minY = Math.min(minY, y);
        maxY = Math.max(maxY, y);
      }
      return maxX < 0 ? null : [(minX + maxX) / 2 - 1, (minY + maxY) / 2];
    });
  for (let n = 0; n < 6; n++) {
    const at = await where();
    if (!at) {
      await slowMouseDelta(page, 20, -20);
      continue;
    }
    const dx = x - at[0];
    const dy = y - at[1];
    if (Math.abs(dx) < tolerance && Math.abs(dy) < tolerance) return;
    await slowMouseDelta(page, dx * mickeys.x, -dy * mickeys.y);
    await page.waitForTimeout(250);
  }
}

/**
 * The shares of the graphics picture in stone greys and in warm straw and
 * torch colours (red well above green, little blue). Lure of the Temptress's
 * dungeon cell has both (about 0.13 and 0.02); its logos and story pages lack
 * the stone.
 */
export function stoneAndStrawOnPc(
  page: Page,
): Promise<{ grey: number; warm: number }> {
  return page.evaluate(() => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    const { data } = canvas
      .getContext("2d")!
      .getImageData(0, 0, canvas.width, canvas.height);
    let grey = 0;
    let warm = 0;
    for (let i = 0; i < data.length; i += 4) {
      const [r, g, b] = [data[i], data[i + 1], data[i + 2]];
      if (r > 120 && r > g + 40 && g > 50 && b < 70) warm++;
      else if (
        Math.abs(r - g) < 12 &&
        Math.abs(g - b) < 12 &&
        r > 40 &&
        r < 170
      )
        grey++;
    }
    const n = data.length / 4;
    return { grey: grey / n, warm: warm / n };
  });
}

/** True while Lure's dungeon cell is on the screen (stone walls, straw). */
export async function lureCellShown(page: Page): Promise<boolean> {
  const { grey, warm } = await stoneAndStrawOnPc(page);
  return grey > 0.09 && warm > 0.008;
}

/**
 * Lure of the Temptress, started and its opening skipped: clicks do not turn
 * its pages (it plays by itself for minutes); Esc skips a part of it (the
 * logos, then the story), so it is pressed until Diermot's cell is shown.
 */
export async function lureCell(page: Page) {
  await typeOnPc(page, "LURE\n");
  await expect
    .poll(
      () =>
        page.evaluate(
          () =>
            getComputedStyle(
              document.querySelector("#screen_container canvas") as HTMLElement,
            ).display !== "none",
        ),
      { timeout: 30_000 },
    )
    .toBe(true);
  for (let tries = 0; tries < 15; tries++) {
    await page.waitForTimeout(6_000);
    if (await lureCellShown(page)) return;
    await pressOnPc(page, "Escape");
  }
  throw new Error("Esc never brought Lure to Diermot's cell");
}

/**
 * A key held down for a moment, then let go: games that read the keyboard
 * port themselves (Apogee's, id's) miss a press and release that come
 * together. `key` is a name of KEYS (Enter, ArrowRight…) or one character.
 */
export async function holdOnPc(page: Page, key: string, ms = 300) {
  let make: number[];
  if (KEYS[key]) {
    const codes = KEYS[key];
    make = codes[0] === 0xe0 ? codes.slice(0, 2) : codes.slice(0, 1);
  } else {
    const [code] = SCAN[key.toLowerCase()] ?? [0];
    if (!code) throw new Error(`no key ${key}`);
    make = [code];
  }
  const release = make.length === 2 ? [0xe0, make[1] | 0x80] : [make[0] | 0x80];
  await scancodes(page, make);
  await page.waitForTimeout(ms);
  await scancodes(page, release);
}
