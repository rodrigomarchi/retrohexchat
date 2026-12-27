/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC34 [done] RISC OS opens from Start > Accessories, from /riscos, from the Accessories folder on the desktop and from a link (?open=riscos), with the Risc PC's desktop and Open RISC OS in view
 * @flow AC35 [done] Open RISC OS opens the Risc PC on the static host in a tab of its own (through /play/riscos); the Risc PC never runs in the chat's page
 * @flow AC36 [done] A visitor who picks Start > Accessories > RISC OS is asked to register
 * @flow AC37 [done] On a phone the RISC OS window and Open RISC OS are in view, with no sideways scroll; a link that opens it (?open=riscos) leaves it in front of the chat
 * @flow AC38 [done] RISC OS explains itself in tabs (RISC OS, How it works, First steps) and lists its programs by category (Games, Accessories, System) as cards with pictures; a card opens the program's sheet in the same tab (where it is from the icon bar, its command line, how to close it) and Back returns to the cards; the same on a phone
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { ChatPage } from "../pages/ChatPage";

const riscosWindow = (page: Page) => page.getByTestId("riscos-window");

async function connected(page: Page) {
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
  );
}

async function openFromStart(page: Page) {
  const entry = page.getByTestId("start-menu-item-open_riscos");
  await new ChatPage(page).openStartGroup(
    page.getByTestId("start-menu-accessories-submenu"),
    entry,
  );
  await entry.click();
  await expect(riscosWindow(page)).toBeVisible();
}

async function closeWindow(page: Page) {
  await riscosWindow(page).locator('[data-window-control="close"]').click();
  await expect(riscosWindow(page)).toHaveCount(0);
}

test("RISC OS opens from everywhere it is listed (AC34)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "ros5");
  const page = user.page;
  try {
    await openFromStart(page);
    await expect(page.getByTestId("riscos-sheet-screen")).toBeVisible();
    await expect(page.getByTestId("riscos-open-pc")).toBeInViewport();
    await shot(riscosWindow(page), "riscos window");
    await closeWindow(page);

    await user.chat.sendMessage("/riscos");
    await expect(riscosWindow(page)).toBeVisible();
    await closeWindow(page);

    await page.getByTestId("desktop-icon-accessories").dblclick();
    const folder = page.getByTestId("desktop-launcher-window-accessories");
    await expect(folder).toBeVisible();
    await folder.getByTestId("desktop-launcher-item-open_riscos").dblclick();
    await expect(riscosWindow(page)).toBeVisible();

    const linked = await user.ctx.newPage();
    await linked.goto("/?open=riscos");
    await expect(riscosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("Open RISC OS opens RISC OS on the static host, in a tab of its own (AC35)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "rostab5");
  const page = user.page;
  try {
    // A route sees only the first address of a redirect, so the tab's
    // request to /play/riscos is answered here: the server's own answer is read
    // without following it, and the static host is never reached.
    let location: string | undefined;
    await user.ctx.route("**/play/riscos", async (route) => {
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
      page.getByTestId("riscos-open-pc").click(),
    ]);
    await expect(tab.getByTestId("fake-pc")).toBeVisible();
    expect(location).toBe(
      "https://static.retrohexchat.app/arcade/riscos/index.html",
    );
    // The chat's page holds no PC.
    await expect(page.locator("iframe[src*='riscos']")).toHaveCount(0);
    await tab.close();
  } finally {
    await closeUsers([user]);
  }
});

test("a visitor is asked to register for RISC OS (AC36)", async ({
  browser,
}) => {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  try {
    await page.goto("/");
    await connected(page);
    const entry = page.getByTestId("start-menu-item-open_riscos");
    await new ChatPage(page).openStartGroup(
      page.getByTestId("start-menu-accessories-submenu"),
      entry,
    );
    await entry.click();
    await expect(page.getByTestId("document-window-connect")).toBeVisible();
    await expect(page.getByTestId("document-window-connect")).toContainText(
      "RISC OS",
    );
    await expect(riscosWindow(page)).toHaveCount(0);
  } finally {
    await ctx.close();
  }
});

test("RISC OS fits a phone (AC37)", async ({ browser }) => {
  const user = await newSignedInUser(browser, "rosph5");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });
  try {
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/riscos");
    await input.press("Enter");
    await expect(riscosWindow(phone)).toBeVisible();
    await expect(riscosWindow(phone)).toBeInViewport({ ratio: 0.95 });
    await expect(phone.getByTestId("riscos-open-pc")).toBeInViewport();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "riscos window on a phone");

    // A link opens it in front: on a phone only the front window shows.
    const linked = await user.ctx.newPage();
    await linked.setViewportSize({ width: 390, height: 844 });
    await linked.goto("/?open=riscos");
    await connected(linked);
    await expect(riscosWindow(linked)).toBeVisible();
    await linked.waitForTimeout(1500);
    await expect(riscosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("the window explains RISC OS and opens each program's sheet in place (AC38)", async ({
  browser,
}) => {
  const user = await newSignedInUser(browser, "roscat5");
  const page = user.page;
  try {
    await openFromStart(page);
    const win = riscosWindow(page);
    await expect(win.getByTestId("riscos-page-riscos")).toBeVisible();
    await shot(win, "riscos tab riscos");

    await win.getByTestId("riscos-tab-safety").click();
    await expect(win.getByTestId("riscos-page-safety")).toBeVisible();
    await shot(win, "riscos tab how it works");

    await win.getByTestId("riscos-tab-first-steps").click();
    await expect(win.getByTestId("riscos-page-first-steps")).toBeVisible();
    await shot(win, "riscos tab first steps");

    await win.getByTestId("riscos-tab-games").click();
    await expect(win.getByTestId("riscos-card-minehunt")).toBeVisible();
    await shot(win, "riscos tab games");

    await win.getByTestId("riscos-card-minehunt").click();
    await expect(win.getByTestId("riscos-sheet-minehunt")).toBeVisible();
    await expect(win.getByTestId("riscos-command")).toContainText(
      "Icon bar ▸ HostFS ▸ Diversions ▸ !MineHunt",
    );
    await expect(win.getByTestId("riscos-sheet-minehunt")).toContainText(
      "Filer_Run HostFS:$.Diversions.!MineHunt",
    );
    await expect(win.getByTestId("riscos-quit")).toContainText("close button");
    await shot(win, "riscos sheet minehunt");

    await win.getByTestId("riscos-back").click();
    await expect(win.getByTestId("riscos-card-minehunt")).toBeVisible();

    for (const tab of ["accessories", "system"]) {
      await win.getByTestId(`riscos-tab-${tab}`).click();
      await expect(win.getByTestId(`riscos-category-${tab}`)).toBeVisible();
      await shot(win, `riscos tab ${tab}`);
    }

    await win.getByTestId("riscos-card-sparkfs").click();
    await expect(win.getByTestId("riscos-command")).toContainText(
      "Icon bar ▸ HostFS ▸ Utilities ▸ !SparkFS",
    );
    await shot(win, "riscos sheet sparkfs");

    const phone = await user.ctx.newPage();
    await phone.setViewportSize({ width: 390, height: 844 });
    await phone.goto("/");
    await connected(phone);
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/riscos");
    await input.press("Enter");
    const small = riscosWindow(phone);
    await expect(small).toBeVisible();
    await shot(phone, "riscos on a phone, first tab");
    await small.getByTestId("riscos-tab-accessories").click();
    await small.getByTestId("riscos-card-draw").click();
    await expect(small.getByTestId("riscos-sheet-draw")).toBeVisible();
    expect(
      await phone.evaluate(
        () => document.documentElement.scrollWidth <= window.innerWidth,
      ),
    ).toBe(true);
    await shot(phone, "riscos sheet on a phone");
  } finally {
    await closeUsers([user]);
  }
});
