/**
 * @section MB - Mobile & Touch
 * @flow MB25 [done] On a phone with many windows open the taskbar names the window in front and shows every other as its icon; when the strip runs past an edge an arrow says so, and every window is reached by swiping and tapping its button — nothing slides under the tray
 * @flow MB26 [done] On a desk the taskbar keeps a named button for every window and no arrows
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { Locator, Page, devices, expect, test } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";
import { shot } from "../helpers/screenshots";

const PHONE_CONTEXT = {
  viewport: { width: 360, height: 640 },
  isMobile: true,
  hasTouch: true,
};
const { defaultBrowserType: _browser, ...DESKTOP_CHROME } =
  devices["Desktop Chrome"];
const DESK_CONTEXT = {
  ...DESKTOP_CHROME,
  viewport: { width: 1280, height: 800 },
};

async function signIn(page: Page, prefix: string) {
  const connect = new ConnectPage(page);
  const chat = new ChatPage(page);
  await connect.open();
  await connect.enterNickname(uniqueNickname(prefix));
  await connect.registerWithPassword("pass12345");
  await chat.waitUntilConnected();
  const channel = `#bar${Math.random().toString(36).slice(2, 8)}`;
  await chat.sendMessage(`/join ${channel}`);
  await chat.expectTabSelected(channel);
  return chat;
}

/** The chat in front, through its taskbar button. */
async function toChat(page: Page) {
  const chatButton = page.locator('#chat-taskbar [data-window-taskbar="chat"]');
  if (!(await page.getByTestId("chat-window").isVisible())) {
    await chatButton.evaluate((el) =>
      el.scrollIntoView({ inline: "nearest", block: "nearest" }),
    );
    await chatButton.tap();
  }
  await expect(page.getByTestId("chat-window")).toBeVisible();
}

/**
 * A menu entry of the phone's menu rail, one tap on its category first. The
 * rail hangs under the chat's title bar, so the chat comes to the front first.
 */
async function fromRail(page: Page, category: string, action: string) {
  await toChat(page);
  await page.getByTestId(`app-mobile-menu-rail-${category}`).tap();
  const item = page
    .getByTestId("menu-bar")
    .locator("[data-menubar-dropdown]:not(.u-hidden)")
    .getByTestId(`context-menu-item-${action}`);
  await expect(item).toBeVisible();
  await item.tap();
}

/** The open windows' buttons on the chat's taskbar, in strip order. */
function windowButtons(page: Page): Locator {
  return page.locator(
    "#chat-taskbar .desktop-taskbar__buttons > .desktop-taskbar__window-button:not(.u-hidden)",
  );
}

async function stripState(page: Page) {
  return page
    .locator("#chat-taskbar .desktop-taskbar__strip")
    .evaluate((strip) => {
      const buttons = strip.querySelector(".desktop-taskbar__buttons")!;
      const tray = document.querySelector('[data-testid="chat-tray"]')!;
      // A pseudo-element with no content is not drawn, whatever its display.
      const arrow = (which: "::before" | "::after") => {
        const style = getComputedStyle(strip, which);
        return (
          style.display !== "none" &&
          !["none", "normal"].includes(style.content)
        );
      };
      return {
        overflow: buttons.scrollWidth - buttons.clientWidth,
        scrollLeft: buttons.scrollLeft,
        start: arrow("::before"),
        end: arrow("::after"),
        stripRight: strip.getBoundingClientRect().right,
        trayLeft: tray.getBoundingClientRect().left,
      };
    });
}

/** Whether the button lies whole inside the strip, clear of its arrows. */
async function wholeInStrip(button: Locator) {
  return button.evaluate((el) => {
    const strip = el
      .closest(".desktop-taskbar__strip")!
      .getBoundingClientRect();
    const box = el.getBoundingClientRect();
    return box.left >= strip.left - 0.5 && box.right <= strip.right + 0.5;
  });
}

async function swipeStrip(page: Page, dx: number) {
  await page
    .locator("#chat-taskbar .desktop-taskbar__buttons")
    .evaluate((el, delta) => el.scrollBy({ left: delta }), dx);
}

test.describe("the taskbar on a 360px phone", () => {
  test.use(PHONE_CONTEXT);

  test("keeps every open window one swipe and a tap away, and says when the strip runs on", async ({
    page,
  }) => {
    const chat = await signIn(page, "bar");

    await fromRail(page, "tools", "toggle_url_catcher");
    await expect(chat.urlCatcherDialog).toBeVisible();
    await fromRail(page, "tools", "open_channel_central");
    await expect(chat.channelCentralDialog).toBeVisible();
    await fromRail(page, "tools", "open_timers_dialog");
    await expect(page.getByTestId("timers-window")).toBeVisible();
    await toChat(page);
    await chat.openNotifyListFromCommand();
    await fromRail(page, "help", "show_about");
    await expect(chat.aboutDialog).toBeVisible();

    const buttons = windowButtons(page);
    await expect(buttons).toHaveCount(6);

    // The window in front carries its name; the rest are icons.
    const active = page.locator(
      "#chat-taskbar .desktop-taskbar__window-button.is-active",
    );
    await expect(active).toHaveCount(1);
    await expect(active).toHaveAttribute("data-window-taskbar", /about/);
    await expect(active.locator(".desktop-taskbar__label")).toBeVisible();
    expect(await wholeInStrip(active)).toBe(true);
    for (const button of await buttons.all()) {
      const box = (await button.boundingBox())!;
      expect(box.height).toBeGreaterThanOrEqual(32);
      expect(box.width).toBeGreaterThanOrEqual(32);
    }

    // Six do not fit: the strip scrolls, an arrow shows on the side the
    // hidden buttons lie, and the strip ends where the tray begins.
    let state = await stripState(page);
    expect(state.overflow).toBeGreaterThan(0);
    expect(state.stripRight).toBeLessThanOrEqual(state.trayLeft);
    expect(state.start || state.end).toBe(true);
    await shot(page.locator("#chat-taskbar"), "crowded-taskbar");
    await shot(page, "crowded-taskbar-page");

    await swipeStrip(page, -1000);
    state = await stripState(page);
    expect(state.scrollLeft).toBe(0);
    expect(state.start).toBe(false);
    expect(state.end).toBe(true);
    await shot(page.locator("#chat-taskbar"), "taskbar-at-the-start");

    await swipeStrip(page, 1000);
    state = await stripState(page);
    expect(state.start).toBe(true);
    expect(state.end).toBe(false);
    await shot(page.locator("#chat-taskbar"), "taskbar-at-the-end");

    // Every window is reached: swipe its button into view, tap it, and it
    // comes to the front, named, whole in the strip.
    const ids = await buttons.evaluateAll((els) =>
      els.map((el) => el.getAttribute("data-window-taskbar")!),
    );
    for (const id of ids) {
      const button = page.locator(
        `#chat-taskbar .desktop-taskbar__window-button[data-window-taskbar="${id}"]`,
      );
      await button.evaluate((el) =>
        el.scrollIntoView({ inline: "nearest", block: "nearest" }),
      );
      await button.tap();
      await expect(button).toHaveClass(/is-active/);
      await expect(page.locator(`[data-window-id="${id}"]`)).toBeVisible();
      await expect(button.locator(".desktop-taskbar__label")).toBeVisible();
      await expect.poll(() => wholeInStrip(button)).toBe(true);
    }
    await shot(page.locator("#chat-taskbar"), "taskbar-after-tapping-each");

    // A window brought forward without its button — the one under a window
    // just closed — has its button scrolled into view.
    await swipeStrip(page, -1000);
    await chat.aboutOkButton.tap();
    await expect(chat.aboutDialog).toBeHidden();
    const front = page.locator(
      "#chat-taskbar .desktop-taskbar__window-button.is-active",
    );
    await expect(front).toHaveCount(1);
    await expect.poll(() => wholeInStrip(front)).toBe(true);
    await shot(page, "next-window-in-front");
  });
});

test.describe("the taskbar on a desk", () => {
  test.use(DESK_CONTEXT);

  test("names every window and draws no arrows", async ({ page }) => {
    const chat = await signIn(page, "dbar");
    await chat.openNotifyListFromMenu();
    await chat.openStartGroup(chat.helpSubmenuTrigger, chat.startAboutItem);
    await chat.startAboutItem.click();
    await expect(chat.aboutDialog).toBeVisible();

    const buttons = windowButtons(page);
    await expect(buttons).toHaveCount(3);
    for (const button of await buttons.all()) {
      await expect(button.locator(".desktop-taskbar__label")).toBeVisible();
    }
    const state = await stripState(page);
    expect(state.start).toBe(false);
    expect(state.end).toBe(false);
    await shot(page.locator("#chat-taskbar"), "desk-taskbar");
  });
});
