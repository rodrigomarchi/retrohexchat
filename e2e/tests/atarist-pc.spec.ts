/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC168 [done] The Atari ST PC with no disk starts EmuTOS at its green desktop; the pointer follows the mouse, so resting on Desk, then File, drops their menus; a double click on Disk A, empty, brings EmuTOS's alert, which Cancel closes; Sound off switches the sound on
 * @flow AC169 [done] Each game on the Atari ST PC's Disk list starts by itself as the ST boots its floppy; Uranus Lander, Nova Defense, CORE and Ballpark start on Space and answer their keys; Frank the Frog hops on the arrows, Escape quits it to the desktop, and a double click on Disk A opens its window with the AUTO folder
 * @flow AC170 [done] The Atari ST PC's demos, Stepping Back and TSTD0HMG, play by themselves
 * @flow AC171 [done] On a phone the Atari ST PC's page shows a pad under the ST's screen, inside the page's bars: FIRE starts Frank the Frog and the disc's up hops it; on the desktop two taps on Disk A open it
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
  ballparkPlaying,
  ballparkTitle,
  changedWithin,
  changes,
  clickOn,
  colorsOn,
  DESKTOP,
  Disk,
  doubleClickOn,
  fingerOnPad,
  fingerTwiceOn,
  greenShare,
  holdOn,
  openAtaristPc,
  openIcon,
  quitToDesktop,
  padButton,
  padDisc,
  pointOn,
  Region,
  FROG_SCORE,
  ST,
  startBallpark,
  startFrog,
  startGame,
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

const GAMES: Disk[] = [
  "uranus",
  "nova",
  "frog",
  "core",
  "rayoid",
  "ballpark",
  "squareoff",
];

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

/** Each game's start key, then the keys it is played with. */
const PLAYS: {
  disk: Disk;
  play: (page: Page) => Promise<void>;
  /** The title, past any intro, when the default (any drawn program) is too early. */
  ready?: (page: Page) => Promise<boolean>;
  started?: (page: Page) => Promise<boolean>;
}[] = [
  {
    disk: "uranus",
    play: async (page) => {
      await holdOn(page, "Space", 500);
      await holdOn(page, "ArrowLeft", 200);
    },
  },
  {
    disk: "nova",
    play: async (page) => {
      await holdOn(page, "ArrowLeft", 300);
      await holdOn(page, "Space", 100);
    },
  },
  { disk: "core", play: (page) => holdOn(page, "ArrowLeft", 300) },
  {
    disk: "ballpark",
    play: (page) => holdOn(page, "ArrowRight", 300),
    // A 25-second intro comes before its title takes Space.
    ready: ballparkTitle,
    started: ballparkPlaying,
  },
];

test("Uranus Lander, Nova Defense, CORE and Ballpark start on Space and play (AC169)", async ({
  page,
}) => {
  test.setTimeout(6 * 60_000);
  for (const { disk, play, ready, started } of PLAYS) {
    await openAtaristPc(page, disk);
    await waitForProgram(page);
    if (ready)
      await expect.poll(() => ready(page), { timeout: 60_000 }).toBe(true);
    if (disk === "ballpark") await startBallpark(page);
    else
      await startGame(
        page,
        () => holdOn(page, "Space"),
        started && (() => started(page)),
      );
    await shot(screen(page), `atarist ${disk} started`);
    await changedBy(page, ST_SCREEN, () => play(page), 0.002);
    await shot(screen(page), `atarist ${disk} playing`);
  }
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
