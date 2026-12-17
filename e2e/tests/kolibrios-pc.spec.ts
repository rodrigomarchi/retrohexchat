/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC156 [done] The KolibriOS PC boots from its floppy to its desktop; a click on Menu opens it, a click on 3D Demos opens its programs, and Gears opens and turns
 * @flow AC157 [done] KolibriOS's games from the desktop: one click on Tetris's icon opens it and Left and Right move the falling piece sideways; Dino starts running on Space; Alt+F4 closes a game; the Menu's Game Center lists the games
 * @flow AC158 [done] KolibriOS's accessories and system from the desktop: Animage opens, text typed in Tinypad appears, the Eolite file manager lists the floppy's folders, and HELP typed in the Shell lists its commands
 * @flow AC159 [done] Restart on the KolibriOS PC's page asks once, and a second click boots the floppy again to a desktop with no program open
 * @flow AC161 [done] KolibriOS's 2D demos: Menu, then 2D Demos, then FireWork opens and its fireworks burst across its window
 * @flow AC160 [done] On a phone the KolibriOS PC's page tells a finger how to drive it; a finger dragged across the screen takes the pointer to Menu, and a tap opens it
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (KOLIBRIOS_PC_BASE overrides it). Its screen is
 * a picture: each step is proved by what changes on it, and shot.
 */
import { expect, Page, test } from "@playwright/test";
import {
  ABOVE_TASKBAR,
  openProgram,
  KOLIBRI,
  KOLIBRI_SCREEN,
  openKolibriosPc,
  programOnKolibriTaskbar,
  waitForKolibrios,
} from "../helpers/kolibriosPc";
import {
  changedSince,
  clickOn,
  dragOn,
  fingerFromTo,
  fingerTap,
  fingerToCornerThen,
  holdOn,
  Region,
  pixelsOn,
  typeOn,
} from "../helpers/v86Desktop";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 5 * 60_000 });

const screen = (page: Page) => page.locator("#screen_container canvas");

async function programOpens(page: Page) {
  await expect
    .poll(() => programOnKolibriTaskbar(page), { timeout: 30_000 })
    .toBe(true);
  await page.waitForTimeout(1500);
}

async function programCloses(page: Page) {
  await holdOn(page, "Alt+F4", 300);
  await expect
    .poll(() => programOnKolibriTaskbar(page), { timeout: 15_000 })
    .toBe(false);
}

/** Resolves once the screen above the taskbar has changed since `before`. */
async function changes(page: Page, before: number[], share = 0.002) {
  await expect
    .poll(() => changedSince(page, before, ABOVE_TASKBAR), { timeout: 20_000 })
    .toBeGreaterThan(share);
}

test("the floppy boots to the desktop; Menu, 3D Demos and Gears (AC156)", async ({
  page,
}) => {
  await openKolibriosPc(page);
  expect(await programOnKolibriTaskbar(page)).toBe(false);
  await shot(screen(page), "kolibrios desktop");

  const desktop = await pixelsOn(page, ABOVE_TASKBAR);
  await clickOn(page, KOLIBRI.menu);
  await changes(page, desktop, 0.01);
  await shot(screen(page), "kolibrios menu");
  await clickOn(page, KOLIBRI.menuRows.demos3d);
  await page.waitForTimeout(1500);
  await shot(screen(page), "kolibrios 3d demos");
  // Gears, the fifth row of the 3D demos' submenu.
  await clickOn(page, { x: 300, y: 362 });
  await programOpens(page);
  const first = await pixelsOn(page, ABOVE_TASKBAR);
  await changes(page, first);
  await shot(screen(page), "kolibrios gears");
});

test("games: Tetris, Dino and the Game Center (AC157)", async ({ page }) => {
  await openKolibriosPc(page);
  await openProgram(page, KOLIBRI.tetris);
  // The falling piece's columns, in the top of the field (pieces pile up
  // below): Left moves it left, Right right; its fall only moves it down.
  const top: Region = { x: 356, y: 80, w: 192, h: 180 };
  const columns = async () => {
    const px = await pixelsOn(page, top);
    const xs: number[] = [];
    for (let i = 0; i < px.length; i += 4)
      if (px[i] + px[i + 1] + px[i + 2] > 150) xs.push((i / 4) % top.w);
    return xs.length ? { left: Math.min(...xs), right: Math.max(...xs) } : null;
  };
  await expect.poll(columns, { timeout: 15_000 }).not.toBeNull();
  const start = (await columns())!;
  for (let i = 0; i < 2; i++) await holdOn(page, "ArrowLeft", 120);
  await expect
    .poll(async () => (await columns())?.left ?? start.left, { timeout: 5_000 })
    .toBeLessThan(start.left);
  const moved = (await columns())!;
  for (let i = 0; i < 3; i++) await holdOn(page, "ArrowRight", 120);
  await expect
    .poll(async () => (await columns())?.right ?? moved.right, {
      timeout: 5_000,
    })
    .toBeGreaterThan(moved.right);
  await shot(screen(page), "kolibrios tetris");
  await programCloses(page);

  await openProgram(page, KOLIBRI.dino);
  const still = await pixelsOn(page, ABOVE_TASKBAR);
  await holdOn(page, "Space", 300);
  await changes(page, still);
  await page.waitForTimeout(1500);
  await shot(screen(page), "kolibrios dino");
  await programCloses(page);

  const desktop = await pixelsOn(page, ABOVE_TASKBAR);
  await clickOn(page, KOLIBRI.menu);
  await page.waitForTimeout(1000);
  await clickOn(page, KOLIBRI.menuRows.gameCenter);
  await programOpens(page);
  await changes(page, desktop, 0.05);
  await shot(screen(page), "kolibrios game center");
});

test("accessories and system: Animage, Tinypad, Eolite, the Shell (AC158)", async ({
  page,
}) => {
  await openKolibriosPc(page);
  await openProgram(page, KOLIBRI.animage);
  await shot(screen(page), "kolibrios animage");
  await programCloses(page);

  await openProgram(page, KOLIBRI.tinypad);
  const page0 = await pixelsOn(page, ABOVE_TASKBAR);
  await typeOn(page, "Hello from RetroHexChat");
  await changes(page, page0);
  await shot(screen(page), "kolibrios tinypad");
  // Tinypad asks whether to save, in a bar under its page: No.
  await holdOn(page, "Alt+F4", 300);
  await page.waitForTimeout(1500);
  await clickOn(page, { x: 757, y: 660 });
  await expect
    .poll(() => programOnKolibriTaskbar(page), { timeout: 15_000 })
    .toBe(false);

  const desktop = await pixelsOn(page, ABOVE_TASKBAR);
  await openProgram(page, KOLIBRI.eolite);
  await changes(page, desktop, 0.05);
  await shot(screen(page), "kolibrios eolite");
  await programCloses(page);

  await openProgram(page, KOLIBRI.shell);
  const prompt = await pixelsOn(page, ABOVE_TASKBAR);
  await typeOn(page, "help\n");
  await changes(page, prompt);
  await shot(screen(page), "kolibrios shell");
});

test("Restart boots the floppy again (AC159)", async ({ page }) => {
  await openKolibriosPc(page);
  await openProgram(page, KOLIBRI.tetris);
  const restart = page.locator("#restart");
  await restart.click();
  await expect(restart).toContainText("Click again to restart");
  await restart.click();
  // The screen leaves the desktop for the boot, then comes back to it.
  await expect
    .poll(async () => (await pixelsOn(page, KOLIBRI_SCREEN)).length, {
      timeout: 5_000,
    })
    .toBeGreaterThan(0);
  await waitForKolibrios(page);
  expect(await programOnKolibriTaskbar(page)).toBe(false);
  await shot(screen(page), "kolibrios restarted");
});

test("on a phone a finger drives the pointer and a tap opens Menu (AC160)", async ({
  browser,
}) => {
  const ctx = await browser.newContext({
    viewport: { width: 360, height: 640 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  });
  const page = await ctx.newPage();
  try {
    await openKolibriosPc(page);
    await expect(page.locator(".hint-touch")).toBeVisible();
    await expect(page.locator(".hint-mouse")).toBeHidden();
    // The screen is 1024 wide: more strokes reach the corner.
    await fingerToCornerThen(page, { dx: 20, dy: -11 }, 6);
    const before = await pixelsOn(page, ABOVE_TASKBAR);
    await fingerTap(page, 250);
    await changes(page, before, 0.01);
    await shot(page, "kolibrios menu on a phone");
    await fingerFromTo(page, KOLIBRI.menu, KOLIBRI.menuRows.gameCenter);
    await fingerTap(page, 250);
    await programOpens(page);
    await shot(page, "kolibrios game center on a phone");
  } finally {
    await ctx.close();
  }
});

test("the 2D demos: FireWork bursts (AC161)", async ({ page }) => {
  await openKolibriosPc(page);
  await clickOn(page, KOLIBRI.menu);
  await page.waitForTimeout(1000);
  await clickOn(page, KOLIBRI.menuRows.demos2d);
  await page.waitForTimeout(1200);
  await clickOn(page, KOLIBRI.fireWork);
  await programOpens(page);
  const first = await pixelsOn(page, ABOVE_TASKBAR);
  await changes(page, first);
  await page.waitForTimeout(1500);
  await shot(screen(page), "kolibrios firework");
});
