/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC120 [done] NetHack on the DOS Prompt's PC: NETHACK asks a name, y lets the game pick a character and y accepts it, Enter passes each --More-- of the story; the first level is drawn with @ for you and a status line; the arrow keys and the digits walk (the number pad is on)
 * @flow AC121 [done] Umoria on the PC: MORIA, Esc past the news, a for Human, m, a for Warrior, Esc to accept, a name; the town level with its numbered shops; h j k l and the arrow keys walk (the digits start a repeat count)
 * @flow AC122 [done] Linley's Dungeon Crawl on the PC: LINCRAWL, a name, a for Human, a for Fighter, a for a short sword; Welcome, the first level drawn with @; j walks down
 * @flow AC123 [done] Dungeons of Noudar 3D on the PC: NOUDAR, 4 for no sound, Enter past the title and the story; the citadel in a 3D view, and the arrow keys walk and turn
 * @flow AC124 [done] On a phone, NetHack by its own keyboard: nethack, a name, y and y typed after a tap on the PC's screen; the first level, walked with the digits
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DOS_PC_BASE overrides it).
 */
import { expect, Page, test } from "@playwright/test";
import {
  openDosPc,
  pressOnPc,
  screenText,
  typeOnPc,
  typeOnPhone,
} from "../helpers/dosPc";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 4 * 60_000 });

const graphical = (page: Page) =>
  page.evaluate(
    () =>
      getComputedStyle(
        document.querySelector("#screen_container canvas") as HTMLElement,
      ).display !== "none",
  );
const picture = (page: Page) =>
  page.evaluate(() =>
    (
      document.querySelector("#screen_container canvas") as HTMLCanvasElement
    ).toDataURL(),
  );
/** Where the hero's @ is on the screen, as row and column. */
const heroAt = async (page: Page) => {
  const rows = (await screenText(page)).split("\n");
  const row = rows.findIndex((r) => r.includes("@"));
  return `${row}:${rows[row]?.indexOf("@")}`;
};

/**
 * The keys pressed one by one; at least one of them changed what `probe`
 * reads (a wall may stop a step). The hero's @ for games with a still map;
 * the whole screen for one that keeps the hero centred and moves the map.
 */
async function walked(
  page: Page,
  press: (key: string) => Promise<void>,
  keys: string[],
  probe: (page: Page) => Promise<string> = heroAt,
) {
  const before = await probe(page);
  let moved = false;
  for (const key of keys) {
    await press(key);
    await page.waitForTimeout(600);
    if ((await probe(page)) !== before) moved = true;
  }
  expect(moved, "a step moved the hero").toBe(true);
}

/** NetHack, from its name to the first level: y picks and confirms a hero. */
async function nethackLevel(page: Page, type: (text: string) => Promise<void>) {
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("Who are you?");
  await type("kestrel\n");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Shall I pick");
  await type("y");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Is this ok?");
  await type("y");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("--More--");
  // The story's pages, each ended by --More--; Dlvl is drawn under them.
  for (let more = 0; more < 6; more++) {
    if (!(await screenText(page)).includes("--More--")) break;
    await type("\n");
    await page.waitForTimeout(1_500);
  }
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .not.toContain("--More--");
}

test("NetHack: a name, a character, the first level (AC120)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "NETHACK\n");
  await nethackLevel(page, (text) => typeOnPc(page, text));
  await expect.poll(() => screenText(page)).toMatch(/Dlvl:1 .*HP:/);
  await shot(page, "dos pc nethack");
  // The number pad is on: the arrows and the digits walk.
  await walked(page, (key) => pressOnPc(page, key), [
    "ArrowRight",
    "ArrowDown",
    "ArrowLeft",
    "ArrowUp",
  ]);
  await walked(page, (key) => typeOnPc(page, key), ["6", "2", "4", "8"]);
});

test("Umoria: a warrior in the town (AC121)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "MORIA\n");
  await page.waitForTimeout(6_000);
  await pressOnPc(page, "Escape");
  const asked = (prompt: string) =>
    expect.poll(() => screenText(page), { timeout: 15_000 }).toContain(prompt);
  await asked("Choose a race");
  await typeOnPc(page, "a");
  await asked("Choose a sex");
  await typeOnPc(page, "m");
  await asked("ESC to accept characteristics");
  await pressOnPc(page, "Escape");
  await asked("Choose a class");
  await typeOnPc(page, "a");
  await asked("Class       : Warrior");
  await page.waitForTimeout(1_500);
  await typeOnPc(page, "kestrel\n");
  await asked("Press any key to continue");
  await pressOnPc(page, "Space");
  await asked("Town level");
  await shot(page, "dos pc moria town");
  await walked(page, (key) => typeOnPc(page, key), ["l", "j", "h", "k"]);
  await walked(page, (key) => pressOnPc(page, key), [
    "ArrowRight",
    "ArrowDown",
    "ArrowLeft",
    "ArrowUp",
  ]);
});

test("Dungeon Crawl: a human fighter on the first level (AC122)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "LINCRAWL\n");
  await page.waitForTimeout(6_000);
  await typeOnPc(page, "kestrel\n");
  for (const key of ["a", "a", "a"]) {
    await page.waitForTimeout(2_000);
    await typeOnPc(page, key);
  }
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Welcome, kestrel the Human Fighter.");
  await shot(page, "dos pc crawl");
  // The view keeps the hero centred and moves the map.
  await walked(
    page,
    (key) => typeOnPc(page, key),
    ["j", "l", "k", "h"],
    screenText,
  );
});

test("Dungeons of Noudar 3D: the citadel, a walk (AC123)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "NOUDAR\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("Please select a sound driver");
  await typeOnPc(page, "4");
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(true);
  await page.waitForTimeout(4_000);
  await pressOnPc(page, "Enter");
  await page.waitForTimeout(4_000);
  await pressOnPc(page, "Enter");
  await page.waitForTimeout(4_000);
  const view = await picture(page);
  await pressOnPc(page, "ArrowLeft");
  await expect.poll(() => picture(page), { timeout: 10_000 }).not.toBe(view);
  await shot(page, "dos pc noudar");
});

test("on a phone, NetHack walked with the letter keys (AC124)", async ({
  browser,
}) => {
  const ctx = await browser.newContext({
    viewport: { width: 360, height: 640 },
    deviceScaleFactor: 3,
    isMobile: true,
    hasTouch: true,
  });
  const page = await ctx.newPage();
  try {
    await openDosPc(page);
    await page.tap("#stage");
    await typeOnPhone(page, "nethack\n");
    await nethackLevel(page, (text) => typeOnPhone(page, text));
    // A phone's digits walk: the number pad is on.
    await walked(page, (key) => typeOnPhone(page, key), ["6", "2", "4", "8"]);
    await shot(page, "dos pc nethack on a phone");
  } finally {
    await ctx.close();
  }
});
