/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC162 [done] The Risc PC starts from its ROM to its desktop and icon bar; a click on HostFS opens the disc's Filer window, a double click on Diversions opens the folder of games, and the middle button on a Filer window opens the Filer's menu
 * @flow AC163 [done] RISC OS's games from the Filer: a double click on Meteors opens its game, where Return fires and Z turns until a meteor hit adds to the score; Blocks waits on the icon bar and a click there opens its board, where 1 moves the piece left and 3 right; Patience deals its cards
 * @flow AC164 [done] RISC OS's menus and tasks: the middle button on the RISC OS logo opens its menu, and a click on the logo opens the Tasks window with the memory each task holds
 * @flow AC165 [done] RISC OS's documents: Documents, UserGuide and DrawTutor open from the Filer, and a double click on Map opens it in Draw
 * @flow AC167 [done] Restart on the Risc PC's page asks once, and a second click starts RISC OS again from its ROM to a desktop with no window open
 * @flow AC166 [done] On a phone the Risc PC's page shows the whole screen and tells a finger how to drive it; a tap on HostFS opens its Filer window, two taps open a folder, and a finger held still opens a menu
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The Risc PC is the static host's (RISCOS_PC_BASE overrides it). Its screen is
 * a picture: each step is proved by what changes on it, and shot.
 */
import { expect, Page, test } from "@playwright/test";
import {
  changes,
  clickOn,
  DESKTOP,
  doubleClickOn,
  fingerOn,
  fingerTwiceOn,
  holdOn,
  ICON_BAR,
  menuOn,
  openFromFiler,
  openRiscosPc,
  pixelsOn,
  Region,
  RISC,
  waitForRiscos,
} from "../helpers/riscosPc";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 5 * 60_000 });

const screen = (page: Page) => page.locator("#screen");

/** The region's pixels now, then the step, then a wait for it to change. */
async function changedBy(
  page: Page,
  region: Region,
  step: () => Promise<void>,
  share = 0.05,
) {
  const before = await pixelsOn(page, region);
  await step();
  await changes(page, before, region, share);
}

/** HostFS's root window, then the Diversions folder. */
async function diversions(page: Page) {
  await changedBy(page, DESKTOP, () => clickOn(page, RISC.bar.hostfs));
  await changedBy(page, DESKTOP, () =>
    doubleClickOn(page, RISC.root.diversions),
  );
}

test("the Risc PC starts from its ROM; HostFS and Diversions open (AC162)", async ({
  page,
}) => {
  await openRiscosPc(page);
  await shot(screen(page), "riscos desktop");
  await diversions(page);
  await shot(screen(page), "riscos diversions");
  // Menu, the middle button, on the Diversions window: the Filer's menu.
  await changedBy(page, DESKTOP, () => menuOn(page, { x: 200, y: 250 }), 0.005);
  await shot(screen(page), "riscos filer menu");
});

test("the games: Meteors fires, Blocks opens from the icon bar, Patience deals (AC163)", async ({
  browser,
}) => {
  const run = async (step: (page: Page) => Promise<void>) => {
    const page = await (
      await browser.newContext({ viewport: { width: 1280, height: 720 } })
    ).newPage();
    try {
      await openRiscosPc(page);
      await diversions(page);
      await step(page);
    } finally {
      await page.context().close();
    }
  };
  await run(async (page) => {
    await openFromFiler(page, RISC.diversions.meteors, true);
    await page.waitForTimeout(1500);
    // Return fires and Z turns: shots that hit a meteor add to the score,
    // in the strip above the field (the meteors never cross it).
    const scoreStrip: Region = { x: 0, y: 125, w: 640, h: 50 };
    const before = await pixelsOn(page, scoreStrip);
    await expect
      .poll(
        async () => {
          for (let i = 0; i < 4; i++) await holdOn(page, "Enter", 90);
          await holdOn(page, "z", 150);
          const after = await pixelsOn(page, scoreStrip);
          return (
            after.filter((v, i) => Math.abs(v - before[i]) > 30).length /
            after.length
          );
        },
        { timeout: 60_000, intervals: [0] },
      )
      .toBeGreaterThan(0.002);
    await shot(screen(page), "riscos meteors");
  });
  await run(async (page) => {
    await changedBy(page, DESKTOP, () =>
      openFromFiler(page, RISC.diversions.blocks),
    );
    await page.waitForTimeout(1500);
    // The falling piece's columns, under the score and above where pieces
    // pile up: 1 moves it left, 3 right (its fall only moves it down).
    const board: Region = { x: 198, y: 165, w: 132, h: 315 };
    const columns = async () => {
      const px = await pixelsOn(page, board);
      const cols = Math.ceil(board.w / 4);
      const xs = px.flatMap((v, i) => (v < 170 ? [i % cols] : []));
      return xs.length
        ? { left: Math.min(...xs), right: Math.max(...xs) }
        : null;
    };
    await expect.poll(columns, { timeout: 15_000 }).not.toBeNull();
    const start = (await columns())!;
    for (let i = 0; i < 2; i++) await holdOn(page, "1", 110);
    await expect
      .poll(async () => (await columns())?.left ?? start.left, {
        timeout: 5_000,
      })
      .toBeLessThan(start.left);
    const moved = (await columns())!;
    for (let i = 0; i < 4; i++) await holdOn(page, "3", 110);
    await expect
      .poll(async () => (await columns())?.right ?? moved.right, {
        timeout: 5_000,
      })
      .toBeGreaterThan(moved.right);
    await shot(screen(page), "riscos blocks");
  });
  await run(async (page) => {
    await changedBy(page, DESKTOP, () =>
      openFromFiler(page, RISC.diversions.patience),
    );
    await page.waitForTimeout(1500);
    await shot(screen(page), "riscos patience");
  });
});

test("the RISC OS logo: its menu, and the Tasks window (AC164)", async ({
  page,
}) => {
  await openRiscosPc(page);
  await changedBy(page, DESKTOP, () => menuOn(page, RISC.bar.logo), 0.01);
  await shot(screen(page), "riscos logo menu");
  await holdOn(page, "Escape");
  await page.waitForTimeout(500);
  await changedBy(page, DESKTOP, () => clickOn(page, RISC.bar.logo));
  await page.waitForTimeout(1000);
  await shot(screen(page), "riscos tasks");
});

test("Documents, UserGuide, DrawTutor: Map opens in Draw (AC165)", async ({
  page,
}) => {
  await openRiscosPc(page);
  await changedBy(page, DESKTOP, () => clickOn(page, RISC.bar.hostfs));
  for (const folder of [
    RISC.root.documents,
    RISC.documents.userGuide,
    RISC.userGuide.drawTutor,
  ]) {
    await changedBy(page, DESKTOP, () => doubleClickOn(page, folder), 0.02);
    await page.waitForTimeout(800);
  }
  const bar = await pixelsOn(page, ICON_BAR);
  await changedBy(page, DESKTOP, () => doubleClickOn(page, RISC.drawTutor.map));
  // Draw starts with the document: its icon joins the icon bar.
  await changes(page, bar, ICON_BAR, 0.003);
  await page.waitForTimeout(1500);
  await shot(screen(page), "riscos draw map");
});

test("on a phone the whole screen fits; tap, two taps and a held finger (AC166)", async ({
  browser,
}) => {
  const ctx = await browser.newContext({
    viewport: { width: 360, height: 640 },
    // The page fits RPCEmu by the screen's shape; without this it is the project's desktop one.
    screen: { width: 360, height: 640 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  });
  const page = await ctx.newPage();
  try {
    await openRiscosPc(page);
    await expect(page.locator(".hint-touch")).toHaveText(
      "Tap to click, tap twice to open; hold a finger still for a menu",
    );
    // The whole of RPCEmu's window is on the page, which is laid out for it.
    const box = await screen(page).boundingBox();
    expect(box!.width).toBeGreaterThanOrEqual(800);
    await changedBy(page, DESKTOP, () => fingerOn(page, RISC.bar.hostfs));
    await changedBy(page, DESKTOP, () =>
      fingerTwiceOn(page, RISC.root.diversions),
    );
    await shot(page, "riscos diversions on a phone");
    await changedBy(
      page,
      DESKTOP,
      () => fingerOn(page, { x: 600, y: 420 }, 900),
      0.005,
    );
    await shot(page, "riscos menu on a phone");
  } finally {
    await ctx.close();
  }
});

test("Restart asks once, then starts RISC OS again from its ROM (AC167)", async ({
  page,
}) => {
  await openRiscosPc(page);
  await changedBy(page, DESKTOP, () => clickOn(page, RISC.bar.hostfs));
  const restart = page.locator("#restart");
  await restart.click();
  await expect(restart).toHaveText(/Click again to restart/);
  await restart.click();
  await waitForRiscos(page);
  // A fresh desktop: no Filer window over it.
  const open = await pixelsOn(page, { x: 0, y: 90, w: 405, h: 150 });
  const grey = open.filter((v) => v > 200).length / open.length;
  expect(grey).toBeLessThan(0.3);
  await shot(screen(page), "riscos after restart");
});
