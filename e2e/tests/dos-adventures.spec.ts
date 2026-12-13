/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC109 [done] Zork I on the DOS Prompt's PC: ZORK1 starts west of the white house; open mailbox and read leaflet print the leaflet; north, east, through the window, the rug moved and the trap door opened, down without a light warns of a grue; Zork II and III start too
 * @flow AC110 [done] Beyond the Titanic on the PC: TITANIC, Y for colour, 1 for one drive and two keys reach the deck; L, I and EX answer; within a few moves the ship strikes the iceberg; DIAGNOSE reports your condition
 * @flow AC111 [done] Supernova on the PC: NOVA, C for colour, two keys and a code name reach the game; I lists a rusty key; CLUE answers that a clue costs points
 * @flow AC112 [done] The Mistral Report on the PC: MISTRAL, 4 for no sound, the main menu; Agent log in shows the turn's cities; Investigate opens the 3D view of a hideout, and the arrow keys walk and turn in it
 * @flow AC113 [done] IVAN on the PC: IVAN's menu, 1 starts a game, a hero's name and the story's pages lead to New Attnam, drawn in graphics; the arrow keys walk the hero
 * @flow AC114 [done] On a phone, Zork by its own keyboard: zork1 typed after a tap on the PC's screen, open mailbox and read leaflet answered with the leaflet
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
  screenRows,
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
const lastRow = async (page: Page) =>
  (await screenRows(page)).filter((r) => r.trim()).pop() || "";
/** The picture's pixels, to tell that a key changed what is drawn. */
const picture = (page: Page) =>
  page.evaluate(() =>
    (
      document.querySelector("#screen_container canvas") as HTMLCanvasElement
    ).toDataURL(),
  );

/** A command typed at an adventure's > prompt, and its answer awaited. */
async function say(page: Page, line: string, answer: string | RegExp) {
  await typeOnPc(page, `${line}\n`);
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toMatch(answer);
}

test("Zork I: the mailbox, the leaflet, the grue (AC109)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "ZORK1\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("West of House");
  await say(
    page,
    "open mailbox",
    "Opening the small mailbox reveals a leaflet.",
  );
  await say(page, "read leaflet", /WELCOME TO ZORK!/);
  await shot(page, "dos pc zork leaflet");
  await say(page, "n", "North of House");
  await say(page, "e", "Behind House");
  await say(page, "open window", "you open the window far enough");
  await say(page, "enter", "Kitchen");
  await say(page, "w", "Living Room");
  await say(page, "move rug", "closed trap door");
  await say(page, "open trap door", "rickety staircase");
  await say(page, "d", "You are likely to be eaten by a grue.");
  await shot(page, "dos pc zork grue");
});

for (const [command, place] of [
  ["ZORK2", "Inside the Barrow"],
  ["ZORK3", "Endless Stair"],
]) {
  test(`${command} starts (AC109)`, async ({ page }) => {
    await openDosPc(page);
    await typeOnPc(page, `${command}\n`);
    await expect
      .poll(() => screenText(page), { timeout: 20_000 })
      .toContain(place);
  });
}

test("Beyond the Titanic: the deck, the iceberg (AC110)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "TITANIC\n");
  await page.waitForTimeout(5_000);
  await typeOnPc(page, "y");
  await page.waitForTimeout(2_000);
  await typeOnPc(page, "1");
  await page.waitForTimeout(2_000);
  await pressOnPc(page, "Space");
  await page.waitForTimeout(2_000);
  await pressOnPc(page, "Space");
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toMatch(/^»/);
  await say(page, "l", /Ship's Fore/);
  await say(page, "i", "You have nothing of interest.");
  // The iceberg comes within a few moves, whatever they are.
  for (let move = 0; move < 6; move++) {
    if ((await screenText(page)).includes("struck an iceburg")) break;
    await say(page, "l", /»\s*$/);
  }
  await expect.poll(() => screenText(page)).toContain("struck an iceburg");
  await shot(page, "dos pc titanic iceberg");
  await say(page, "diagnose", "Here is your present condition:");
});

test("Supernova: a code name, the inventory, a clue (AC111)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "NOVA\n");
  await page.waitForTimeout(5_000);
  await typeOnPc(page, "c");
  await page.waitForTimeout(2_000);
  await pressOnPc(page, "Space");
  await page.waitForTimeout(2_000);
  await pressOnPc(page, "Space");
  await page.waitForTimeout(2_000);
  await typeOnPc(page, "kestrel\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("bartender");
  await say(page, "i", "a rusty key");
  await say(page, "clue", "A clue costs 25 points");
  await shot(page, "dos pc supernova");
});

test("The Mistral Report: log in, investigate, walk (AC112)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "MISTRAL\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("Select Sound Driver");
  await typeOnPc(page, "4");
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(true);
  // The main menu takes a moment before it answers keys.
  await page.waitForTimeout(5_000);
  const menu = await picture(page);
  await pressOnPc(page, "Enter");
  await expect.poll(() => picture(page), { timeout: 20_000 }).not.toBe(menu);
  await page.waitForTimeout(3_000);
  await shot(page, "dos pc mistral turn");
  // Investigation: Read Dossiers, Wait one turn, Accuse, Investigate.
  for (let step = 0; step < 3; step++) {
    await pressOnPc(page, "ArrowDown");
    await page.waitForTimeout(800);
  }
  const investigation = await picture(page);
  await pressOnPc(page, "Enter");
  await expect
    .poll(() => picture(page), { timeout: 20_000 })
    .not.toBe(investigation);
  await page.waitForTimeout(3_000);
  const field = await picture(page);
  await pressOnPc(page, "ArrowUp");
  await expect.poll(() => picture(page), { timeout: 10_000 }).not.toBe(field);
  await shot(page, "dos pc mistral field");
});

test("IVAN: a hero, New Attnam, a few steps (AC113)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "IVAN\n");
  await expect.poll(() => graphical(page), { timeout: 30_000 }).toBe(true);
  await page.waitForTimeout(4_000);
  await typeOnPc(page, "1");
  await page.waitForTimeout(3_000);
  await typeOnPc(page, "kestrel\n");
  await page.waitForTimeout(4_000);
  // The story's pages, then into the town.
  await pressOnPc(page, "Enter");
  await page.waitForTimeout(2_500);
  await pressOnPc(page, "Space");
  await page.waitForTimeout(2_500);
  await pressOnPc(page, "Escape");
  await page.waitForTimeout(3_000);
  await typeOnPc(page, ">");
  await page.waitForTimeout(8_000);
  const town = await picture(page);
  await pressOnPc(page, "ArrowUp");
  await expect.poll(() => picture(page), { timeout: 10_000 }).not.toBe(town);
  await shot(page, "dos pc ivan town");
});

test("on a phone, Zork's leaflet from its keyboard (AC114)", async ({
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
    await typeOnPhone(page, "zork1\n");
    await expect
      .poll(() => screenText(page), { timeout: 20_000 })
      .toContain("West of House");
    await typeOnPhone(page, "open mailbox\n");
    await expect
      .poll(() => screenText(page), { timeout: 15_000 })
      .toContain("reveals a leaflet");
    await typeOnPhone(page, "read leaflet\n");
    await expect
      .poll(() => screenText(page), { timeout: 15_000 })
      .toContain("WELCOME TO ZORK!");
    await shot(page, "dos pc zork on a phone");
  } finally {
    await ctx.close();
  }
});
