/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC168 [done] The Atari ST PC with no disk starts EmuTOS at its green desktop; the pointer follows the mouse, so resting on Desk, then File, drops their menus; Desktop info names EmuTOS 1.4 and its sources; a double click on Disk A, empty, brings EmuTOS's alert, which Cancel closes; Sound off switches the sound on
 * @flow AC169 [done] Each game on the Atari ST PC's Disk list starts by itself as the ST boots its floppy; Uranus Lander burns fuel on Space, Nova Defense scores with Space and the arrows, CORE enters its grid on Space, Rayoïd's menus walk on the arrows and its ship scores with the right Shift; Frank the Frog hops on the arrows, Escape quits it to the desktop, and a double click on Disk A opens its window with the AUTO folder
 * @flow AC170 [done] The Atari ST PC's demos, Stepping Back and TSTD0HMG, play by themselves
 * @flow AC171 [done] On a phone the Atari ST PC's page shows a pad under the ST's screen, inside the page's bars: FIRE starts Frank the Frog and the disc's up hops it; Rayoïd's pad has its own buttons (Fire, Motor, Turn, Undo, Hyper) and its Fire scores; on the desktop two taps on Disk A open it
 * @flow AC172 [done] Restart on the Atari ST PC's page asks once, and a second click starts the ST again with the same disk
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (ATARIST_PC_BASE overrides it). Its screen is
 * a picture: each step is proved by what changes on it, and shot.
 */
import { expect, Page, test } from "@playwright/test";
import {
  changedWithin,
  changes,
  clickOn,
  colorsOn,
  coreInGrid,
  DESKTOP,
  Disk,
  doubleClickOn,
  fingerOnPad,
  fingerTwiceOn,
  greenShare,
  holdOn,
  openAtaristPc,
  NOVA_SCORE,
  openIcon,
  playUntil,
  RAYOID_SCORE,
  quitToDesktop,
  padButton,
  padDisc,
  pointOn,
  Region,
  FROG_SCORE,
  ST,
  startFrog,
  startGame,
  startRayoid,
  URANUS_FUEL,
  ST_SCREEN,
  waitForAtarist,
  waitForDesktop,
  waitForProgram,
} from "../helpers/ataristPc";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 4 * 60_000 });

const screen = (page: Page) => page.locator("#EstyJsOutput");

/** The region now, then the step, then a wait for it to change. */
async function changedBy(
  page: Page,
  region: Region,
  step: () => Promise<void>,
  share = 0.02,
) {
  const before = await colorsOn(page, region);
  await step();
  await expect
    .poll(async () => changes(before, await colorsOn(page, region)), {
      timeout: 15_000,
    })
    .toBeGreaterThan(share);
}

/** The menu bar's strip, where Desk's menu drops. */
const MENU: Region = { x: 40, y: 16, w: 320, h: 40 };

test("no disk: the desktop, Desk's menu, Disk A's alert, the sound (AC168)", async ({
  page,
}) => {
  await openAtaristPc(page);
  await waitForDesktop(page);
  await shot(screen(page), "atarist desktop");

  // The ST's pointer is where the mouse is: resting on Desk drops its menu.
  await changedBy(page, MENU, () => pointOn(page, ST.menu.desk));
  await shot(screen(page), "atarist desk menu");
  // Its one item, Desktop info, names EmuTOS and its sources; OK closes it.
  const middle0: Region = { x: 60, y: 60, w: 520, h: 280 };
  await changedBy(page, middle0, () => clickOn(page, ST.deskInfo), 0.2);
  await shot(screen(page), "atarist desktop info");
  await changedBy(page, middle0, () => clickOn(page, ST.deskInfoOk), 0.2);
  await pointOn(page, ST.menu.desk);
  // Moving on to File drops File's menu in its place.
  await changedBy(page, MENU, () => pointOn(page, ST.menu.file));
  await shot(screen(page), "atarist file menu");
  // GEM keeps a menu open until a click: one on the empty desktop closes it.
  await changedBy(page, MENU, () => clickOn(page, { x: 400, y: 250 }));

  // Drive A is empty: opening it brings EmuTOS's alert, and Cancel closes it.
  const middle: Region = { x: 120, y: 150, w: 400, h: 120 };
  await changedBy(page, middle, () => doubleClickOn(page, ST.diskA), 0.1);
  await shot(screen(page), "atarist empty drive alert");
  await changedBy(page, middle, () => clickOn(page, ST.alertCancel), 0.1);

  const sound = page.locator("#sound");
  await expect(sound).toHaveText(/Sound off/);
  await expect(sound.locator('svg[data-icon="sound"]')).toBeVisible();
  await sound.click();
  await expect(sound).toHaveText(/Sound on/);
  await expect(sound).toHaveAttribute("aria-pressed", "true");
});

const GAMES: Disk[] = ["uranus", "nova", "frog", "core", "rayoid"];

test("every game starts by itself from its disk (AC169)", async ({ page }) => {
  test.setTimeout(8 * 60_000);
  for (const disk of GAMES) {
    await openAtaristPc(page, disk);
    await waitForProgram(page);
    await page.waitForTimeout(2000);
    await shot(screen(page), `atarist ${disk}`);
  }
});

test("the Disk list starts Frank the Frog, which Space and the arrows play (AC169)", async ({
  page,
}) => {
  await openAtaristPc(page);
  await waitForDesktop(page);
  await page.locator("#disk").selectOption("frog");
  await expect(page).toHaveURL(/[?&]disk=frog/);
  await waitForAtarist(page);
  await waitForProgram(page);
  await startFrog(page, () => holdOn(page, "Space"));
  await shot(screen(page), "atarist frog playing");
  // Up hops the frog a lane, which the score under the road counts.
  await changedBy(page, FROG_SCORE, () => holdOn(page, "ArrowUp", 200), 0.02);
});

test("Uranus Lander burns fuel on Space; Nova Defense scores on Space and the arrows (AC169)", async ({
  page,
}) => {
  test.setTimeout(5 * 60_000);
  await openAtaristPc(page, "uranus");
  await waitForProgram(page);
  await startGame(page, () => holdOn(page, "Space"));
  await shot(screen(page), "atarist uranus started");
  // Thrust burns fuel: its bar, top middle, shortens.
  await changedBy(page, URANUS_FUEL, () => holdOn(page, "Space", 1500), 0.02);
  await holdOn(page, "ArrowLeft", 300);
  await shot(screen(page), "atarist uranus thrust");

  await openAtaristPc(page, "nova");
  await waitForProgram(page);
  await startGame(page, () => holdOn(page, "Space"));
  // Shots that hit add to the points, bottom left.
  await playUntil(
    page,
    NOVA_SCORE,
    ["Space", "ArrowLeft", "Space", "ArrowRight"],
    200,
  );
  await shot(screen(page), "atarist nova scored");
});

test("CORE enters its grid on Space (AC169)", async ({ page }) => {
  await openAtaristPc(page, "core");
  await waitForProgram(page);
  await startGame(
    page,
    () => holdOn(page, "Space"),
    () => coreInGrid(page),
  );
  await shot(screen(page), "atarist core grid");
});

test("Rayoïd's menus walk on the arrows, and its ship fires with the right Shift (AC169)", async ({
  page,
}) => {
  await openAtaristPc(page, "rayoid");
  await waitForProgram(page);
  await startRayoid(page);
  await shot(screen(page), "atarist rayoid playing");
  // Z turns, the right Shift fires: rocks shot add to the score.
  await playUntil(
    page,
    RAYOID_SCORE,
    ["ShiftRight", "ShiftRight", "z"],
    90,
    60_000,
  );
  await shot(screen(page), "atarist rayoid scored");
});

test("Escape quits Frank the Frog to the desktop, where Disk A holds its AUTO folder (AC169)", async ({
  page,
}) => {
  await openAtaristPc(page, "frog");
  await waitForProgram(page);
  await startFrog(page, () => holdOn(page, "Space"));
  await quitToDesktop(page);
  await shot(screen(page), "atarist frog quit to the desktop");
  // The floppy is still in drive A: its window opens, with the AUTO folder.
  await openIcon(page, ST.diskA);
  // EmuTOS draws the window, then reads the floppy and draws its folder.
  await page.waitForTimeout(2000);
  await shot(screen(page), "atarist disk a window");
});

test("the demos play by themselves (AC170)", async ({ page }) => {
  for (const disk of ["stepback", "tstd0hmg"] as Disk[]) {
    await openAtaristPc(page, disk);
    await waitForProgram(page);
    await page.waitForTimeout(8000);
    await expect
      .poll(() => changedWithin(page, ST_SCREEN, 1000), { timeout: 20_000 })
      .toBeGreaterThan(0.005);
    await shot(screen(page), `atarist ${disk}`);
  }
});

test("on a phone a pad plays the games; two taps open Disk A (AC171)", async ({
  browser,
}) => {
  const ctx = await browser.newContext({
    viewport: { width: 390, height: 780 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  });
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  try {
    await openAtaristPc(page, "frog");
    await waitForProgram(page);
    // The screen and the pad share the stage, clear of the page's bars.
    const stage = (await page.locator("#stage").boundingBox())!;
    const shown = (await screen(page).boundingBox())!;
    expect(shown.y).toBeGreaterThanOrEqual(stage.y - 1);
    expect(shown.width).toBeGreaterThan(380);
    for (const part of [
      padDisc(page),
      padButton(page, "fire"),
      padButton(page, "keys"),
    ]) {
      const b = (await part.boundingBox())!;
      expect(b.y).toBeGreaterThanOrEqual(shown.y + shown.height);
      expect(b.y + b.height).toBeLessThanOrEqual(stage.y + stage.height + 1);
    }
    await startFrog(page, () => fingerOnPad(page, cdp, "fire"));
    await changedBy(
      page,
      FROG_SCORE,
      () => fingerOnPad(page, cdp, "up", 250),
      0.02,
    );
    await shot(page, "atarist frog on a phone");

    await page.goto(page.url().replace(/\?.*$/, ""));
    await waitForAtarist(page);
    await waitForDesktop(page);
    const middle: Region = { x: 120, y: 150, w: 400, h: 120 };
    await changedBy(
      page,
      middle,
      () => fingerTwiceOn(page, cdp, ST.diskA),
      0.1,
    );
    await shot(page, "atarist disk a on a phone");

    // Rayoïd's floppy: its own buttons, and its Fire scores.
    await page.goto(page.url().replace(/\?.*$/, "") + "?disk=rayoid");
    await waitForAtarist(page);
    await waitForProgram(page);
    for (const label of ["Fire", "Motor", "Undo", "Hyper"])
      await expect(padButton(page, label)).toBeVisible();
    const tap = (target: "up" | "down" | "enter") =>
      fingerOnPad(page, cdp, target);
    await startRayoid(page, (key) =>
      tap(key === "ArrowDown" ? "down" : "enter"),
    );
    const fire = padButton(page, "Fire");
    const before = await colorsOn(page, RAYOID_SCORE);
    await expect
      .poll(
        async () => {
          await fire.tap();
          await fire.tap();
          return changes(before, await colorsOn(page, RAYOID_SCORE));
        },
        { timeout: 60_000, intervals: [100] },
      )
      .toBeGreaterThan(0.02);
    await shot(page, "atarist rayoid on a phone");
  } finally {
    await ctx.close();
  }
});

test("Restart asks once, then starts the ST again with its disk (AC172)", async ({
  page,
}) => {
  await openAtaristPc(page, "nova");
  await waitForProgram(page);
  const restart = page.locator("#restart");
  await restart.click();
  await expect(restart).toHaveText(/Click again to restart/);
  const reloaded = page.waitForEvent("load");
  await restart.click();
  await reloaded;
  await expect(page).toHaveURL(/[?&]disk=nova/);
  await waitForAtarist(page);
  await waitForProgram(page);
  await expect(restart).toHaveText(/Restart/);
});
