/**
 * Director — EP68 Short, "ReactOS on your phone".
 *
 * Films the Short's scenes for the YouTube channel on a phone held upright
 * (DIRECTOR_FRAME=phone). Not a test: nothing here guards a behaviour. The
 * script lives in `retro_hex_chat_videos/episodes/68-reactos-short/script.md`;
 * every beat is a flow a spec already proves (reactos.spec.ts: AC27;
 * reactos-pc.spec.ts: AC155). ReactOS is driven by a finger, as a touchpad:
 * drags move its pointer, taps click.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  DESKTOP,
  fingerFromToOnReactos,
  fingerTapOnReactos,
  fingerToStartOnReactos,
  openReactosPc,
  programOnTaskbar,
  runOnReactos,
} from "../helpers/reactosPc";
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
const ROOM = "#reactos";
const FRIENDS = ["lumen", "bytebard", "orbit"];
const EARLIER: Line[] = [
  { by: "lumen", says: "ReactOS runs on my phone, the whole desktop" },
  { by: "bytebard", says: "the finger works like a laptop's touchpad" },
  { by: "orbit", says: "type /reactos and see" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP68 Short ReactOS on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cast: Cast;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    // ReactOS's static host, through this machine's mirror (arcade-mirror.ts).
    await startArcadeMirror();
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    await cast.join(FRIENDS, ROOM);
    await cast.play(EARLIER);
    // The mirror fetches ReactOS and Solitaire's part of the disk from the
    // real host once: here, off camera, so nothing the viewer sees waits for
    // this machine's network.
    const warm = await browser.newContext();
    const warmPage = await openReactosPc(await warm.newPage());
    await runOnReactos(warmPage, "sol");
    await expect
      .poll(() => programOnTaskbar(warmPage), { timeout: 60_000 })
      .toBe(true);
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

  const reactosWindow = () => page.getByTestId("reactos-window");

  async function windowClosed() {
    await page.bringToFront();
    if (await reactosWindow().count()) {
      await reactosWindow().locator('[data-window-control="close"]').tap();
      await expect(reactosWindow()).toHaveCount(0);
    }
  }

  test("01 a whole system in the chat", async () => {
    await windowClosed();
    await film(page, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(600);
      await cue("Type slash ReactOS");
      await typeOnCamera(chat.chatInput, "/reactos");
      await chat.chatInput.press("Enter");
      await expect(reactosWindow()).toBeVisible();
      await expect(page.getByTestId("reactos-open-pc")).toBeInViewport();
      await focus(reactosWindow());
    });
  });

  test("02 open ReactOS", async () => {
    if (!(await reactosWindow().count())) {
      await chat.sendMessage("/reactos");
      await expect(reactosWindow()).toBeVisible();
    }
    let tab: Page | undefined;
    try {
      await film(page, shotFor(2), async ({ cue, follow, pace, focus }) => {
        await pace(400);
        const opened = ctx.waitForEvent("page");
        await page.getByTestId("reactos-open-pc").tap();
        tab = await opened;
        await follow(tab);
        await cue("In a few seconds");
        // The desktop arrives on the last sentence.
        await cue("nothing to install");
        await tab.waitForFunction(() => (window as any).rhcReactos, null, {
          timeout: 60_000,
        });
        await tab.evaluate(() => (window as any).rhcReactos.ready);
        await focus(tab.locator(".statusbar"));
      });
    } finally {
      if (tab) await tab.close();
      await page.bringToFront();
    }
  });

  test("03 a finger for a mouse", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await ctx.newPage();
    await openReactosPc(tab);
    try {
      await film(tab, shotFor(3), async ({ cue, focus }) => {
        await focus(tab.locator("#screen_container canvas"));
        // The pointer to the corner of Start, a drag at a time.
        await fingerToStartOnReactos(tab);
        await fingerTapOnReactos(tab);
        await cue("Start, Programs, Games");
        await fingerFromToOnReactos(tab, DESKTOP.start, DESKTOP.programs);
        await fingerTapOnReactos(tab);
        await tab.waitForTimeout(400);
        await fingerFromToOnReactos(tab, DESKTOP.programs, DESKTOP.games);
        await fingerTapOnReactos(tab);
        await tab.waitForTimeout(700);
        await fingerFromToOnReactos(tab, DESKTOP.games, DESKTOP.solitaire);
        await fingerTapOnReactos(tab);
        await expect
          .poll(() => programOnTaskbar(tab), { timeout: 30_000 })
          .toBe(true);
      });
    } finally {
      await tab.close();
    }
  });
});
