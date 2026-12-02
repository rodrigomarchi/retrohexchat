/**
 * A finger held on an element, as a phone sends it: touch pointer events
 * with a pause between down and up long enough for the app's long press.
 */
import { expect, Locator, Page } from "@playwright/test";

/** Longer than the app's long-press threshold, short of a drag. */
export const LONG_PRESS_MS = 650;

export async function longPress(page: Page, target: Locator) {
  await expect(target).toBeVisible();

  const box = await target.boundingBox();
  expect(box).not.toBeNull();

  const x = box!.x + Math.min(box!.width / 2, box!.width - 8);
  const y = box!.y + Math.min(box!.height / 2, box!.height - 8);
  const eventInit = {
    bubbles: true,
    cancelable: true,
    pointerId: 1,
    pointerType: "touch",
    isPrimary: true,
    clientX: x,
    clientY: y,
  };

  await target.dispatchEvent("pointerdown", {
    ...eventInit,
    button: 0,
    buttons: 1,
  });
  await page.waitForTimeout(LONG_PRESS_MS);
  await target.dispatchEvent("pointerup", {
    ...eventInit,
    button: 0,
    buttons: 0,
  });
}

/**
 * A finger held on an element for `ms`, sent as a real touch (DevTools'
 * touch input), so the page sees touch pointer events with a live pointer id:
 * a pad that captures the pointer — the Retro Games', the Space's, the
 * Arcade games' — needs one, and a dispatched event has none.
 */
export async function holdTouch(page: Page, target: Locator, ms: number) {
  const box = await target.boundingBox();
  if (!box) throw new Error(`cannot touch ${target}: it is not on screen`);
  const x = box.x + box.width / 2;
  const y = box.y + box.height / 2;
  const cdp = await page.context().newCDPSession(page);
  try {
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchStart",
      touchPoints: [{ x, y, id: 1 }],
    });
    await page.waitForTimeout(ms);
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
  } finally {
    await cdp.detach().catch(() => {});
  }
}

/**
 * An on-screen keyboard the way a phone's browser reports one, installed
 * before the page loads: `visualViewport` reports the page's height less
 * `window.__e2eKeyboard`, and `setOnScreenKeyboard` raises or lowers it.
 */
export function installOnScreenKeyboard() {
  // Getters, not values: the page's size and the keyboard are read live.
  const viewport = Object.defineProperties(new EventTarget(), {
    width: { get: () => window.innerWidth },
    height: {
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      get: () => window.innerHeight - ((window as any).__e2eKeyboard || 0),
    },
    offsetTop: { value: 0 },
    offsetLeft: { value: 0 },
    scale: { value: 1 },
  });
  Object.defineProperty(window, "visualViewport", { get: () => viewport });
}

/** A phone keyboard's height in CSS pixels: half the screen and a bit. */
export const ON_SCREEN_KEYBOARD = 290;

/** Raises the on-screen keyboard to `height` (0 puts it away). */
export async function setOnScreenKeyboard(page: Page, height: number) {
  await page.evaluate((h) => {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    (window as any).__e2eKeyboard = h;
    window.visualViewport!.dispatchEvent(new Event("resize"));
  }, height);
}
