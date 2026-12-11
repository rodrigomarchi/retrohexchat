/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC17 [done] The DOS Prompt opens from Start > Accessories, from /dos, from the Accessories folder on the desktop and from a link (?open=dos), with the PC's screen and Open the PC in view
 * @flow AC20 [done] Open the PC opens the PC on the static host in a tab of its own (through /play/dos); the PC never runs in the chat's page
 * @flow AC21 [done] A visitor who picks Start > Accessories > DOS Prompt is asked to register
 * @flow AC22 [done] On a phone the DOS Prompt's window and Open the PC are in view, with no sideways scroll; a link that opens it (?open=dos) leaves it in front of the chat
 * @flow AC23 [done] The DOS Prompt explains itself in tabs (FreeDOS, How it works, First steps) and lists the programs by category as cards; a card opens the program's sheet in the same tab (command, keys, how to leave it) and Back returns to the cards; the same on a phone, the tabs in rows
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { ChatPage } from "../pages/ChatPage";

const dosWindow = (page: Page) => page.getByTestId("dos-window");

async function connected(page: Page) {
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
  );
}

async function openFromStart(page: Page) {
  const entry = page.getByTestId("start-menu-item-open_dos");
  await new ChatPage(page).openStartGroup(
    page.getByTestId("start-menu-accessories-submenu"),
    entry,
  );
  await entry.click();
  await expect(dosWindow(page)).toBeVisible();
}

async function closeWindow(page: Page) {
  await dosWindow(page).locator('[data-window-control="close"]').click();
  await expect(dosWindow(page)).toHaveCount(0);
}

test("the DOS Prompt opens from everywhere it is listed (AC17)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "dos");
  const page = user.page;
  try {
    await openFromStart(page);
    await expect(page.getByTestId("dos-sheet-screen")).toBeVisible();
    await expect(page.getByTestId("dos-open-pc")).toBeInViewport();
    await shot(dosWindow(page), "dos prompt window");
    await closeWindow(page);

    await user.chat.sendMessage("/dos");
    await expect(dosWindow(page)).toBeVisible();
    await closeWindow(page);

    await page.getByTestId("desktop-icon-accessories").dblclick();
    const folder = page.getByTestId("desktop-launcher-window-accessories");
    await expect(folder).toBeVisible();
    await folder.getByTestId("desktop-launcher-item-open_dos").dblclick();
    await expect(dosWindow(page)).toBeVisible();

    const linked = await user.ctx.newPage();
    await linked.goto("/?open=dos");
    await expect(dosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("Open the PC opens it on the static host, in a tab of its own (AC20)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "dostab");
  const page = user.page;
  try {
    // A route sees only the first address of a redirect, so the tab's
    // request to /play/dos is answered here: the server's own answer is read
    // without following it, and the static host is never reached.
    let location: string | undefined;
    await user.ctx.route("**/play/dos", async (route) => {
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
      page.getByTestId("dos-open-pc").click(),
    ]);
    await expect(tab.getByTestId("fake-pc")).toBeVisible();
    expect(location).toBe(
      "https://static.retrohexchat.app/arcade/freedos/index.html",
    );
    // The chat's page holds no PC.
    await expect(page.locator("iframe[src*='freedos']")).toHaveCount(0);
    await tab.close();
  } finally {
    await closeUsers([user]);
  }
});

test("a visitor is asked to register for the DOS Prompt (AC21)", async ({
  browser,
}) => {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  try {
    await page.goto("/");
    await connected(page);
    const entry = page.getByTestId("start-menu-item-open_dos");
    await new ChatPage(page).openStartGroup(
      page.getByTestId("start-menu-accessories-submenu"),
      entry,
    );
    await entry.click();
    await expect(page.getByTestId("document-window-connect")).toBeVisible();
    await expect(page.getByTestId("document-window-connect")).toContainText(
      "DOS Prompt",
    );
    await expect(dosWindow(page)).toHaveCount(0);
  } finally {
    await ctx.close();
  }
});

test("the DOS Prompt fits a phone (AC22)", async ({ browser }) => {
  const user = await newSignedInUser(browser, "dosph");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });
  try {
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/dos");
    await input.press("Enter");
    await expect(dosWindow(phone)).toBeVisible();
    await expect(dosWindow(phone)).toBeInViewport({ ratio: 0.95 });
    await expect(phone.getByTestId("dos-open-pc")).toBeInViewport();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "dos window on a phone");

    // A link opens it in front: on a phone only the front window shows.
    const linked = await user.ctx.newPage();
    await linked.setViewportSize({ width: 390, height: 844 });
    await linked.goto("/?open=dos");
    await connected(linked);
    await expect(dosWindow(linked)).toBeVisible();
    await linked.waitForTimeout(1500);
    await expect(dosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("the window explains DOS and opens each program's sheet in place (AC23)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "doscat");
  const page = user.page;
  try {
    await openFromStart(page);
    const win = dosWindow(page);
    await expect(win.getByTestId("dos-page-freedos")).toBeVisible();
    await shot(win, "dos tab freedos");

    await win.getByTestId("dos-tab-safety").click();
    await expect(win.getByTestId("dos-page-safety")).toBeVisible();
    await shot(win, "dos tab how it works");

    await win.getByTestId("dos-tab-first-steps").click();
    await expect(win.getByTestId("dos-page-first-steps")).toBeVisible();
    await shot(win, "dos tab first steps");

    await win.getByTestId("dos-tab-puzzles").click();
    await expect(win.getByTestId("dos-card-vitetris")).toBeVisible();
    await shot(win, "dos tab puzzles");

    await win.getByTestId("dos-card-vitetris").click();
    await expect(win.getByTestId("dos-sheet-vitetris")).toBeVisible();
    await expect(win.getByTestId("dos-command")).toContainText("VITETRIS");
    await shot(win, "dos sheet vitetris");

    await win.getByTestId("dos-back").click();
    await expect(win.getByTestId("dos-card-vitetris")).toBeVisible();

    // A series keeps its other games on its sheet, each with its command.
    await win.getByTestId("dos-tab-action").click();
    await win.getByTestId("dos-card-kroz").click();
    await expect(win.getByTestId("dos-variants")).toContainText("CAVERNS");
    await expect(win.getByTestId("dos-variants")).toContainText(
      "Return to Kroz",
    );
    await shot(win, "dos sheet kroz with its series");
    await win.getByTestId("dos-back").click();

    for (const tab of [
      "action",
      "adventures",
      "desktops",
      "editors",
      "tools",
      "programming",
    ]) {
      await win.getByTestId(`dos-tab-${tab}`).click();
      await expect(win.getByTestId(`dos-category-${tab}`)).toBeVisible();
      await shot(win, `dos tab ${tab}`);
    }

    const phone = await user.ctx.newPage();
    await phone.setViewportSize({ width: 390, height: 844 });
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/dos");
    await input.press("Enter");
    const small = dosWindow(phone);
    await expect(small).toBeVisible();
    await shot(phone, "dos on a phone, first tab");
    await small.getByTestId("dos-tab-adventures").click();
    await small.getByTestId("dos-card-nethack").click();
    await expect(small.getByTestId("dos-sheet-nethack")).toBeVisible();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "dos sheet on a phone");
  } finally {
    await closeUsers([user]);
  }
});
