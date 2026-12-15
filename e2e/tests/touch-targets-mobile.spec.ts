/**
 * @section MB - Mobile & Touch
 * @flow MB24 [done] On a touch screen every control of the main windows (chat, Channel Central, Help, About, Notify list, Find, URL Catcher, Start menu, a dialog) is at least a 32px fingertip square, counting the label of a box
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { Page, expect, test } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";
import { shot } from "../helpers/screenshots";

const PHONE_CONTEXT = {
  viewport: { width: 360, height: 640 },
  isMobile: true,
  hasTouch: true,
};

/**
 * The smallest square a finger can be trusted with. Below WCAG's 44px (AAA)
 * and above its 24px (AA): the size every other phone spec of the suite holds
 * the chat's own controls to, and the one a classic desktop drawn at its own
 * scale can reach without turning every row of every list into a slab.
 */
const FINGER = 32;

async function signIn(page: Page, prefix: string) {
  const connect = new ConnectPage(page);
  const chat = new ChatPage(page);
  await connect.open();
  await connect.enterNickname(uniqueNickname(prefix));
  await connect.registerWithPassword("pass12345");
  await chat.waitUntilConnected();
  return chat;
}

/**
 * Every visible control on the page that is smaller than a fingertip, named
 * so a failure reads as a list of offenders. A box counts its label: tapping
 * "Case sensitive" ticks the box beside it, so the two are one target.
 */
async function smallTargets(page: Page): Promise<string[]> {
  return page.evaluate((min) => {
    const selector = [
      "button",
      "a[href]",
      "input:not([type=hidden])",
      "select",
      "textarea",
      "summary",
      "[role=button]",
      "[role=tab]",
      "[role=menuitem]",
    ].join(",");

    const shown = (el: Element) => {
      const rect = el.getBoundingClientRect();
      if (rect.width < 1 || rect.height < 1) return false;
      return el.checkVisibility({
        opacityProperty: true,
        visibilityProperty: true,
      });
    };

    const name = (el: Element) => {
      const testid = el.getAttribute("data-testid");
      const text = (
        el.getAttribute("aria-label") ||
        el.textContent ||
        (el as HTMLInputElement).name ||
        ""
      )
        .replace(/\s+/g, " ")
        .trim()
        .slice(0, 30);
      const cls = (el.getAttribute("class") || "").split(" ")[0];
      return `${el.tagName.toLowerCase()}${testid ? `[${testid}]` : ""}${cls ? `.${cls}` : ""} "${text}"`;
    };

    // WCAG's inline exception: a link inside a sentence is as tall as the
    // sentence, and moving it would break the line it is part of.
    const inSentence = (el: Element) =>
      el.tagName === "A" &&
      getComputedStyle(el).display === "inline" &&
      [...(el.parentElement?.childNodes ?? [])].some(
        (node) =>
          node.nodeType === Node.TEXT_NODE && node.textContent!.trim() !== "",
      );

    const offenders: string[] = [];
    for (const el of document.querySelectorAll(selector)) {
      if (!shown(el)) continue;
      // A control inside another is the outer one's target.
      if (el.parentElement?.closest(selector)) continue;

      if (inSentence(el)) continue;

      const own = el.getBoundingClientRect();
      const labels = [...((el as HTMLInputElement).labels ?? [])].filter(shown);
      // A box drawn off screen for its label to stand in (`sr-only`) is
      // hit only through that label.
      const hidden = own.width <= 1 || own.height <= 1;
      if (hidden && labels.length === 0) continue;
      let left = hidden ? Infinity : own.left;
      let top = hidden ? Infinity : own.top;
      let right = hidden ? -Infinity : own.right;
      let bottom = hidden ? -Infinity : own.bottom;
      for (const label of labels) {
        const r = label.getBoundingClientRect();
        left = Math.min(left, r.left);
        top = Math.min(top, r.top);
        right = Math.max(right, r.right);
        bottom = Math.max(bottom, r.bottom);
      }
      const width = right - left;
      const height = bottom - top;
      if (width + 0.5 < min || height + 0.5 < min) {
        offenders.push(
          `${name(el)} ${Math.round(width)}x${Math.round(height)}`,
        );
      }
    }
    return offenders;
  }, FINGER);
}

async function expectFingerSized(page: Page, where: string) {
  const offenders = await smallTargets(page);
  expect(offenders, `controls under ${FINGER}px in ${where}`).toEqual([]);
}

/** A menu entry of the phone's menu rail, one tap on its category first. */
async function fromRail(page: Page, category: string, action: string) {
  await page.getByTestId(`app-mobile-menu-rail-${category}`).tap();
  const item = page
    .getByTestId("menu-bar")
    .locator("[data-menubar-dropdown]:not(.u-hidden)")
    .getByTestId(`context-menu-item-${action}`);
  await expect(item).toBeVisible();
  await expectFingerSized(page, `the ${category} menu`);
  await item.tap();
}

async function closeWindow(page: Page, testid: string) {
  await page
    .getByTestId(testid)
    .locator('[data-window-control="close"]')
    .first()
    .tap();
  await expect(page.getByTestId(testid)).toBeHidden();
}

test.describe("controls a finger can hit, on a 360px phone", () => {
  test.use(PHONE_CONTEXT);

  test("every main window's controls are a fingertip square", async ({
    page,
  }) => {
    const chat = await signIn(page, "tap");
    const channel = `#tap${Math.random().toString(36).slice(2, 8)}`;
    await chat.sendMessage(`/join ${channel}`);
    await chat.expectTabSelected(channel);
    await chat.sendMessage("see https://example.com/retro for the IRQ table");

    await expectFingerSized(page, "the chat");
    await shot(page, "chat");

    await page.locator("[data-window-start]").tap();
    await expect(page.locator("[data-window-start-menu]")).toBeVisible();
    await expectFingerSized(page, "the Start menu");
    await shot(page, "start-menu");
    await page.getByTestId("start-menu-tools-submenu").tap();
    await expectFingerSized(page, "the Start menu's Tools");
    await shot(page, "start-menu-tools");
    await page.locator("[data-window-start]").tap();
    await expect(page.locator("[data-window-start-menu]")).toBeHidden();

    await chat.openSearchFromMobileMenu();
    await expectFingerSized(page, "Find");
    await shot(page, "find");
    await closeWindow(page, "search-bar");

    await fromRail(page, "tools", "open_channel_central");
    await expect(chat.channelCentralDialog).toBeVisible();
    await expectFingerSized(page, "Channel Central");
    await shot(page, "channel-central");
    for (const tab of ["modes", "bans"]) {
      const button = chat.channelCentralDialog.locator(
        `button[data-target="${tab}"], button[phx-value-tab="${tab}"]`,
      );
      if ((await button.count()) === 0) continue;
      await button.first().tap();
      await expectFingerSized(page, `Channel Central's ${tab}`);
      await shot(page, `channel-central-${tab}`);
    }
    await closeWindow(page, "channel-central-window");

    await chat.openNotifyListFromCommand();
    await expectFingerSized(page, "the Notify list");
    await shot(page, "notify-list");
    await closeWindow(page, "notify-list-window");

    await fromRail(page, "tools", "toggle_url_catcher");
    await expect(chat.urlCatcherDialog).toBeVisible();
    await expectFingerSized(page, "the URL Catcher");
    await shot(page, "url-catcher");
    await closeWindow(page, "url-catcher-window");

    await fromRail(page, "tools", "open_timers_dialog");
    await expect(page.getByTestId("timers-window")).toBeVisible();
    await expectFingerSized(page, "Timers");
    await shot(page, "timers");
    await closeWindow(page, "timers-window");

    await fromRail(page, "help", "show_about");
    await expect(chat.aboutDialog).toBeVisible();
    await expectFingerSized(page, "About");
    await shot(page, "about");
  });

  test("the help window's controls are a fingertip square", async ({
    page,
  }) => {
    await signIn(page, "taph");
    await fromRail(page, "help", "help_topics");
    await expect(page.getByTestId("help-content-pane")).toBeVisible();
    await expectFingerSized(page, "Help");
    await shot(page, "help");
  });
});
