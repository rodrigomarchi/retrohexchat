/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC29 [done] KolibriOS opens from Start > Accessories, from /kolibrios, from the Accessories folder on the desktop and from a link (?open=kolibrios), with KolibriOS's desktop and Open KolibriOS in view
 * @flow AC30 [done] Open KolibriOS opens KolibriOS on the static host in a tab of its own (through /play/kolibrios); KolibriOS never runs in the chat's page
 * @flow AC31 [done] A visitor who picks Start > Accessories > KolibriOS is asked to register
 * @flow AC32 [done] On a phone the KolibriOS window and Open KolibriOS are in view, with no sideways scroll; a link that opens it (?open=kolibrios) leaves it in front of the chat
 * @flow AC33 [done] KolibriOS explains itself in tabs (KolibriOS, How it works, First steps) and lists its programs by category (Games, Demos, Accessories, System) as cards with pictures; a card opens the program's sheet in the same tab (where it is in the menu, its RUN path, how to close it) and Back returns to the cards; the same on a phone
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { ChatPage } from "../pages/ChatPage";

const kolibriosWindow = (page: Page) => page.getByTestId("kolibrios-window");

async function connected(page: Page) {
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
  );
}

async function openFromStart(page: Page) {
  const entry = page.getByTestId("start-menu-item-open_kolibrios");
  await new ChatPage(page).openStartGroup(
    page.getByTestId("start-menu-accessories-submenu"),
    entry,
  );
  await entry.click();
  await expect(kolibriosWindow(page)).toBeVisible();
}

async function closeWindow(page: Page) {
  await kolibriosWindow(page).locator('[data-window-control="close"]').click();
  await expect(kolibriosWindow(page)).toHaveCount(0);
}

test("KolibriOS opens from everywhere it is listed (AC29)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "kos");
  const page = user.page;
  try {
    await openFromStart(page);
    await expect(page.getByTestId("kolibrios-sheet-screen")).toBeVisible();
    await expect(page.getByTestId("kolibrios-open-pc")).toBeInViewport();
    await shot(kolibriosWindow(page), "kolibrios window");
    await closeWindow(page);

    await user.chat.sendMessage("/kolibrios");
    await expect(kolibriosWindow(page)).toBeVisible();
    await closeWindow(page);

    await page.getByTestId("desktop-icon-accessories").dblclick();
    const folder = page.getByTestId("desktop-launcher-window-accessories");
    await expect(folder).toBeVisible();
    await folder.getByTestId("desktop-launcher-item-open_kolibrios").dblclick();
    await expect(kolibriosWindow(page)).toBeVisible();

    const linked = await user.ctx.newPage();
    await linked.goto("/?open=kolibrios");
    await expect(kolibriosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("Open KolibriOS opens KolibriOS on the static host, in a tab of its own (AC30)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "kostab");
  const page = user.page;
  try {
    // A route sees only the first address of a redirect, so the tab's
    // request to /play/kolibrios is answered here: the server's own answer is read
    // without following it, and the static host is never reached.
    let location: string | undefined;
    await user.ctx.route("**/play/kolibrios", async (route) => {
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
      page.getByTestId("kolibrios-open-pc").click(),
    ]);
    await expect(tab.getByTestId("fake-pc")).toBeVisible();
    expect(location).toBe(
      "https://static.retrohexchat.app/arcade/kolibrios/index.html",
    );
    // The chat's page holds no PC.
    await expect(page.locator("iframe[src*='kolibrios']")).toHaveCount(0);
    await tab.close();
  } finally {
    await closeUsers([user]);
  }
});

test("a visitor is asked to register for KolibriOS (AC31)", async ({
  browser,
}) => {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  try {
    await page.goto("/");
    await connected(page);
    const entry = page.getByTestId("start-menu-item-open_kolibrios");
    await new ChatPage(page).openStartGroup(
      page.getByTestId("start-menu-accessories-submenu"),
      entry,
    );
    await entry.click();
    await expect(page.getByTestId("document-window-connect")).toBeVisible();
    await expect(page.getByTestId("document-window-connect")).toContainText(
      "KolibriOS",
    );
    await expect(kolibriosWindow(page)).toHaveCount(0);
  } finally {
    await ctx.close();
  }
});

test("KolibriOS fits a phone (AC32)", async ({ browser }) => {
  const user = await newSignedInUser(browser, "kosph");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });
  try {
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/kolibrios");
    await input.press("Enter");
    await expect(kolibriosWindow(phone)).toBeVisible();
    await expect(kolibriosWindow(phone)).toBeInViewport({ ratio: 0.95 });
    await expect(phone.getByTestId("kolibrios-open-pc")).toBeInViewport();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "kolibrios window on a phone");

    // A link opens it in front: on a phone only the front window shows.
    const linked = await user.ctx.newPage();
    await linked.setViewportSize({ width: 390, height: 844 });
    await linked.goto("/?open=kolibrios");
    await connected(linked);
    await expect(kolibriosWindow(linked)).toBeVisible();
    await linked.waitForTimeout(1500);
    await expect(kolibriosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("the window explains KolibriOS and opens each program's sheet in place (AC33)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "koscat");
  const page = user.page;
  try {
    await openFromStart(page);
    const win = kolibriosWindow(page);
    await expect(win.getByTestId("kolibrios-page-kolibrios")).toBeVisible();
    await shot(win, "kolibrios tab kolibrios");

    await win.getByTestId("kolibrios-tab-safety").click();
    await expect(win.getByTestId("kolibrios-page-safety")).toBeVisible();
    await shot(win, "kolibrios tab how it works");

    await win.getByTestId("kolibrios-tab-first-steps").click();
    await expect(win.getByTestId("kolibrios-page-first-steps")).toBeVisible();
    await shot(win, "kolibrios tab first steps");

    await win.getByTestId("kolibrios-tab-games").click();
    await expect(win.getByTestId("kolibrios-card-tetris")).toBeVisible();
    await shot(win, "kolibrios tab games");

    await win.getByTestId("kolibrios-card-tetris").click();
    await expect(win.getByTestId("kolibrios-sheet-tetris")).toBeVisible();
    await expect(win.getByTestId("kolibrios-command")).toContainText(
      "Desktop ▸ TETRIS",
    );
    await expect(win.getByTestId("kolibrios-sheet-tetris")).toContainText(
      "/sys/games/tetris",
    );
    await expect(win.getByTestId("kolibrios-quit")).toContainText("Alt+F4");
    await shot(win, "kolibrios sheet tetris");

    await win.getByTestId("kolibrios-back").click();
    await expect(win.getByTestId("kolibrios-card-tetris")).toBeVisible();

    for (const tab of ["demos", "accessories", "system"]) {
      await win.getByTestId(`kolibrios-tab-${tab}`).click();
      await expect(win.getByTestId(`kolibrios-category-${tab}`)).toBeVisible();
      await shot(win, `kolibrios tab ${tab}`);
    }

    const phone = await user.ctx.newPage();
    await phone.setViewportSize({ width: 390, height: 844 });
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/kolibrios");
    await input.press("Enter");
    const small = kolibriosWindow(phone);
    await expect(small).toBeVisible();
    await shot(phone, "kolibrios on a phone, first tab");
    await small.getByTestId("kolibrios-tab-accessories").click();
    await small.getByTestId("kolibrios-card-animage").click();
    await expect(small.getByTestId("kolibrios-sheet-animage")).toBeVisible();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "kolibrios sheet on a phone");
  } finally {
    await closeUsers([user]);
  }
});
