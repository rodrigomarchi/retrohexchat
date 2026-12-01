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
