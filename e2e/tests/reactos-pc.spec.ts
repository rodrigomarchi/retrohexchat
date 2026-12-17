/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC149 [done] The ReactOS PC opens at its desktop; a click on Start opens its menu, Programs then a click on Games opens the games, and Solitaire opens dealt; Alt+F4 closes it and its button leaves the taskbar
 * @flow AC150 [done] The ReactOS PC's games: a click on Solitaire's deck turns a card, and a click on WineMine's field uncovers squares
 * @flow AC151 [done] The ReactOS PC's accessories from the Run box (Win+R): a drag in Paint draws a line, text typed in WordPad appears on its page, and 12*12= typed in the Calculator shows its answer
 * @flow AC152 [done] The ReactOS PC's system: VER typed in the Command Prompt prints ReactOS's version, a double-click on My Computer opens its window, and the page's Ctrl+Alt+Del button opens the Security window, whose Task Manager button opens the Task Manager, listing the processes
 * @flow AC153 [done] The ReactOS PC's screen savers run from the Run box: the Matrix one fills the screen with green characters, and a key brings the desktop back
 * @flow AC155 [done] On a phone the ReactOS PC's page tells a finger how to drive it (drag to move the pointer, tap to click) instead of the mouse's hint; a finger dragged across the screen takes the pointer to Start, and a tap opens the Start menu; drags and taps go on through Programs and Games to Solitaire, which opens
 * @flow AC154 [done] Restart on the ReactOS PC's page asks once, and a second click brings back the desktop as it was saved, with no program open
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (REACTOS_PC_BASE overrides it, e.g. with
 * ../retro-wasm-builder's make serve while a build is checked). Its screen
 * is a picture: each step is proved by what changes on it, and shot.
 */
import { expect, Page, test } from "@playwright/test";
import {
  changedSince,
  clickOnReactos,
  DESKTOP,
  doubleClickOnReactos,
  dragOnReactos,
  fingerFromToOnReactos,
  fingerTapOnReactos,
  fingerToStartOnReactos,
  maximizeOnReactos,
  openReactosPc,
  pixelsOnReactos,
  pointOnReactos,
  pressOnReactos,
  programOnTaskbar,
  regionOnReactos,
  runOnReactos,
  SCREEN,
  typeOnReactos,
  waitForReactos,
  yellowOnReactos,
} from "../helpers/reactosPc";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 4 * 60_000 });

const screen = (page: Page) => page.locator("#screen_container canvas");

// The screen above the taskbar, whose clock may turn a minute meanwhile.
const ABOVE_TASKBAR = { x: 0, y: 0, w: 800, h: 570 };

/** Resolves once a program's button is on the taskbar (a program window opened). */
async function programOpens(page: Page, timeout = 30_000) {
  await expect.poll(() => programOnTaskbar(page), { timeout }).toBe(true);
  // Its window draws its insides a moment after its button.
  await page.waitForTimeout(2000);
}

/** Alt+F4 closes the program in front; `answer` is the key that answers its question first (y, n). */
async function programCloses(page: Page, answer?: string) {
  await pressOnReactos(page, "Alt+F4");
  if (answer) {
    await page.waitForTimeout(2000);
    await typeOnReactos(page, answer);
  }
  await expect
    .poll(() => programOnTaskbar(page), { timeout: 15_000 })
    .toBe(false);
}

test("the desktop's Start menu opens Solitaire through Programs and Games (AC149)", async ({
  page,
}) => {
  await openReactosPc(page);
  expect(await programOnTaskbar(page)).toBe(false);
  await shot(screen(page), "reactos pc desktop");

  const before = await pixelsOnReactos(page, SCREEN);
  await clickOnReactos(page, DESKTOP.start);
  await expect
    .poll(() => changedSince(page, before, { x: 0, y: 280, w: 200, h: 300 }))
    .toBeGreaterThan(0.5);
  await pointOnReactos(page, DESKTOP.programs);
  await page.waitForTimeout(1200);
  await pointOnReactos(page, { x: 200, y: DESKTOP.programs.y });
  await clickOnReactos(page, DESKTOP.games);
  await page.waitForTimeout(1500);
  await shot(screen(page), "reactos pc start menu games");
  await clickOnReactos(page, DESKTOP.solitaire);
  await programOpens(page);
  await shot(screen(page), "reactos pc solitaire");
  await programCloses(page);
});

test("Solitaire turns a card and WineMine uncovers squares (AC150)", async ({
  page,
}) => {
  await openReactosPc(page);
  await runOnReactos(page, "sol");
  await programOpens(page);
  await maximizeOnReactos(page);
  const table = await pixelsOnReactos(page, SCREEN);
  await clickOnReactos(page, DESKTOP.solitaireDeck);
  await expect
    .poll(() => changedSince(page, table, SCREEN))
    .toBeGreaterThan(0.002);
  await shot(screen(page), "reactos pc solitaire card turned");
  // Solitaire asks whether to quit the game under way.
  await programCloses(page, "y");

  await runOnReactos(page, "winmine");
  await programOpens(page);
  // Its window is not resizable: the field is found under its smiley.
  const smiley = await yellowOnReactos(page);
  expect(smiley).not.toBeNull();
  const field = await pixelsOnReactos(page, SCREEN);
  await clickOnReactos(page, { x: smiley!.x, y: smiley!.y + 80 });
  await expect
    .poll(() => changedSince(page, field, SCREEN))
    .toBeGreaterThan(0.0003);
  await shot(screen(page), "reactos pc winemine");
  await programCloses(page);
});

test("Paint draws, WordPad writes and the Calculator answers (AC151)", async ({
  page,
}) => {
  await openReactosPc(page);
  await runOnReactos(page, "mspaint");
  await programOpens(page);
  await maximizeOnReactos(page);
  const canvas = DESKTOP.paintCanvas;
  const blank = await pixelsOnReactos(page, canvas);
  await dragOnReactos(page, [
    { x: canvas.x + 40, y: canvas.y + 40 },
    { x: canvas.x + 200, y: canvas.y + 120 },
    { x: canvas.x + 260, y: canvas.y + 40 },
  ]);
  await expect
    .poll(() => changedSince(page, blank, canvas))
    .toBeGreaterThan(0.002);
  await shot(screen(page), "reactos pc paint");
  // Paint asks whether to keep the drawing.
  await programCloses(page, "n");

  await runOnReactos(page, "wordpad");
  await programOpens(page, 45_000);
  const sheet = await pixelsOnReactos(page, ABOVE_TASKBAR);
  await typeOnReactos(page, "Hello from RetroHexChat");
  await expect
    .poll(() => changedSince(page, sheet, ABOVE_TASKBAR), { timeout: 20_000 })
    .toBeGreaterThan(0.002);
  await shot(screen(page), "reactos pc wordpad");
  // WordPad asks whether to keep the document.
  await programCloses(page, "n");

  await runOnReactos(page, "calc");
  await programOpens(page);
  const display = await pixelsOnReactos(page, ABOVE_TASKBAR);
  await typeOnReactos(page, "12*12=");
  await expect
    .poll(() => changedSince(page, display, ABOVE_TASKBAR))
    .toBeGreaterThan(0.00005);
  await shot(screen(page), "reactos pc calculator");
  await programCloses(page);
});

test("the Command Prompt, My Computer and the Task Manager open (AC152)", async ({
  page,
}) => {
  await openReactosPc(page);
  await runOnReactos(page, "cmd");
  await programOpens(page);
  const console_ = await pixelsOnReactos(page, ABOVE_TASKBAR);
  await typeOnReactos(page, "ver\n");
  await expect
    .poll(() => changedSince(page, console_, ABOVE_TASKBAR))
    .toBeGreaterThan(0.005);
  await shot(screen(page), "reactos pc command prompt");
  await typeOnReactos(page, "exit\n");
  await expect
    .poll(() => programOnTaskbar(page), { timeout: 15_000 })
    .toBe(false);

  await doubleClickOnReactos(page, DESKTOP.myComputer);
  await programOpens(page);
  // Its window lists the drives once it has looked for them.
  const empty = await pixelsOnReactos(page, ABOVE_TASKBAR);
  await expect
    .poll(() => changedSince(page, empty, ABOVE_TASKBAR), { timeout: 30_000 })
    .toBeGreaterThan(0.002);
  await page.waitForTimeout(1500);
  await shot(screen(page), "reactos pc my computer");
  await programCloses(page);

  // The page's button sends Ctrl+Alt+Del: ReactOS's Security window, whose
  // Task Manager button (Alt+T) opens the Task Manager.
  const desktop = await pixelsOnReactos(page, ABOVE_TASKBAR);
  await page.locator("#ctrl-alt-del").click();
  await expect
    .poll(() => changedSince(page, desktop, ABOVE_TASKBAR), { timeout: 15_000 })
    .toBeGreaterThan(0.05);
  await page.waitForTimeout(1500);
  await shot(screen(page), "reactos pc security window");
  // Its Task Manager button opens the Task Manager: its list, a plain white
  // panel, fills the middle where the Security window was.
  await clickOnReactos(page, DESKTOP.securityTaskManager);
  await expect
    .poll(
      async () => {
        const { r, g, b, spread } = await regionOnReactos(
          page,
          DESKTOP.taskManagerList,
        );
        return (r + g + b) / 3 > 245 && spread < 15;
      },
      { timeout: 20_000 },
    )
    .toBe(true);
  // Processes lists what is running: the white list fills with rows.
  await clickOnReactos(page, DESKTOP.taskManagerProcesses);
  await expect
    .poll(
      async () => (await regionOnReactos(page, DESKTOP.taskManagerList)).spread,
      {
        timeout: 15_000,
      },
    )
    .toBeGreaterThan(15);
  await shot(screen(page), "reactos pc task manager");
  await programCloses(page);
});

test("the Matrix screen saver fills the screen, and a key ends it (AC153)", async ({
  page,
}) => {
  await openReactosPc(page);
  await runOnReactos(page, "matrix.scr /s");
  await expect
    .poll(
      async () => {
        const { r, g, b } = await regionOnReactos(page, SCREEN);
        return g > 3 * Math.max(r, b, 1) && g > 15;
      },
      { timeout: 20_000 },
    )
    .toBe(true);
  await shot(screen(page), "reactos pc matrix");
  await pressOnReactos(page, "Escape");
  await expect
    .poll(async () => (await regionOnReactos(page, SCREEN)).b, {
      timeout: 15_000,
    })
    .toBeGreaterThan(30);
});

test("Restart brings the desktop back as it was saved (AC154)", async ({
  page,
}) => {
  await openReactosPc(page);
  await runOnReactos(page, "notepad");
  await programOpens(page);
  const restart = page.locator("#restart");
  await restart.click();
  await expect(restart).toContainText("Click again to restart");
  await restart.click();
  await waitForReactos(page);
  expect(await programOnTaskbar(page)).toBe(false);
  await shot(screen(page), "reactos pc restarted");
});

test("on a phone a finger drives the pointer and a tap opens Start (AC155)", async ({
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
    await openReactosPc(page);
    await expect(page.locator(".hint-touch")).toBeVisible();
    await expect(page.locator(".hint-touch")).toContainText(
      "Drag a finger to move the pointer; tap to click",
    );
    await expect(page.locator(".hint-mouse")).toBeHidden();

    await fingerToStartOnReactos(page);
    const before = await pixelsOnReactos(page, SCREEN);
    await fingerTapOnReactos(page);
    await expect
      .poll(() => changedSince(page, before, { x: 0, y: 280, w: 200, h: 300 }))
      .toBeGreaterThan(0.5);
    await shot(page, "reactos pc start menu on a phone");

    await fingerFromToOnReactos(page, DESKTOP.start, DESKTOP.programs);
    await fingerTapOnReactos(page);
    await page.waitForTimeout(1200);
    await fingerFromToOnReactos(page, DESKTOP.programs, DESKTOP.games);
    await fingerTapOnReactos(page);
    await page.waitForTimeout(1500);
    await fingerFromToOnReactos(page, DESKTOP.games, DESKTOP.solitaire);
    await fingerTapOnReactos(page);
    await expect
      .poll(() => programOnTaskbar(page), { timeout: 30_000 })
      .toBe(true);
    await page.waitForTimeout(2000);
    await shot(page, "reactos pc solitaire on a phone");
  } finally {
    await ctx.close();
  }
});
