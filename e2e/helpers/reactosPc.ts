/**
 * The ReactOS PC itself, as a person drives it in its tab: the page on the
 * static host (or ../retro-wasm-builder's `make serve`, with REACTOS_PC_BASE),
 * restored at its desktop (800x600). The driving is v86's, shared with the
 * other graphical PCs (`v86Desktop.ts`); this file knows where ReactOS keeps
 * its things. Playwright's keys do not reach ReactOS's Start menu: keys go
 * through v86's keyboard.
 */
import { expect, Page } from "@playwright/test";
import {
  brightnessOn,
  changedSince,
  clickOn,
  doubleClickOn,
  dragOn,
  fingerFromTo,
  fingerStroke,
  fingerTap,
  fingerToCornerThen,
  pixelsOn,
  Point,
  pointOn,
  pressOn,
  Region,
  regionOn,
  typeOn,
  waitForV86,
} from "./v86Desktop";

export { changedSince };
export const pointOnReactos = pointOn;
export const clickOnReactos = clickOn;
export const doubleClickOnReactos = doubleClickOn;
export const dragOnReactos = dragOn;
export const pressOnReactos = pressOn;
export const typeOnReactos = typeOn;
export const regionOnReactos = regionOn;
export const brightnessOnReactos = brightnessOn;
export const pixelsOnReactos = pixelsOn;
export const fingerStrokeOnReactos = fingerStroke;
export const fingerTapOnReactos = fingerTap;
export const fingerFromToOnReactos = fingerFromTo;

export const REACTOS_PC_BASE =
  process.env.REACTOS_PC_BASE ||
  "https://static.retrohexchat.app/arcade/reactos/";

/** Where things are on the PC's desktop, in its own pixels. */
export const DESKTOP = {
  start: { x: 20, y: 588 },
  myComputer: { x: 37, y: 112 },
  // Start menu rows (the menu rises from the Start button).
  programs: { x: 80, y: 324 },
  settings: { x: 80, y: 388 },
  run: { x: 80, y: 484 },
  // Programs ▸ …, the submenu beside it.
  accessories: { x: 265, y: 318 },
  games: { x: 265, y: 354 },
  // Programs ▸ Games ▸ Solitaire, the first row of the games' submenu.
  solitaire: { x: 440, y: 354 },
  // Inside programs maximized (maximizeOnReactos), where they always sit.
  solitaireDeck: { x: 59, y: 120 },
  paintCanvas: { x: 60, y: 100, w: 380, h: 280 },
  // The Security window (Ctrl+Alt+Del): its Task Manager button. Its Alt+T
  // does not reach it through v86; a click does.
  securityTaskManager: { x: 396, y: 408 },
  // The Task Manager as it opens: its Processes tab, and its list, white.
  taskManagerProcesses: { x: 312, y: 123 },
  taskManagerList: { x: 260, y: 200, w: 280, h: 200 },
};

/** The PC's page, restored at its desktop (window.rhcReactos.ready). */
export async function openReactosPc(page: Page): Promise<Page> {
  await page.goto(REACTOS_PC_BASE + "index.html");
  await waitForReactos(page);
  return page;
}

/** A page already on its way to the PC (a tab Open the PC opened): its desktop restored. */
export async function waitForReactos(page: Page) {
  await waitForV86(page, "rhcReactos");
  // The desktop draws its icons a moment after the state is restored.
  await page.waitForTimeout(2500);
}

/** A program started from the Run box: Win+R, its command, Enter. */
export async function runOnReactos(page: Page, command: string) {
  await pressOn(page, "Win+R");
  await expect.poll(() => runBoxOpen(page), { timeout: 15_000 }).toBe(true);
  await typeOn(page, command);
  await page.waitForTimeout(400);
  await pressOn(page, "Enter");
}

/** The program in front maximized (its window menu's Maximize), so its insides sit where they always do. */
export async function maximizeOnReactos(page: Page) {
  await pressOn(page, "Alt+Space");
  await page.waitForTimeout(600);
  await typeOn(page, "x");
  await page.waitForTimeout(1300);
}

/** The taskbar's strip where open programs get their buttons. */
export const TASKBAR_BUTTONS: Region = { x: 46, y: 582, w: 160, h: 12 };

/**
 * Whether a program's button stands on the taskbar: the strip is one flat
 * colour when no program is open, and a button's icon and name vary it.
 */
export async function programOnTaskbar(page: Page): Promise<boolean> {
  return (await regionOn(page, TASKBAR_BUTTONS)).spread > 60;
}

/**
 * The middle of the pure yellow on the screen (WineMine's smiley, the only
 * such yellow on the desktop), or null when there is none.
 */
export function yellowOnReactos(page: Page): Promise<Point | null> {
  return page.evaluate(() => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    const { width, height } = canvas;
    const data = canvas
      .getContext("2d")!
      .getImageData(0, 0, width, height).data;
    let sx = 0;
    let sy = 0;
    let n = 0;
    for (let i = 0; i < data.length; i += 4)
      if (data[i] > 240 && data[i + 1] > 240 && data[i + 2] < 20) {
        const p = i / 4;
        sx += p % width;
        sy += Math.floor(p / width);
        n++;
      }
    return n > 20 ? { x: Math.round(sx / n), y: Math.round(sy / n) } : null;
  });
}

/** Whether the Run box is open: a light dialog over the Start button's corner. */
export async function runBoxOpen(page: Page): Promise<boolean> {
  return (await brightnessOn(page, { x: 20, y: 470, w: 160, h: 40 })) > 150;
}

/** The whole screen, for comparing before and after. */
export const SCREEN: Region = { x: 0, y: 0, w: 800, h: 600 };

/** The pointer taken by finger to the Start button, at the screen's bottom-left corner. */
export async function fingerToStartOnReactos(page: Page) {
  await fingerToCornerThen(page, { dx: 20, dy: -12 });
}
