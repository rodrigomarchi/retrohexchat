/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC59 [done] OpenGEM on the DOS Prompt's PC: GEM draws its desktop (drives and wastebasket); after a first click, a double-click on the C drive opens its window, the full box fills the screen, a double-click on README.TXT opens it in the viewer, the close box shuts it, and Ctrl+Q (File, Quit) brings back the prompt
 * @flow AC60 [done] DOS Shell on the PC: its tree and file list; a click on a folder and Enter open it (GAMES, then ZORK and its files); Alt then Enter opens the File menu (Exit, Ctrl+Q); Ctrl+Q brings back the prompt, in the last folder it opened
 * @flow AC61 [done] FreeDOS TUI on the PC: a click on Internal Applications opens its menu (File Manager, Run); Enter opens the File Manager on C:; F6 gives it the keys and G opens its Go menu; F6 hands them back, and E then Enter quit to the prompt
 * @flow AC63 [done] On a phone, the desktops by its own keyboard: FDTUI typed after a tap on the PC's screen; I opens Internal Applications, Enter the File Manager, E then Enter quit to the prompt; GEM then draws OpenGEM's desktop
 * @flow AC62 [done] Program Manager Eternity on the PC: MENU opens it; a click on the Eternal Menu lists its own items (the screen saver previews); Alt+F and a word search every menu (chess finds Puzzles, with GNU Chess); Alt+Q leaves for the prompt
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DOS_PC_BASE overrides it).
 */
import { expect, Page, test } from "@playwright/test";
import {
  clickCellOnPc,
  clickOnPc,
  findOnPc,
  GEM,
  openDosPc,
  pointAtPixel,
  pressOnPc,
  redPixelsOnPc,
  screenRows,
  screenText,
  typeOnPc,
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
  (await screenRows(page)).filter((r) => r).pop();

test("OpenGEM: a drive opens in a window, a text in the viewer, Ctrl+Q leaves (AC59)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "GEM\n");
  await expect.poll(() => graphical(page), { timeout: 30_000 }).toBe(true);
  // Its desktop is drawn a while after the mode switch.
  await page.waitForTimeout(20_000);
  await shot(page, "dos pc opengem desktop");
  // GEM misses the first press after it starts: a click on the empty desktop.
  await pointAtPixel(page, ...GEM.empty);
  await clickOnPc(page);
  await pointAtPixel(page, ...GEM.driveC);
  await clickOnPc(page, { double: true });
  await expect.poll(() => redPixelsOnPc(page)).toBeGreaterThan(1_000);
  await pointAtPixel(page, ...GEM.fullBox);
  await clickOnPc(page);
  await page.waitForTimeout(2_000);
  const window = await redPixelsOnPc(page);
  await shot(page, "dos pc opengem drive c");
  await pointAtPixel(page, ...GEM.readme);
  await clickOnPc(page, { double: true });
  // The viewer adds its own title and info bars.
  await expect
    .poll(() => redPixelsOnPc(page), { timeout: 15_000 })
    .toBeGreaterThan(window + 2_000);
  await shot(page, "dos pc opengem readme");
  await pointAtPixel(page, ...GEM.viewerClose);
  await clickOnPc(page);
  await expect.poll(() => redPixelsOnPc(page)).toBeLessThan(window + 1_000);
  await pressOnPc(page, "Ctrl+Q");
  await expect.poll(() => graphical(page), { timeout: 30_000 }).toBe(false);
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("DOS Shell: folders open with a click and Enter, Alt opens the menus, Ctrl+Q leaves (AC60)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "DOSSHELL\n");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toContain("FreeDOS Shell");
  await expect.poll(() => screenText(page)).toContain("README.TXT");
  await shot(page, "dos pc dos shell");

  const games = await findOnPc(page, "GAMES");
  await clickCellOnPc(page, games.column + 1, games.row);
  await page.waitForTimeout(800);
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).toContain("C:\\GAMES\\*.*");
  const zork = await findOnPc(page, "ZORK");
  await clickCellOnPc(page, zork.column + 1, zork.row);
  await page.waitForTimeout(800);
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).toContain("ZORK1.Z3");
  await shot(page, "dos pc dos shell zork");

  await pressOnPc(page, "Alt");
  await page.waitForTimeout(500);
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).toMatch(/Exit\s+Ctrl\+Q/);
  await shot(page, "dos pc dos shell file menu");
  await pressOnPc(page, "Escape");
  await page.waitForTimeout(500);
  await pressOnPc(page, "Ctrl+Q");
  // DOS Shell leaves the prompt in the last folder it opened.
  await expect
    .poll(() => lastRow(page), { timeout: 20_000 })
    .toBe("C:\\GAMES\\ZORK>");
});

test("FreeDOS TUI: its menu opens the File Manager, F6 moves the keys, E quits (AC61)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "FDTUI\n");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toContain("Internal Applications");
  await page.waitForTimeout(1_500);
  const bar = await findOnPc(page, "Internal Applications");
  await clickCellOnPc(page, bar.column + 2, bar.row);
  await expect.poll(() => screenText(page)).toContain("│ File Manager │");
  expect(await screenText(page)).toContain("│ Run          │");
  await pressOnPc(page, "Enter");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("<DIR>  FDOS");
  await shot(page, "dos pc fdtui file manager");
  await pressOnPc(page, "F6");
  await page.waitForTimeout(500);
  await typeOnPc(page, "g");
  await expect.poll(() => screenText(page)).toContain("│ Back   │");
  await pressOnPc(page, "Escape");
  await page.waitForTimeout(500);
  await pressOnPc(page, "F6");
  await page.waitForTimeout(500);
  await typeOnPc(page, "e");
  await expect.poll(() => screenText(page)).toContain("│ Quit │");
  await pressOnPc(page, "Enter");
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("Program Manager Eternity: the Eternal Menu, a search across menus, Alt+Q (AC62)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "MENU\n");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toContain("Eternal Menu");
  const eternal = await findOnPc(page, "Eternal Menu");
  await clickCellOnPc(page, eternal.column + 3, eternal.row);
  await expect
    .poll(() => screenText(page))
    .toMatch(/Menu Title:\s+The Eternal Menu/);
  expect(await screenText(page)).toContain("Preview the Clock Screen Saver");
  await shot(page, "dos pc pgme eternal menu");

  await pressOnPc(page, "Alt+F");
  await typeOnPc(page, "chess");
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).toMatch(/Menu Title:\s+Puzzles/);
  expect(await screenText(page)).toContain("GNU Chess");
  await shot(page, "dos pc pgme find chess");

  await pressOnPc(page, "Alt+Q");
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("on a phone, FDTUI by letters and Enter, then GEM's desktop (AC63)", async ({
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
    await page.keyboard.type("fdtui", { delay: 60 });
    await page.keyboard.press("Enter");
    await expect
      .poll(() => screenText(page), { timeout: 30_000 })
      .toContain("Internal Applications");
    await page.waitForTimeout(1_500);
    await page.keyboard.type("i");
    await expect.poll(() => screenText(page)).toContain("│ File Manager │");
    await page.keyboard.press("Enter");
    await expect
      .poll(() => screenText(page), { timeout: 15_000 })
      .toContain("<DIR>  FDOS");
    await shot(page, "dos pc fdtui on a phone");
    await page.keyboard.type("e");
    await expect.poll(() => screenText(page)).toContain("│ Quit │");
    await page.keyboard.press("Enter");
    await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
    await page.keyboard.type("gem", { delay: 60 });
    await page.keyboard.press("Enter");
    await expect.poll(() => graphical(page), { timeout: 30_000 }).toBe(true);
    await page.waitForTimeout(15_000);
    await shot(page, "dos pc opengem on a phone");
  } finally {
    await ctx.close();
  }
});
