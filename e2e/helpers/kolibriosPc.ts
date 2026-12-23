/**
 * KolibriOS itself, as a person drives it in its tab: the page on the
 * static host (or ../retro-wasm-builder's `make serve`, with
 * KOLIBRIOS_PC_BASE), booting its floppy to a 1024x768 desktop. The driving
 * is v86's, shared with the other graphical PCs (`v86Desktop.ts`); this file
 * knows where KolibriOS keeps its things.
 *
 * One click on a desktop icon opens its program, and @TASKBAR reads hotkeys
 * by polling, so they are held (`holdOn`).
 */
import { expect, Page } from "@playwright/test";
import {
  changedSince,
  clickOn,
  pixelsOn,
  regionOn,
  Region,
  waitForV86,
} from "./v86Desktop";

/** Each page's taskbar strip as it was with no program open. */
const emptyTaskbars = new WeakMap<Page, number[]>();

export const KOLIBRIOS_PC_BASE =
  process.env.KOLIBRIOS_PC_BASE ||
  "https://static.retrohexchat.app/arcade/kolibrios/";

/** Where things are on KolibriOS's desktop, in its own pixels. */
export const KOLIBRI = {
  menu: { x: 20, y: 757 },
  // The Menu's rows (the menu rises from its button).
  menuRows: {
    demos2d: { x: 96, y: 362 },
    demos3d: { x: 96, y: 387 },
    graphics: { x: 96, y: 413 },
    multimedia: { x: 96, y: 438 },
    development: { x: 96, y: 466 },
    system: { x: 96, y: 491 },
    gameCenter: { x: 96, y: 595 },
  },
  // Menu ▸ 2D Demos ▸ FireWork, and 3D Demos ▸ Gears.
  fireWork: { x: 300, y: 310 },
  gears: { x: 300, y: 362 },
  // Desktop icons, top left.
  kfm2: { x: 35, y: 30 },
  eolite: { x: 102, y: 30 },
  kfar: { x: 170, y: 30 },
  calcPlus: { x: 237, y: 30 },
  tinypad: { x: 35, y: 98 },
  cedit: { x: 102, y: 98 },
  animage: { x: 170, y: 98 },
  // Desktop icons, top right.
  fasm: { x: 921, y: 98 },
  shell: { x: 853, y: 165 },
  hexedit: { x: 921, y: 165 },
  syspanel: { x: 989, y: 165 },
  // Desktop icons, bottom right: the games.
  dino: { x: 853, y: 562 },
  flappyBird: { x: 921, y: 562 },
  fifteen: { x: 989, y: 562 },
  clicks: { x: 853, y: 631 },
  snake: { x: 921, y: 631 },
  tetris: { x: 989, y: 631 },
  pong: { x: 853, y: 700 },
  seawar: { x: 921, y: 700 },
  mine: { x: 989, y: 700 },
};

/** The whole screen, and the screen above the taskbar (whose clock turns). */
export const KOLIBRI_SCREEN: Region = { x: 0, y: 0, w: 1024, h: 768 };
export const ABOVE_TASKBAR: Region = { x: 0, y: 0, w: 1024, h: 740 };

/** The taskbar's Menu button: green once the desktop is up. */
const MENU_BUTTON: Region = { x: 4, y: 752, w: 30, h: 12 };

/** The taskbar's strip where open programs get their buttons. */
export const KOLIBRI_TASKBAR_BUTTONS: Region = { x: 64, y: 750, w: 120, h: 14 };

/** KolibriOS's page, booted from its floppy to its desktop. */
export async function openKolibriosPc(page: Page): Promise<Page> {
  await page.goto(KOLIBRIOS_PC_BASE + "index.html");
  await waitForKolibrios(page);
  return page;
}

/**
 * A page already on its way to KolibriOS: resolves once its desktop is up (the
 * Menu button drawn) and has settled (the icons drawn, the network notice
 * gone).
 */
export async function waitForKolibrios(page: Page, settleMs = 8000) {
  await waitForV86(page, "rhcKolibrios");
  await expect
    .poll(async () => (await regionOn(page, MENU_BUTTON)).g, {
      timeout: 90_000,
    })
    .toBeGreaterThan(100);
  await page.waitForTimeout(settleMs);
  emptyTaskbars.set(page, await pixelsOn(page, KOLIBRI_TASKBAR_BUTTONS));
}

/**
 * Whether a program's button stands on the taskbar: its strip differs from
 * the one the desktop came up with (the taskbar is drawn as a gradient, so
 * it is compared, not judged flat).
 */
export async function programOnKolibriTaskbar(page: Page): Promise<boolean> {
  const empty = emptyTaskbars.get(page);
  if (!empty) throw new Error("the KolibriOS desktop was not waited for");
  return (await changedSince(page, empty, KOLIBRI_TASKBAR_BUTTONS)) > 0.05;
}

/**
 * A program opened from its desktop icon: one click opens it, as the window's
 * First steps say (a double-click would open it and then hand the keyboard
 * back to the desktop with its second click).
 */
export async function openProgram(
  page: Page,
  icon: { x: number; y: number },
  settleMs = 1500,
) {
  await clickOn(page, icon);
  await expect
    .poll(() => programOnKolibriTaskbar(page), { timeout: 30_000 })
    .toBe(true);
  // The window draws its insides a moment after its button.
  await page.waitForTimeout(settleMs);
}
