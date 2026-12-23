/**
 * The PDP-11 itself, as a person drives it in its tab: the page on the
 * static host (or ../retro-wasm-builder's `make serve`, with PDP11_PC_BASE),
 * Paul Nankervis's PDP-11/70 emulator booting Unix V5 or 2.11BSD and logging
 * in as root. There is no screen to read as pixels: the console is a
 * textarea, and what Unix prints is read from it as text.
 *
 * Keys go in as a person types them (Playwright's keyboard on the console),
 * so the terminal's own key handling is what is proved: Enter as CR, the
 * Backspace key as DEL, Ctrl+letters as control characters. On Unix V5 DEL
 * is the interrupt (# rubs out a letter, @ the line); on 2.11BSD it rubs out
 * a letter and Ctrl+C interrupts.
 */
import { Page } from "@playwright/test";

export const PDP11_PC_BASE =
  process.env.PDP11_PC_BASE || "https://static.retrohexchat.app/arcade/pdp11/";

export type Pdp11System = "bsd211" | "v5";

const CONSOLE = "#tty0_textarea";

/** Opens the PDP-11 on a system and waits for root's # prompt. */
export async function openPdp11Pc(page: Page, system: Pdp11System) {
  await page.goto(`${PDP11_PC_BASE}index.html?system=${system}`);
  await page.waitForFunction(() => (window as any).rhcPdp11, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcPdp11.ready, null);
  // The prompt is printed before the shell reads its first line.
  await page.waitForTimeout(1500);
}

/** Everything the console holds. */
export const screenText = (page: Page): Promise<string> =>
  page.evaluate(() => (window as any).rhcPdp11.screen() as string);

/**
 * Empties the console, as the builder's photo pass does: the old lines are
 * scrolled off the terminal (newlines written to the display only) and the
 * textarea's scrollback emptied, so what is read next is only what follows.
 */
export async function clearConsole(page: Page) {
  await page.evaluate((selector) => {
    for (let i = 0; i < 30; i++) (window as any).vt52Write(0, 10);
    (document.querySelector(selector) as HTMLTextAreaElement).value = "";
  }, CONSOLE);
}

/** Types on the keyboard into the console, a key at a time. */
export async function typeKeys(page: Page, text: string) {
  await page.locator(CONSOLE).focus();
  await page.keyboard.type(text, { delay: 25 });
}

/** Types a line and presses Enter. */
export async function typeLine(page: Page, text: string) {
  await typeKeys(page, text);
  await page.keyboard.press("Enter");
}

/** Presses one key or chord on the console ("Backspace", "Control+c"). */
export async function pressKey(page: Page, key: string) {
  await page.locator(CONSOLE).focus();
  await page.keyboard.press(key);
}

/** Waits until the console shows `pattern`. */
export async function waitForText(
  page: Page,
  pattern: RegExp | string,
  timeout = 30_000,
) {
  const source = typeof pattern === "string" ? escape(pattern) : pattern.source;
  const flags = typeof pattern === "string" ? "" : pattern.flags;
  await page.waitForFunction(
    ([s, f]) => new RegExp(s, f).test((window as any).rhcPdp11.screen()),
    [source, flags],
    { timeout, polling: 250 },
  );
}

/** Clears the console, types a line, and waits for its answer. */
export async function run(
  page: Page,
  line: string,
  answer: RegExp | string,
  timeout = 30_000,
) {
  await clearConsole(page);
  await typeLine(page, line);
  await waitForText(page, answer, timeout);
}

/**
 * Proves the shell has the keyboard again: an `echo` of a fresh marker must
 * come back printed (the line typed, then its output). A program still
 * closing swallows the keys typed meanwhile (and Sail's ships still report
 * after its prompt), so the line is typed again, at most four times.
 */
export async function expectShell(page: Page) {
  for (let attempt = 1; ; attempt++) {
    const mark = `BACK${Math.floor(Math.random() * 1e6)}`;
    await clearConsole(page);
    await typeLine(page, `echo ${mark}`);
    const back = await page
      .waitForFunction(
        (m) => (window as any).rhcPdp11.screen().split(m).length > 2,
        mark,
        { timeout: 8_000, polling: 250 },
      )
      .then(() => true)
      .catch(() => false);
    if (back) return;
    if (attempt === 4)
      throw new Error("the shell never printed its marker back");
  }
}

/** The console's lines, as the terminal shows them. */
export async function screenLines(page: Page): Promise<string[]> {
  return (await screenText(page)).split("\n");
}

function escape(text: string) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

/** Robots' score, as its board prints it. */
export async function robotsScore(page: Page): Promise<number> {
  const found = (await screenText(page)).match(/Score:\s*(\d+)/g);
  return found ? Number(found[found.length - 1].replace(/\D/g, "")) : -1;
}

/**
 * Robots played until two of them crash: the player waits (">", nothing for
 * as long as it is safe) while they close in, and teleports ("t") when waiting
 * is refused (the game will not let the player be caught by a key). A crash
 * leaves a junk heap and scores 10. `pause` is the time between keys, for a
 * camera to follow.
 */
export async function crashTwoRobots(page: Page, pause = 600) {
  const start = await robotsScore(page);
  for (let turn = 0; turn < 20; turn++) {
    if ((await robotsScore(page)) > start) return;
    const before = await screenText(page);
    await page.locator("#tty0_textarea").focus();
    await page.keyboard.type(">");
    await page.waitForTimeout(pause);
    if ((await robotsScore(page)) > start) return;
    if ((await screenText(page)) === before) {
      await page.keyboard.type("t");
      await page.waitForTimeout(pause);
    }
  }
  throw new Error("Robots: no two robots crashed");
}
