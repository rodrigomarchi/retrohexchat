/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC49 [done] PDP-11 opens from Start > Accessories, from /pdp11, from the Accessories folder on the desktop and from a link (?open=pdp11), with the PDP-11's desktop and Open the PDP-11 in view
 * @flow AC50 [done] Open the PDP-11 opens the PDP-11 on the static host in a tab of its own (through /play/pdp11); the PDP-11 never runs in the chat's page
 * @flow AC51 [done] A visitor who picks Start > Accessories > PDP-11 is asked to register
 * @flow AC52 [done] On a phone the PDP-11 window and Open the PDP-11 are in view, with no sideways scroll; a link that opens it (?open=pdp11) leaves it in front of the chat
 * @flow AC53 [done] PDP-11 explains itself in tabs (PDP-11, How it works, First steps) and lists its programs by category (Games, Tools) as cards with pictures; a card opens the program's sheet in the same tab (which system, its command, how to stop it) and Back returns to the cards; the same on a phone
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { ChatPage } from "../pages/ChatPage";

const pdp11Window = (page: Page) => page.getByTestId("pdp11-window");

async function connected(page: Page) {
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
  );
}

async function openFromStart(page: Page) {
  const entry = page.getByTestId("start-menu-item-open_pdp11");
  await new ChatPage(page).openStartGroup(
    page.getByTestId("start-menu-accessories-submenu"),
    entry,
  );
  await entry.click();
  await expect(pdp11Window(page)).toBeVisible();
}

async function closeWindow(page: Page) {
  await pdp11Window(page).locator('[data-window-control="close"]').click();
  await expect(pdp11Window(page)).toHaveCount(0);
}

test("PDP-11 opens from everywhere it is listed (AC49)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "kos");
  const page = user.page;
  try {
    await openFromStart(page);
    await expect(page.getByTestId("pdp11-sheet-screen")).toBeVisible();
    await expect(page.getByTestId("pdp11-open-pc")).toBeInViewport();
    await shot(pdp11Window(page), "pdp11 window");
    await closeWindow(page);

    await user.chat.sendMessage("/pdp11");
    await expect(pdp11Window(page)).toBeVisible();
    await closeWindow(page);

    await page.getByTestId("desktop-icon-accessories").dblclick();
    const folder = page.getByTestId("desktop-launcher-window-accessories");
    await expect(folder).toBeVisible();
    await folder.getByTestId("desktop-launcher-item-open_pdp11").dblclick();
    await expect(pdp11Window(page)).toBeVisible();

    const linked = await user.ctx.newPage();
    await linked.goto("/?open=pdp11");
    await expect(pdp11Window(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("Open the PDP-11 opens PDP-11 on the static host, in a tab of its own (AC50)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "kostab");
  const page = user.page;
  try {
    // A route sees only the first address of a redirect, so the tab's
    // request to /play/pdp11 is answered here: the server's own answer is read
    // without following it, and the static host is never reached.
    let location: string | undefined;
    await user.ctx.route("**/play/pdp11", async (route) => {
      const response = await route.fetch({ maxRedirects: 0 });
      location = response.headers()["location"];
      await route.fulfill({
        contentType: "text/html",
        body: '<!doctype html><p data-testid="fake-pc">PC</p>',
      });
    });

    await openFromStart(page);
    const [tab] = await Promise.all([
      user.ctx.waitForEvent("page"),
      page.getByTestId("pdp11-open-pc").click(),
    ]);
    await expect(tab.getByTestId("fake-pc")).toBeVisible();
    expect(location).toBe(
      "https://static.retrohexchat.app/arcade/pdp11/index.html",
    );
    // The chat's page holds no PC.
    await expect(page.locator("iframe[src*='pdp11']")).toHaveCount(0);
    await tab.close();
  } finally {
    await closeUsers([user]);
  }
});

test("a visitor is asked to register for PDP-11 (AC51)", async ({
  browser,
}) => {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  try {
    await page.goto("/");
    await connected(page);
    const entry = page.getByTestId("start-menu-item-open_pdp11");
    await new ChatPage(page).openStartGroup(
      page.getByTestId("start-menu-accessories-submenu"),
      entry,
    );
    await entry.click();
    await expect(page.getByTestId("document-window-connect")).toBeVisible();
    await expect(page.getByTestId("document-window-connect")).toContainText(
      "The PDP-11 is for registered members.",
    );
    await expect(pdp11Window(page)).toHaveCount(0);
  } finally {
    await ctx.close();
  }
});

test("PDP-11 fits a phone (AC52)", async ({ browser }) => {
  const user = await newSignedInUser(browser, "kosph");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });
  try {
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/pdp11");
    await input.press("Enter");
    await expect(pdp11Window(phone)).toBeVisible();
    await expect(pdp11Window(phone)).toBeInViewport({ ratio: 0.95 });
    await expect(phone.getByTestId("pdp11-open-pc")).toBeInViewport();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "pdp11 window on a phone");

    // A link opens it in front: on a phone only the front window shows.
    const linked = await user.ctx.newPage();
    await linked.setViewportSize({ width: 390, height: 844 });
    await linked.goto("/?open=pdp11");
    await connected(linked);
    await expect(pdp11Window(linked)).toBeVisible();
    await linked.waitForTimeout(1500);
    await expect(pdp11Window(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("the window explains PDP-11 and opens each program's sheet in place (AC53)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "koscat");
  const page = user.page;
  try {
    await openFromStart(page);
    const win = pdp11Window(page);
    await expect(win.getByTestId("pdp11-page-pdp11")).toBeVisible();
    await shot(win, "pdp11 tab pdp11");

    await win.getByTestId("pdp11-tab-safety").click();
    await expect(win.getByTestId("pdp11-page-safety")).toBeVisible();
    await shot(win, "pdp11 tab how it works");

    await win.getByTestId("pdp11-tab-first-steps").click();
    await expect(win.getByTestId("pdp11-page-first-steps")).toBeVisible();
    await shot(win, "pdp11 tab first steps");

    await win.getByTestId("pdp11-tab-games").click();
    await expect(win.getByTestId("pdp11-card-adventure")).toBeVisible();
    await shot(win, "pdp11 tab games");

    await win.getByTestId("pdp11-card-adventure").click();
    await expect(win.getByTestId("pdp11-sheet-adventure")).toBeVisible();
    await expect(win.getByTestId("pdp11-command")).toContainText(
      "System ▸ 2.11BSD",
    );
    await expect(win.getByTestId("pdp11-sheet-adventure")).toContainText(
      "/usr/games/adventure",
    );
    await expect(win.getByTestId("pdp11-quit")).toContainText("quit");
    await shot(win, "pdp11 sheet adventure");

    await win.getByTestId("pdp11-back").click();
    await expect(win.getByTestId("pdp11-card-adventure")).toBeVisible();

    for (const tab of ["tools"]) {
      await win.getByTestId(`pdp11-tab-${tab}`).click();
      await expect(win.getByTestId(`pdp11-category-${tab}`)).toBeVisible();
      await shot(win, `pdp11 tab ${tab}`);
    }

    const phone = await user.ctx.newPage();
    await phone.setViewportSize({ width: 390, height: 844 });
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/pdp11");
    await input.press("Enter");
    const small = pdp11Window(phone);
    await expect(small).toBeVisible();
    await shot(phone, "pdp11 on a phone, first tab");
    await small.getByTestId("pdp11-tab-tools").click();
    await small.getByTestId("pdp11-card-cc").click();
    await expect(small.getByTestId("pdp11-sheet-cc")).toBeVisible();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "pdp11 sheet on a phone");
  } finally {
    await closeUsers([user]);
  }
});
