/**
 * Director — EP72 Short, "Damn Small Linux on your phone".
 *
 * Films the Short's scenes for the YouTube channel on a phone held upright
 * (DIRECTOR_FRAME=phone), laid out as a phone's browser lays a page out. Not
 * a test: nothing here guards a behaviour. The script lives in
 * `retro_hex_chat_videos/episodes/72-dsl-short/script.md`; every beat is a
 * flow a spec already proves (dsl.spec.ts: AC45, AC47; dsl-pc.spec.ts:
 * AC173, AC174, AC177). The boot starts on camera; the desktop, booted off
 * camera (the whole boot takes about a minute), is then driven by a finger.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { openDslPc, menuOnScreen } from "../helpers/dslPc";
import {
  fingerStroke,
  fingerTap,
  pressOn,
  waitForV86,
} from "../helpers/v86Desktop";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { startArcadeMirror } from "./arcade-mirror";
import { DIRECTOR_FRAME } from "./camera";
import { Cast, Line } from "./cast";
import {
  cameraContext,
  film,
  shotFor,
  turnTipsOff,
  typeOnCamera,
} from "./shots";

const PASSWORD = "retro1998";
const NICK = "kestrel";
const ROOM = "#dsl";
const FRIENDS = ["lumen", "bytebard", "orbit"];
const EARLIER: Line[] = [
  { by: "lumen", says: "a whole Linux on my phone, fifty megabytes" },
  { by: "bytebard", says: "the screen is a touchpad, tap to click" },
  { by: "orbit", says: "type /dsl and see" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP72 Short Damn Small Linux on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cast: Cast;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    // DSL's static host, through this machine's mirror (arcade-mirror.ts).
    await startArcadeMirror();
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    await cast.join(FRIENDS, ROOM);
    await cast.play(EARLIER);
    // The mirror fetches DSL's CD from the real host once: here, off camera, so
    // the start the viewer sees never waits for this machine's network.
    const warm = await browser.newContext();
    await openDslPc(await warm.newPage());
    await warm.close();
    ctx = await cameraContext(browser, NICK, {
      timezoneId: "America/Sao_Paulo",
      mobile: true,
    });
    page = await ctx.newPage();
    const connect = new ConnectPage(page);
    chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(NICK, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, NICK);
    await chat.waitUntilConnected();
    await chat.sendMessage(`/join ${ROOM}`);
    await expect(chat.chatInput).toHaveAttribute(
      "placeholder",
      new RegExp(ROOM),
    );
  });

  test.afterAll(async () => {
    await cast?.dismiss();
    await ctx?.close();
  });

  const dslWindow = () => page.getByTestId("dsl-window");

  async function windowClosed() {
    await page.bringToFront();
    if (await dslWindow().count()) {
      await dslWindow().locator('[data-window-control="close"]').tap();
      await expect(dslWindow()).toHaveCount(0);
    }
  }

  test("01 a linux in the chat", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(1);
    await windowClosed();
    await film(page, shot, async ({ cue, pace, focus }) => {
      await pace(600);
      await cue("Type slash DSL");
      await typeOnCamera(chat.chatInput, "/dsl");
      await chat.chatInput.press("Enter");
      await expect(dslWindow()).toBeVisible();
      await expect(page.getByTestId("dsl-open-pc")).toBeInViewport();
      await focus(dslWindow());
    });
  });

  test("02 the boot", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(2);
    test.setTimeout(4 * 60_000);
    if (!(await dslWindow().count())) {
      await chat.sendMessage("/dsl");
      await expect(dslWindow()).toBeVisible();
    }
    let tab: Page | undefined;
    try {
      await film(page, shot, async ({ cue, follow }) => {
        const opened = ctx.waitForEvent("page");
        await page.getByTestId("dsl-open-pc").tap();
        tab = await opened;
        await follow(tab);
        // The page loads DSL and the CD begins; on a phone its prompt goes on by itself.
        await cue("It takes a minute or so");
      });
    } finally {
      if (tab) await tab.close();
      await page.bringToFront();
    }
  });

  test("03 a touchpad", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(3);
    test.setTimeout(5 * 60_000);
    const tab = await ctx.newPage();
    await openDslPc(tab);
    try {
      await film(tab, shot, async ({ cue, pace }) => {
        await pace(500);
        // From the taskbar, where the pointer rests, up onto the desktop.
        for (let i = 0; i < 3; i++) await fingerStroke(tab, -40, -75);
        await pace(400);
        await fingerStroke(tab, 80, 40);
        await pace(300);
        // A tap X misses is tapped again, as a person would.
        await expect(async () => {
          if (!(await menuOnScreen(tab))) await fingerTap(tab, 120);
          await expect
            .poll(() => menuOnScreen(tab), { timeout: 3000 })
            .not.toBeNull();
        }).toPass({ timeout: 20_000 });
        await cue("Every program on the CD");
        // The menu opens at the pointer: a short drag down rests it on Games, whose list opens.
        await fingerStroke(tab, 8, 30, 2);
        await pace(1500);
        await cue("Free, open source");
        // Right, into the games themselves.
        await fingerStroke(tab, 60, 0, 2);
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });
});
