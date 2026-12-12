/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC24 [done] ReactOS opens from Start > Accessories, from /reactos, from the Accessories folder on the desktop and from a link (?open=reactos), with the PC's desktop and Open the PC in view
 * @flow AC25 [done] Open the PC opens the ReactOS PC on the static host in a tab of its own (through /play/reactos); the PC never runs in the chat's page
 * @flow AC26 [done] A visitor who picks Start > Accessories > ReactOS is asked to register
 * @flow AC27 [done] On a phone the ReactOS window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=reactos) leaves it in front of the chat
 * @flow AC28 [done] ReactOS explains itself in tabs (ReactOS, How it works, First steps) and lists its programs by category as cards with pictures; a card opens the program's sheet in the same tab (where it is in the Start menu, its Run command, how to close it) and Back returns to the cards; the same on a phone
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { ChatPage } from "../pages/ChatPage";

const reactosWindow = (page: Page) => page.getByTestId("reactos-window");

async function connected(page: Page) {
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
  );
}

async function openFromStart(page: Page) {
  const entry = page.getByTestId("start-menu-item-open_reactos");
  await new ChatPage(page).openStartGroup(
    page.getByTestId("start-menu-accessories-submenu"),
    entry,
  );
  await entry.click();
  await expect(reactosWindow(page)).toBeVisible();
}

async function closeWindow(page: Page) {
  await reactosWindow(page).locator('[data-window-control="close"]').click();
  await expect(reactosWindow(page)).toHaveCount(0);
}

test("ReactOS opens from everywhere it is listed (AC24)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "ros");
  const page = user.page;
  try {
    await openFromStart(page);
    await expect(page.getByTestId("reactos-sheet-screen")).toBeVisible();
    await expect(page.getByTestId("reactos-open-pc")).toBeInViewport();
    await shot(reactosWindow(page), "reactos window");
    await closeWindow(page);

    await user.chat.sendMessage("/reactos");
    await expect(reactosWindow(page)).toBeVisible();
    await closeWindow(page);

    await page.getByTestId("desktop-icon-accessories").dblclick();
    const folder = page.getByTestId("desktop-launcher-window-accessories");
    await expect(folder).toBeVisible();
    await folder.getByTestId("desktop-launcher-item-open_reactos").dblclick();
    await expect(reactosWindow(page)).toBeVisible();

    const linked = await user.ctx.newPage();
    await linked.goto("/?open=reactos");
    await expect(reactosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("Open the PC opens ReactOS on the static host, in a tab of its own (AC25)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "rostab");
  const page = user.page;
  try {
    // A route sees only the first address of a redirect, so the tab's
    // request to /play/reactos is answered here: the server's own answer is read
    // without following it, and the static host is never reached.
    let location: string | undefined;
    await user.ctx.route("**/play/reactos", async (route) => {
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
      page.getByTestId("reactos-open-pc").click(),
    ]);
    await expect(tab.getByTestId("fake-pc")).toBeVisible();
    expect(location).toBe(
      "https://static.retrohexchat.app/arcade/reactos/index.html",
    );
    // The chat's page holds no PC.
    await expect(page.locator("iframe[src*='reactos']")).toHaveCount(0);
    await tab.close();
  } finally {
    await closeUsers([user]);
  }
});

test("a visitor is asked to register for ReactOS (AC26)", async ({
  browser,
}) => {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  try {
    await page.goto("/");
    await connected(page);
    const entry = page.getByTestId("start-menu-item-open_reactos");
    await new ChatPage(page).openStartGroup(
      page.getByTestId("start-menu-accessories-submenu"),
      entry,
    );
    await entry.click();
    await expect(page.getByTestId("document-window-connect")).toBeVisible();
    await expect(page.getByTestId("document-window-connect")).toContainText(
      "ReactOS",
    );
    await expect(reactosWindow(page)).toHaveCount(0);
  } finally {
    await ctx.close();
  }
});

test("ReactOS fits a phone (AC27)", async ({ browser }) => {
  const user = await newSignedInUser(browser, "rosph");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });
  try {
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/reactos");
    await input.press("Enter");
    await expect(reactosWindow(phone)).toBeVisible();
    await expect(reactosWindow(phone)).toBeInViewport({ ratio: 0.95 });
    await expect(phone.getByTestId("reactos-open-pc")).toBeInViewport();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "reactos window on a phone");

    // A link opens it in front: on a phone only the front window shows.
    const linked = await user.ctx.newPage();
    await linked.setViewportSize({ width: 390, height: 844 });
    await linked.goto("/?open=reactos");
    await connected(linked);
    await expect(reactosWindow(linked)).toBeVisible();
    await linked.waitForTimeout(1500);
    await expect(reactosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("the window explains ReactOS and opens each program's sheet in place (AC28)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "roscat");
  const page = user.page;
  try {
    await openFromStart(page);
    const win = reactosWindow(page);
    await expect(win.getByTestId("reactos-page-reactos")).toBeVisible();
    await shot(win, "reactos tab reactos");

    await win.getByTestId("reactos-tab-safety").click();
    await expect(win.getByTestId("reactos-page-safety")).toBeVisible();
    await shot(win, "reactos tab how it works");

    await win.getByTestId("reactos-tab-first-steps").click();
    await expect(win.getByTestId("reactos-page-first-steps")).toBeVisible();
    await shot(win, "reactos tab first steps");

    await win.getByTestId("reactos-tab-games").click();
    await expect(win.getByTestId("reactos-card-solitaire")).toBeVisible();
    await shot(win, "reactos tab games");

    await win.getByTestId("reactos-card-solitaire").click();
    await expect(win.getByTestId("reactos-sheet-solitaire")).toBeVisible();
    await expect(win.getByTestId("reactos-command")).toContainText(
      "Start ▸ Programs ▸ Games ▸ Solitaire",
    );
    await expect(win.getByTestId("reactos-quit")).toContainText("Alt+F4");
    await shot(win, "reactos sheet solitaire");

    await win.getByTestId("reactos-back").click();
    await expect(win.getByTestId("reactos-card-solitaire")).toBeVisible();

    for (const tab of ["accessories", "system", "screensavers"]) {
      await win.getByTestId(`reactos-tab-${tab}`).click();
      await expect(win.getByTestId(`reactos-category-${tab}`)).toBeVisible();
      await shot(win, `reactos tab ${tab}`);
    }

    const phone = await user.ctx.newPage();
    await phone.setViewportSize({ width: 390, height: 844 });
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/reactos");
    await input.press("Enter");
    const small = reactosWindow(phone);
    await expect(small).toBeVisible();
    await shot(phone, "reactos on a phone, first tab");
    await small.getByTestId("reactos-tab-accessories").click();
    await small.getByTestId("reactos-card-paint").click();
    await expect(small.getByTestId("reactos-sheet-paint")).toBeVisible();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "reactos sheet on a phone");
  } finally {
    await closeUsers([user]);
  }
});
