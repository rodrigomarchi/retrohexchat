/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC17 [done] The DOS Prompt opens from Start > Accessories, from /dos, from the Accessories folder on the desktop and from a link (?open=dos), on its sheet with the PC off; Switch on puts the PC in the window and what is typed goes to the PC, never to the composer
 * @flow AC18 [done] Another window dragged across the PC's screen follows the pointer the whole way; a click on the PC's screen brings the DOS window to the front
 * @flow AC19 [done] With the PC on, closing the window asks first (Cancel keeps the PC, Switch off closes the window and the PC starts afresh next time), Restart asks and then starts the PC again, and Full screen shows the PC's screen alone
 * @flow AC20 [done] Open in a tab opens the PC on the static host in a tab of its own
 * @flow AC21 [done] A visitor who picks Start > Accessories > DOS Prompt is asked to register
 * @flow AC23 [done] The PC survives the page losing its link to the server: after a reconnect it is still on, with what was typed in it, and its toolbar is back
 * @flow AC22 [done] On a phone the DOS Prompt's sheet and its buttons are in view, and Switch on puts the PC on the screen
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC itself lives on the static host; here that host is answered by
 * `context.route` with a page holding one text field (what is typed in the
 * PC) and a record of the keys its window hears, the way v86 hears them.
 */
import { Browser, BrowserContext, expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser, TestUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { ChatPage } from "../pages/ChatPage";

const STATIC_PC = "https://static.retrohexchat.app/arcade/freedos/**";

async function answerStaticPc(ctx: BrowserContext) {
  await ctx.route(STATIC_PC, (route) =>
    route.fulfill({
      contentType: "text/html",
      body: `<!doctype html><title>PC</title>
        <body style="margin:0;background:black">
        <input data-testid="fake-pc">
        <pre data-testid="fake-pc-keys" style="color:white"></pre>
        <script>
          // v86 reads keys from the frame's window, whatever has focus in it.
          addEventListener("keydown", (e) => {
            if (e.key.length === 1)
              document.querySelector("pre").textContent += e.key;
          });
        </script></body>`,
    }),
  );
}

const dosWindow = (page: Page) => page.getByTestId("dos-window");
const pc = (page: Page) =>
  page.frameLocator("[data-dos-screen] iframe").getByTestId("fake-pc");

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
}

async function switchOn(page: Page) {
  const button = page.getByTestId("dos-power-on");
  await expect(button).toBeEnabled();
  await expect(button).toBeInViewport();
  await button.click();
  await expect(pc(page)).toBeVisible();
}

async function signedIn(browser: Browser, prefix: string): Promise<TestUser> {
  const user = await newSignedInUser(browser, prefix);
  await answerStaticPc(user.ctx);
  return user;
}

test("the DOS Prompt opens from everywhere it is listed, and the PC gets the keyboard (AC17)", async ({
  browser,
}) => {
  const user = await signedIn(browser, "dos");
  const page = user.page;
  try {
    await openFromStart(page);
    await expect(page.getByTestId("dos-sheet")).toBeVisible();
    await expect(page.getByTestId("dos-open-tab")).toBeInViewport();
    await shot(dosWindow(page), "dos prompt sheet");
    await closeWindow(page);
    await expect(dosWindow(page)).toBeHidden();

    await user.chat.sendMessage("/dos");
    await expect(dosWindow(page)).toBeVisible();
    await closeWindow(page);
    await expect(dosWindow(page)).toBeHidden();

    await page.getByTestId("desktop-icon-accessories").dblclick();
    const folder = page.getByTestId("desktop-launcher-window-accessories");
    await expect(folder).toBeVisible();
    await folder.getByTestId("desktop-launcher-item-open_dos").dblclick();
    await expect(dosWindow(page)).toBeVisible();

    await switchOn(page);
    await expect(page.getByTestId("dos-sheet")).toBeHidden();
    await expect(page.getByTestId("dos-restart")).toBeInViewport();
    await expect(page.getByTestId("dos-fullscreen")).toBeInViewport();
    // Typed straight away: switching on hands the PC the keyboard.
    await page.keyboard.type("dir");
    await expect(
      page.frameLocator("[data-dos-screen] iframe").getByTestId("fake-pc-keys"),
    ).toHaveText("dir");
    await expect(user.chat.chatInput).toHaveValue("");
    await shot(dosWindow(page), "dos prompt on");

    const linked = await user.ctx.newPage();
    await linked.goto("/?open=dos");
    await expect(dosWindow(linked)).toBeVisible();
    await linked.close();
  } finally {
    await closeUsers([user]);
  }
});

test("windows move over the PC's screen, and a click on it brings the PC forward (AC18)", async ({
  browser,
}) => {
  const user = await signedIn(browser, "dosdrag");
  const page = user.page;
  try {
    await openFromStart(page);
    await switchOn(page);

    await user.chat.sendMessage("/paint");
    const paint = page.getByTestId("paint-window");
    await expect(paint).toBeVisible();

    const screen = await page.locator("[data-dos-screen]").boundingBox();
    const title = paint.locator("[data-window-titlebar]");
    const start = await title.boundingBox();
    const before = await paint.boundingBox();
    if (!screen || !start || !before) throw new Error("no layout");

    // Through the middle of the PC's screen and out the other side.
    const from = { x: start.x + 40, y: start.y + start.height / 2 };
    const over = {
      x: screen.x + screen.width / 2,
      y: screen.y + screen.height / 2,
    };
    await page.mouse.move(from.x, from.y);
    await page.mouse.down();
    await page.mouse.move(over.x, over.y, { steps: 12 });
    await page.mouse.move(over.x + 30, over.y + 20, { steps: 6 });
    await page.mouse.up();

    const after = await paint.boundingBox();
    if (!after) throw new Error("no layout");
    expect(Math.abs(after.x - before.x - (over.x + 30 - from.x))).toBeLessThan(
      4,
    );
    expect(Math.abs(after.y - before.y - (over.y + 20 - from.y))).toBeLessThan(
      4,
    );
    await shot(page, "window dragged over the dos screen");

    await expect(dosWindow(page)).toHaveClass(/desktop-window--blurred/);
    await page.mouse.click(screen.x + 10, screen.y + 10);
    await expect(dosWindow(page)).not.toHaveClass(/desktop-window--blurred/);
  } finally {
    await closeUsers([user]);
  }
});

test("closing and restarting ask first, and full screen shows the PC alone (AC19)", async ({
  browser,
}) => {
  const user = await signedIn(browser, "dosask");
  const page = user.page;
  try {
    await openFromStart(page);
    await switchOn(page);
    await pc(page).fill("kept");

    await closeWindow(page);
    const dialog = page.getByTestId("dos-confirm-dialog");
    await expect(dialog).toContainText("Switch the PC off?");
    await expect(page.getByTestId("dos-confirm-ok")).toBeInViewport();
    await shot(page, "dos prompt asks before closing");
    await page.getByTestId("dos-confirm-cancel").click();
    await expect(dialog).toHaveCount(0);
    await expect(dosWindow(page)).toBeVisible();
    await expect(pc(page)).toHaveValue("kept");

    await page.getByTestId("dos-restart").click();
    await expect(dialog).toContainText("Restart the PC?");
    await page.getByTestId("dos-confirm-ok").click();
    await expect(dialog).toHaveCount(0);
    await expect(pc(page)).toHaveValue("");

    await page.getByTestId("dos-fullscreen").click();
    await expect
      .poll(() => page.evaluate(() => document.fullscreenElement?.id ?? null))
      .toBe("dos-screen");
    await page.evaluate(() => document.exitFullscreen());

    await closeWindow(page);
    await page.getByTestId("dos-confirm-ok").click();
    await expect(dosWindow(page)).toBeHidden();
    await expect(page.locator("[data-dos-screen] iframe")).toHaveCount(0);

    await openFromStart(page);
    await expect(page.getByTestId("dos-sheet")).toBeVisible();
    await switchOn(page);
    await expect(pc(page)).toHaveValue("");
  } finally {
    await closeUsers([user]);
  }
});

test("Open in a tab opens the PC on the static host (AC20)", async ({
  browser,
}) => {
  const user = await signedIn(browser, "dostab");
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
        body: '<!doctype html><input data-testid="fake-pc">',
      });
    });

    await openFromStart(page);
    const [tab] = await Promise.all([
      user.ctx.waitForEvent("page"),
      page.getByTestId("dos-open-tab").click(),
    ]);
    await expect(tab.getByTestId("fake-pc")).toBeVisible();
    expect(location).toBe(
      "https://static.retrohexchat.app/arcade/freedos/index.html",
    );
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
    await page.waitForFunction(
      () =>
        !!document
          .querySelector("[data-phx-main]")
          ?.classList.contains("phx-connected"),
    );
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

test("the DOS Prompt switches on on a phone (AC22)", async ({ browser }) => {
  const user = await signedIn(browser, "dosph");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });
  try {
    await phone.goto("/");
    await phone.waitForFunction(
      () =>
        !!document
          .querySelector("[data-phx-main]")
          ?.classList.contains("phx-connected"),
    );
    const input = phone.getByTestId("chat-input-field");
    await input.fill("/dos");
    await input.press("Enter");
    await expect(dosWindow(phone)).toBeVisible();
    await expect(dosWindow(phone)).toBeInViewport({ ratio: 0.95 });
    await expect(phone.getByTestId("dos-open-tab")).toBeInViewport();
    await shot(phone, "dos sheet on a phone");

    await switchOn(phone);
    await expect(phone.locator("[data-dos-screen]")).toBeInViewport();
    await expect(phone.getByTestId("dos-restart")).toBeInViewport();
    await shot(phone, "dos on a phone");
  } finally {
    await closeUsers([user]);
  }
});

test("the PC survives a reconnect (AC23)", async ({ browser }) => {
  const user = await signedIn(browser, "dosrc");
  const page = user.page;
  type WithSocket = typeof window & {
    liveSocket: { connect: () => void; disconnect: () => void };
  };
  try {
    await openFromStart(page);
    await switchOn(page);
    await pc(page).fill("kept");

    await page.evaluate(() => (window as WithSocket).liveSocket.disconnect());
    await expect(page.locator("[data-phx-main]")).not.toHaveClass(
      /phx-connected/,
    );
    await page.evaluate(() => (window as WithSocket).liveSocket.connect());
    await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/, {
      timeout: 30_000,
    });

    await expect(page.getByTestId("dos-restart")).toBeVisible();
    await expect(page.getByTestId("dos-sheet")).toBeHidden();
    await expect(pc(page)).toHaveValue("kept");
  } finally {
    await closeUsers([user]);
  }
});
