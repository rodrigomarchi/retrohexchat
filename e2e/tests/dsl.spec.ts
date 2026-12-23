/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC44 [done] Damn Small Linux opens from Start > Accessories, from /dsl, from the Accessories folder on the desktop and from a link (?open=dsl), with DSL's desktop and Open Damn Small Linux in view
 * @flow AC45 [done] Open Damn Small Linux opens Damn Small Linux on the static host in a tab of its own (through /play/dsl); DSL never runs in the chat's page
 * @flow AC46 [done] A visitor who picks Start > Accessories > Damn Small Linux is asked to register
 * @flow AC47 [done] On a phone the Damn Small Linux window and Open Damn Small Linux are in view, with no sideways scroll; a link that opens it (?open=dsl) leaves it in front of the chat
 * @flow AC48 [done] Damn Small Linux explains itself in tabs (DSL, How it works, First steps) and lists its programs by category (Games, Programs, System) as cards with pictures; a card opens the program's sheet in the same tab (where it is in the menu, its keys, how to close it) and Back returns to the cards; the same on a phone
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { ChatPage } from "../pages/ChatPage";

const dslWindow = (page: Page) => page.getByTestId("dsl-window");

async function connected(page: Page) {
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
  );
}

async function openFromStart(page: Page) {
  const entry = page.getByTestId("start-menu-item-open_dsl");
  await new ChatPage(page).openStartGroup(
    page.getByTestId("start-menu-accessories-submenu"),
    entry,
  );
  await entry.click();
  await expect(dslWindow(page)).toBeVisible();
}

async function closeWindow(page: Page) {
  await dslWindow(page).locator('[data-window-control="close"]').click();
  await expect(dslWindow(page)).toHaveCount(0);
}

test("Damn Small Linux opens from everywhere it is listed (AC44)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "kos");
  const page = user.page;
  try {
    await openFromStart(page);
    await expect(page.getByTestId("dsl-sheet-screen")).toBeVisible();
    await expect(page.getByTestId("dsl-open-pc")).toBeInViewport();
    await shot(dslWindow(page), "dsl window");
    await closeWindow(page);

    await user.chat.sendMessage("/dsl");
    await expect(dslWindow(page)).toBeVisible();
    await closeWindow(page);

    await page.getByTestId("desktop-icon-accessories").dblclick();
    const folder = page.getByTestId("desktop-launcher-window-accessories");
    await expect(folder).toBeVisible();
    await folder.getByTestId("desktop-launcher-item-open_dsl").dblclick();
    await expect(dslWindow(page)).toBeVisible();

    const linked = await user.ctx.newPage();
    await linked.goto("/?open=dsl");
    await expect(dslWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("Open Damn Small Linux opens Damn Small Linux on the static host, in a tab of its own (AC45)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "kostab");
  const page = user.page;
  try {
    // A route sees only the first address of a redirect, so the tab's
    // request to /play/dsl is answered here: the server's own answer is read
    // without following it, and the static host is never reached.
    let location: string | undefined;
    await user.ctx.route("**/play/dsl", async (route) => {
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
      page.getByTestId("dsl-open-pc").click(),
    ]);
    await expect(tab.getByTestId("fake-pc")).toBeVisible();
    expect(location).toBe(
      "https://static.retrohexchat.app/arcade/dsl/index.html",
    );
    // The chat's page holds no PC.
    await expect(page.locator("iframe[src*='dsl']")).toHaveCount(0);
    await tab.close();
  } finally {
    await closeUsers([user]);
  }
});

test("a visitor is asked to register for Damn Small Linux (AC46)", async ({
  browser,
}) => {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  try {
    await page.goto("/");
    await connected(page);
    const entry = page.getByTestId("start-menu-item-open_dsl");
    await new ChatPage(page).openStartGroup(
      page.getByTestId("start-menu-accessories-submenu"),
      entry,
    );
    await entry.click();
    await expect(page.getByTestId("document-window-connect")).toBeVisible();
    await expect(page.getByTestId("document-window-connect")).toContainText(
      "Damn Small Linux is for registered members.",
    );
    await expect(dslWindow(page)).toHaveCount(0);
  } finally {
    await ctx.close();
  }
});

test("Damn Small Linux fits a phone (AC47)", async ({ browser }) => {
  const user = await newSignedInUser(browser, "kosph");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });
  try {
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/dsl");
    await input.press("Enter");
    await expect(dslWindow(phone)).toBeVisible();
    await expect(dslWindow(phone)).toBeInViewport({ ratio: 0.95 });
    await expect(phone.getByTestId("dsl-open-pc")).toBeInViewport();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "dsl window on a phone");

    // A link opens it in front: on a phone only the front window shows.
    const linked = await user.ctx.newPage();
    await linked.setViewportSize({ width: 390, height: 844 });
    await linked.goto("/?open=dsl");
    await connected(linked);
    await expect(dslWindow(linked)).toBeVisible();
    await linked.waitForTimeout(1500);
    await expect(dslWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("the window explains Damn Small Linux and opens each program's sheet in place (AC48)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "koscat");
  const page = user.page;
  try {
    await openFromStart(page);
    const win = dslWindow(page);
    await expect(win.getByTestId("dsl-page-dsl")).toBeVisible();
    await shot(win, "dsl tab dsl");

    await win.getByTestId("dsl-tab-safety").click();
    await expect(win.getByTestId("dsl-page-safety")).toBeVisible();
    await shot(win, "dsl tab how it works");

    await win.getByTestId("dsl-tab-first-steps").click();
    await expect(win.getByTestId("dsl-page-first-steps")).toBeVisible();
    await shot(win, "dsl tab first steps");

    await win.getByTestId("dsl-tab-games").click();
    await expect(win.getByTestId("dsl-card-minesweeper")).toBeVisible();
    await shot(win, "dsl tab games");

    await win.getByTestId("dsl-card-minesweeper").click();
    await expect(win.getByTestId("dsl-sheet-minesweeper")).toBeVisible();
    await expect(win.getByTestId("dsl-command")).toContainText(
      "Menu ▸ Games ▸ Minesweeper",
    );
    await expect(win.getByTestId("dsl-sheet-minesweeper")).toContainText(
      "Alt+F1",
    );
    await expect(win.getByTestId("dsl-quit")).toContainText("Q");
    await shot(win, "dsl sheet minesweeper");

    await win.getByTestId("dsl-back").click();
    await expect(win.getByTestId("dsl-card-minesweeper")).toBeVisible();

    for (const tab of ["apps", "system"]) {
      await win.getByTestId(`dsl-tab-${tab}`).click();
      await expect(win.getByTestId(`dsl-category-${tab}`)).toBeVisible();
      await shot(win, `dsl tab ${tab}`);
    }

    const phone = await user.ctx.newPage();
    await phone.setViewportSize({ width: 390, height: 844 });
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/dsl");
    await input.press("Enter");
    const small = dslWindow(phone);
    await expect(small).toBeVisible();
    await shot(phone, "dsl on a phone, first tab");
    await small.getByTestId("dsl-tab-apps").click();
    await small.getByTestId("dsl-card-mtpaint").click();
    await expect(small.getByTestId("dsl-sheet-mtpaint")).toBeVisible();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "dsl sheet on a phone");
  } finally {
    await closeUsers([user]);
  }
});
