/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC39 [done] Atari ST opens from Start > Accessories, from /atarist, from the Accessories folder on the desktop and from a link (?open=atarist), with the Atari ST's desktop and Open the Atari ST in view
 * @flow AC40 [done] Open the Atari ST opens the Atari ST on the static host in a tab of its own (through /play/atarist); the Atari ST never runs in the chat's page
 * @flow AC41 [done] A visitor who picks Start > Accessories > Atari ST is asked to register
 * @flow AC42 [done] On a phone the Atari ST window and Open the Atari ST are in view, with no sideways scroll; a link that opens it (?open=atarist) leaves it in front of the chat
 * @flow AC43 [done] Atari ST explains itself in tabs (Atari ST, How it works, First steps) and lists its programs by category (Games, Demos, System) as cards with pictures; a card opens the program's sheet in the same tab (which disk to pick, its keys, how to leave it) and Back returns to the cards; the same on a phone
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { ChatPage } from "../pages/ChatPage";

const ataristWindow = (page: Page) => page.getByTestId("atarist-window");

async function connected(page: Page) {
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
  );
}

async function openFromStart(page: Page) {
  const entry = page.getByTestId("start-menu-item-open_atarist");
  await new ChatPage(page).openStartGroup(
    page.getByTestId("start-menu-accessories-submenu"),
    entry,
  );
  await entry.click();
  await expect(ataristWindow(page)).toBeVisible();
}

async function closeWindow(page: Page) {
  await ataristWindow(page).locator('[data-window-control="close"]').click();
  await expect(ataristWindow(page)).toHaveCount(0);
}

test("Atari ST opens from everywhere it is listed (AC39)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "st5");
  const page = user.page;
  try {
    await openFromStart(page);
    await expect(page.getByTestId("atarist-sheet-screen")).toBeVisible();
    await expect(page.getByTestId("atarist-open-pc")).toBeInViewport();
    await shot(ataristWindow(page), "atarist window");
    await closeWindow(page);

    await user.chat.sendMessage("/atarist");
    await expect(ataristWindow(page)).toBeVisible();
    await closeWindow(page);

    await page.getByTestId("desktop-icon-accessories").dblclick();
    const folder = page.getByTestId("desktop-launcher-window-accessories");
    await expect(folder).toBeVisible();
    await folder.getByTestId("desktop-launcher-item-open_atarist").dblclick();
    await expect(ataristWindow(page)).toBeVisible();

    const linked = await user.ctx.newPage();
    await linked.goto("/?open=atarist");
    await expect(ataristWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("Open the Atari ST opens Atari ST on the static host, in a tab of its own (AC40)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "sttab5");
  const page = user.page;
  try {
    // A route sees only the first address of a redirect, so the tab's
    // request to /play/atarist is answered here: the server's own answer is read
    // without following it, and the static host is never reached.
    let location: string | undefined;
    await user.ctx.route("**/play/atarist", async (route) => {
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
      page.getByTestId("atarist-open-pc").click(),
    ]);
    await expect(tab.getByTestId("fake-pc")).toBeVisible();
    expect(location).toBe(
      "https://static.retrohexchat.app/arcade/atarist/index.html",
    );
    // The chat's page holds no PC.
    await expect(page.locator("iframe[src*='atarist']")).toHaveCount(0);
    await tab.close();
  } finally {
    await closeUsers([user]);
  }
});

test("a visitor is asked to register for Atari ST (AC41)", async ({
  browser,
}) => {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  try {
    await page.goto("/");
    await connected(page);
    const entry = page.getByTestId("start-menu-item-open_atarist");
    await new ChatPage(page).openStartGroup(
      page.getByTestId("start-menu-accessories-submenu"),
      entry,
    );
    await entry.click();
    await expect(page.getByTestId("document-window-connect")).toBeVisible();
    await expect(page.getByTestId("document-window-connect")).toContainText(
      "Atari ST",
    );
    await expect(ataristWindow(page)).toHaveCount(0);
  } finally {
    await ctx.close();
  }
});

test("Atari ST fits a phone (AC42)", async ({ browser }) => {
  const user = await newSignedInUser(browser, "stph5");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });
  try {
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/atarist");
    await input.press("Enter");
    await expect(ataristWindow(phone)).toBeVisible();
    await expect(ataristWindow(phone)).toBeInViewport({ ratio: 0.95 });
    await expect(phone.getByTestId("atarist-open-pc")).toBeInViewport();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "atarist window on a phone");

    // A link opens it in front: on a phone only the front window shows.
    const linked = await user.ctx.newPage();
    await linked.setViewportSize({ width: 390, height: 844 });
    await linked.goto("/?open=atarist");
    await connected(linked);
    await expect(ataristWindow(linked)).toBeVisible();
    await linked.waitForTimeout(1500);
    await expect(ataristWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("the window explains Atari ST and opens each program's sheet in place (AC43)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "stcat5");
  const page = user.page;
  try {
    await openFromStart(page);
    const win = ataristWindow(page);
    await expect(win.getByTestId("atarist-page-atarist")).toBeVisible();
    await shot(win, "atarist tab atarist");

    await win.getByTestId("atarist-tab-safety").click();
    await expect(win.getByTestId("atarist-page-safety")).toBeVisible();
    await shot(win, "atarist tab how it works");

    await win.getByTestId("atarist-tab-first-steps").click();
    await expect(win.getByTestId("atarist-page-first-steps")).toBeVisible();
    await shot(win, "atarist tab first steps");

    await win.getByTestId("atarist-tab-games").click();
    await expect(win.getByTestId("atarist-card-nova")).toBeVisible();
    await shot(win, "atarist tab games");

    await win.getByTestId("atarist-card-nova").click();
    await expect(win.getByTestId("atarist-sheet-nova")).toBeVisible();
    await expect(win.getByTestId("atarist-command")).toContainText(
      "Disk ▸ Nova Defense",
    );
    await expect(win.getByTestId("atarist-sheet-nova")).toContainText(
      "Pick Nova Defense in the Disk list",
    );
    await expect(win.getByTestId("atarist-quit")).toContainText(
      "Pick another disk",
    );
    await shot(win, "atarist sheet nova");

    await win.getByTestId("atarist-back").click();
    await expect(win.getByTestId("atarist-card-nova")).toBeVisible();

    for (const tab of ["demos", "system"]) {
      await win.getByTestId(`atarist-tab-${tab}`).click();
      await expect(win.getByTestId(`atarist-category-${tab}`)).toBeVisible();
      await shot(win, `atarist tab ${tab}`);
    }

    const phone = await user.ctx.newPage();
    await phone.setViewportSize({ width: 390, height: 844 });
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/atarist");
    await input.press("Enter");
    const small = ataristWindow(phone);
    await expect(small).toBeVisible();
    await shot(phone, "atarist on a phone, first tab");
    await small.getByTestId("atarist-tab-demos").click();
    await small.getByTestId("atarist-card-stepback").click();
    await expect(small.getByTestId("atarist-sheet-stepback")).toBeVisible();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "atarist sheet on a phone");
  } finally {
    await closeUsers([user]);
  }
});
