/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC54 [done] The DOS Prompt's PC boots to its banner (MENU, GAMES, GEM, HELP, README) and the C:\> prompt; DIR /W lists C:'s folders, CD \GAMES enters the games' folder and DIR /W lists one folder per game, CD \ comes back; TYPE README.TXT prints the PC's own guide
 * @flow AC55 [done] HELP opens FreeDOS's help on the PC and Alt+X brings back the prompt; GAMES lists every game with the command that starts it, a screen at a time, and Q leaves it for a clean prompt
 * @flow AC56 [done] A game started by its command at the prompt (KEEN1) runs in a graphics mode, and its own way out (Esc, then Y) brings back the text prompt
 * @flow AC58 [done] On a phone, a tap on the PC's screen opens its keyboard (the page's own phone field takes the focus), and a command typed on it runs: GAMES lists the games and KEEN1 starts Commander Keen
 * @flow AC57 [done] MENU opens the Program Manager with one menu per category of the catalogue (Action games, Adventures, Desktops, Editors, Programming, Puzzles, Tools); a click on a category's name opens it, a click on a program's name and Enter start it (DOS Shell) and its own way out returns to the menu; Alt+Q leaves for the prompt
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DOS_PC_BASE overrides it, e.g. with
 * ../retro-wasm-builder's make serve while a build is checked).
 */
import { expect, Page, test } from "@playwright/test";
import {
  clickCellOnPc,
  commandOnPc,
  findOnPc,
  openDosPc,
  screenRows,
  pressOnPc,
  screenText,
  typeOnPc,
} from "../helpers/dosPc";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 4 * 60_000 });

// A program in a graphics mode: v86 shows its canvas and hides the text.
const graphical = (page: Page) =>
  page.evaluate(
    () =>
      getComputedStyle(
        document.querySelector("#screen_container canvas") as HTMLElement,
      ).display !== "none",
  );

test("the PC boots to its prompt; DIR, CD and TYPE get around its disk (AC54)", async ({
  page,
}) => {
  await openDosPc(page);
  await expect
    .poll(() => screenText(page))
    .toContain("Type MENU for the programs");
  await expect.poll(() => screenText(page)).toMatch(/C:\\>\s*$/);
  await shot(page, "dos pc booted");

  await commandOnPc(page, "DIR /W");
  expect(await screenText(page)).toMatch(/\[GAMES\]/);
  expect(await screenText(page)).toMatch(/\[DEVEL\]/);

  await commandOnPc(page, "CD \\GAMES");
  await commandOnPc(page, "DIR /W");
  const games = await screenText(page);
  expect(games).toContain("Directory of C:\\GAMES");
  expect(games).toContain("[KEEN1]");
  await shot(page, "dos pc games folder");

  await commandOnPc(page, "CD \\");
  await commandOnPc(page, "CLS");
  await typeOnPc(page, "TYPE README.TXT\n");
  await expect.poll(() => screenText(page)).toContain("Getting around");
});

test("HELP opens FreeDOS's help; GAMES lists the games and their commands (AC55)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "HELP\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("Welcome to the FreeDOS Help");
  await shot(page, "dos pc help");
  await pressOnPc(page, "Alt+X");
  await expect.poll(() => screenText(page)).toMatch(/C:\\>\s*$/);

  await commandOnPc(page, "CLS");
  await typeOnPc(page, "GAMES\n");
  await expect
    .poll(() => screenText(page))
    .toContain("The games on this PC. Type a game's command to play it.");
  expect(await screenText(page)).toMatch(/BLKDROP\s+BlockDrop/);
  await shot(page, "dos pc games list");
  // Q leaves the pager, and the prompt comes back on a clean line.
  await typeOnPc(page, "q");
  await expect
    .poll(async () => (await screenRows(page)).filter((r) => r).pop())
    .toBe("C:\\>");
});

test("a game started by its command runs, and its way out brings back the prompt (AC56)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "KEEN1\n");
  // Keen draws in a graphics mode: v86 shows its canvas instead of the text.
  await expect.poll(() => graphical(page), { timeout: 30_000 }).toBe(true);
  // Past its title screen with Enter, as the catalogue's proof does.
  await page.waitForTimeout(6_000);
  await pressOnPc(page, "Enter");
  await page.waitForTimeout(3_000);
  await shot(page, "dos pc keen");
  await pressOnPc(page, "Escape");
  await page.waitForTimeout(2_000);
  await typeOnPc(page, "y");
  await expect.poll(() => graphical(page), { timeout: 30_000 }).toBe(false);
  // Keen's goodbye screen stays drawn around the prompt's row.
  await expect
    .poll(async () => (await screenRows(page)).filter((r) => r).pop(), {
      timeout: 30_000,
    })
    .toMatch(/^C:\\>/);
});

test("MENU: a menu per category, a click opens one, Enter starts a program, Alt+Q leaves (AC57)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "MENU\n");
  // The side panel lists the menus once they are all read.
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toContain("* Tools");
  const menu = await screenText(page);
  for (const title of [
    "Action games",
    "Adventures",
    "Desktops",
    "Editors",
    "Programming",
    "Puzzles",
    "Tools",
  ])
    expect(menu).toContain(`* ${title}`);
  await shot(page, "dos pc menu");

  const desktops = await findOnPc(page, "* Desktops");
  await clickCellOnPc(page, desktops.column + 4, desktops.row);
  await expect.poll(() => screenText(page)).toMatch(/Menu Title:\s+Desktops/);
  expect(await screenText(page)).toContain("DOS Shell");
  await shot(page, "dos pc menu desktops");

  // A program is picked with a click on its name, and Enter starts it.
  const shell = await findOnPc(page, "DOS Shell");
  await clickCellOnPc(page, shell.column + 2, shell.row);
  await page.waitForTimeout(1_000);
  await pressOnPc(page, "Enter");
  await expect
    .poll(() => screenText(page), { timeout: 40_000 })
    .not.toContain("Program Manager Eternity");
  await page.waitForTimeout(4_000);
  await shot(page, "dos pc dos shell");
  await page.evaluate(() =>
    (window as any).rhcDos.emulator.keyboard_send_scancodes(
      [0x1d, 0x10, 0x90, 0x9d],
      30,
    ),
  );
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toContain("* Tools");
  await page.waitForTimeout(2_000);

  await pressOnPc(page, "Alt+Q");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toMatch(/C:\\>\s*$/);
});

test("on a phone, a tap opens the PC's keyboard and typed commands run (AC58)", async ({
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
    await expect
      .poll(() => page.evaluate(() => document.activeElement?.className ?? ""))
      .toContain("phone_keyboard");
    await page.keyboard.type("games", { delay: 60 });
    await page.keyboard.press("Enter");
    await expect
      .poll(() => screenText(page))
      .toContain("The games on this PC.");
    await shot(page, "dos pc games on a phone");
    await page.keyboard.type("q");
    await expect
      .poll(async () => (await screenRows(page)).filter((r) => r).pop())
      .toBe("C:\\>");
    await page.keyboard.type("keen1", { delay: 60 });
    await page.keyboard.press("Enter");
    await expect.poll(() => graphical(page), { timeout: 30_000 }).toBe(true);
    await page.waitForTimeout(6_000);
    await shot(page, "dos pc keen on a phone");
  } finally {
    await ctx.close();
  }
});
