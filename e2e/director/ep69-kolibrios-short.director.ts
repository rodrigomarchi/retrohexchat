/**
 * Director — EP69 Short, "KolibriOS on your phone".
 *
 * Films the Short's scenes for the YouTube channel on a phone held upright
 * (DIRECTOR_FRAME=phone). Not a test: nothing here guards a behaviour. The
 * script lives in `retro_hex_chat_videos/episodes/69-kolibrios-short/script.md`;
 * every beat is a flow a spec already proves (kolibrios.spec.ts: AC32;
 * kolibrios-pc.spec.ts: AC160). KolibriOS boots from its floppy on camera, then
 * a finger drives it as a touchpad: drags move its pointer, taps click.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  KOLIBRI,
  openKolibriosPc,
  programOnKolibriTaskbar,
  waitForKolibrios,
} from "../helpers/kolibriosPc";
import {
  fingerFromTo,
  fingerTap,
  fingerToCornerThen,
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
const ROOM = "#kolibrios";
const FRIENDS = ["lumen", "bytebard", "orbit"];
const EARLIER: Line[] = [
  { by: "lumen", says: "KolibriOS on my phone, booted from a floppy" },
  { by: "bytebard", says: "the whole thing is 1.44 MB of assembly" },
  { by: "orbit", says: "type /kolibrios and see" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP69 Short KolibriOS on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cast: Cast;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    // KolibriOS's static host, through this machine's mirror (arcade-mirror.ts).
    await startArcadeMirror();
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    await cast.join(FRIENDS, ROOM);
    await cast.play(EARLIER);
    // The mirror fetches KolibriOS from the real host once: here, off camera, so
    // the start the viewer sees never waits for this machine's network.
    const warm = await browser.newContext();
    await openKolibriosPc(await warm.newPage());
    await warm.close();
    ctx = await cameraContext(browser, NICK, {
      timezoneId: "America/Sao_Paulo",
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

  const kolibriWindow = () => page.getByTestId("kolibrios-window");

  async function windowClosed() {
    await page.bringToFront();
    if (await kolibriWindow().count()) {
      await kolibriWindow().locator('[data-window-control="close"]').tap();
      await expect(kolibriWindow()).toHaveCount(0);
    }
  }

  test("01 a floppy in the chat", async () => {
    await windowClosed();
    await film(page, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(600);
      await cue("Type slash KolibriOS");
      await typeOnCamera(chat.chatInput, "/kolibrios");
      await chat.chatInput.press("Enter");
      await expect(kolibriWindow()).toBeVisible();
      await expect(page.getByTestId("kolibrios-open-pc")).toBeInViewport();
      await focus(kolibriWindow());
    });
  });

  test("02 the boot", async () => {
    if (!(await kolibriWindow().count())) {
      await chat.sendMessage("/kolibrios");
      await expect(kolibriWindow()).toBeVisible();
    }
    let tab: Page | undefined;
    try {
      await film(page, shotFor(2), async ({ cue, follow, pace, focus }) => {
        await pace(400);
        const opened = ctx.waitForEvent("page");
        await page.getByTestId("kolibrios-open-pc").tap();
        tab = await opened;
        await follow(tab);
        // The boot starts in text mode, before the canvas shows: the stage.
        await focus(tab.locator("#stage"));
        // The floppy boots across the sentences; the desktop on the last.
        await cue("In about fifteen seconds");
        await waitForKolibrios(tab, 0);
      });
    } finally {
      if (tab) await tab.close();
      await page.bringToFront();
    }
  });

  test("03 a finger for a mouse", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await ctx.newPage();
    await openKolibriosPc(tab);
    try {
      await film(tab, shotFor(3), async ({ cue, focus }) => {
        await focus(tab.locator("#screen_container canvas"));
        await fingerToCornerThen(tab, { dx: 20, dy: -11 }, 6);
        await fingerTap(tab, 250);
        await cue("The menu opens");
        await fingerFromTo(tab, KOLIBRI.menu, KOLIBRI.menuRows.gameCenter);
        await fingerTap(tab, 250);
        await expect
          .poll(() => programOnKolibriTaskbar(tab), { timeout: 30_000 })
          .toBe(true);
      });
    } finally {
      await tab.close();
    }
  });
});
