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

const KEYS: Record<string, number[]> = {
  Enter: [0x1c, 0x9c],
  Escape: [0x01, 0x81],
  Space: [0x39, 0xb9],
  ArrowDown: [0xe0, 0x50, 0xe0, 0xd0],
  ArrowUp: [0xe0, 0x48, 0xe0, 0xc8],
  "Alt+X": [0x38, 0x2d, 0xad, 0xb8],
  "Alt+Q": [0x38, 0x10, 0x90, 0xb8],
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

// CTMOUSE's text-mode pointer: about 8 mickeys a column and 17 a row, as
// long as each step stays small (a large one is accelerated).
const MICKEYS_PER_COLUMN = 8;
const MICKEYS_PER_ROW = 17;

async function mouseDelta(page: Page, dx: number, dy: number, step = 4) {
  // In the page, step by step: a call per step costs a round trip each.
  await page.evaluate(
    async ([x, y, size]) => {
      const steps = Math.max(
        1,
        Math.ceil(Math.max(Math.abs(x), Math.abs(y)) / size),
      );
      for (let i = 0; i < steps; i++) {
        (window as any).rhcDos.emulator.bus.send("mouse-delta", [
          x / steps,
          y / steps,
        ]);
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
  await mouseDelta(page, column * MICKEYS_PER_COLUMN, -row * MICKEYS_PER_ROW);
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
