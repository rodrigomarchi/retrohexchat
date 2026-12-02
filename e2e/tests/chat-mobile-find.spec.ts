/**
 * @section MB - Mobile & Touch
 * @flow MB27 [done] Find on a phone with the on-screen keyboard up keeps the line found in view above the keyboard; the message box, tabs and Find's options come back when the keyboard goes down
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, test } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";
import { shot } from "../helpers/screenshots";
import {
  installOnScreenKeyboard,
  ON_SCREEN_KEYBOARD,
  setOnScreenKeyboard,
} from "../helpers/touch";

const PHONE = { width: 360, height: 640 };
const KEYBOARD = ON_SCREEN_KEYBOARD;

test.describe("Find on a 360px phone with the keyboard up", () => {
  test.use({ viewport: PHONE, isMobile: true, hasTouch: true });

  test("keeps the line found in view above the keyboard", async ({ page }) => {
    await page.addInitScript(installOnScreenKeyboard);
    const connect = new ConnectPage(page);
    const chat = new ChatPage(page);
    await connect.open();
    await connect.enterNickname(uniqueNickname("find"));
    await connect.registerWithPassword("pass12345");
    await chat.waitUntilConnected();
    await chat.sendMessage(
      `/join #find${Math.random().toString(36).slice(2, 8)}`,
    );

    await chat.sendMessage("the IRQ table is in the manual");
    for (let i = 1; i <= 12; i++) await chat.sendMessage(`filler line ${i}`);
    await chat.expectMessageVisible("filler line 12");

    await chat.openSearchFromMobileMenu();
    await chat.searchBarInput.focus();
    await setOnScreenKeyboard(page, KEYBOARD);
    await expect(page.locator("html")).toHaveClass(/rhc-keyboard-open/);

    await chat.searchBarInput.fill("IRQ");
    const match = page.locator("mark.search-highlight-active");
    await expect(match).toHaveCount(1);

    // The line found is on screen, inside the conversation, above the keyboard.
    const visibleBottom = PHONE.height - KEYBOARD;
    await expect
      .poll(async () => {
        const box = (await match.boundingBox())!;
        const list = (await chat.messageList.boundingBox())!;
        return (
          box.y >= list.y &&
          box.y + box.height <= list.y + list.height &&
          box.y + box.height <= visibleBottom
        );
      })
      .toBe(true);
    const list = (await chat.messageList.boundingBox())!;
    expect(list.height).toBeGreaterThanOrEqual(80);
    await expect(page.locator(".search-bar__filters")).toBeHidden();
    await expect(chat.chatInput).toBeHidden();
    await page.waitForTimeout(400); // the smooth scroll settles
    await shot(page, "match-above-the-keyboard");
    await shot(
      page.locator(".search-bar__filters").locator(".."),
      "find-with-keyboard",
    );

    // The keyboard going down brings back what the search folded away.
    await setOnScreenKeyboard(page, 0);
    await expect(page.locator("html")).not.toHaveClass(/rhc-keyboard-open/);
    await expect(page.locator(".search-bar__filters")).toBeVisible();
    await expect(chat.chatInput).toBeVisible();
    await expect(chat.tabBar).toBeVisible();
    await shot(page, "keyboard-down");
  });
});
