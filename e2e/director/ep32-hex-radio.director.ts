/**
 * Director — EP32, "Hex Radio: a soundtrack for the channel".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/32-hex-radio/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (hex-radio.spec.ts: AC7–AC10, AC16).
 *
 * An evening in #lounge: Pixel opens Hex Radio, plays, browses and shapes the
 * sound, and keeps it on while the friends talk. The stations are the test
 * catalogue's (`Radio.Fixture`); what they play is a loop synthesised for the
 * film (`helpers/radioStreams.ts` `music`), never a station's music.
 *
 * The radio goes on from one scene to the next, so the scenes are filmed in
 * order: 1, 2, 3, 4, 5, then the cold open (the radio playing, the equalizer
 * open), 6 and 7.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Locator, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { answerStreams, music } from "../helpers/radioStreams";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { Cast, Line } from "./cast";
import {
  cameraContext,
  filmCrew,
  pointAt,
  restCursor,
  shotFor,
  turnTipsOff,
  typeOnCamera,
} from "./shots";

const PASSWORD = "retro1998";
const CHANNEL = "#lounge";
const PIXEL = "Pixel";
const LUMEN = "lumen";
const BYTEBARD = "bytebard";
const KESTREL = "kestrel";
const FRIENDS = [LUMEN, BYTEBARD, KESTREL];

const EARLIER: Line[] = [
  { by: KESTREL, says: "long week. who's around tonight?" },
  { by: BYTEBARD, says: "here, with tea and nothing to do" },
];
const ASK: Line[] = [
  { by: LUMEN, says: "too quiet in here. Pixel, put some music on?" },
];
const TALK: Line[] = [
  { by: BYTEBARD, says: "chiptune radio, nice pick" },
  { by: LUMEN, says: "my head is nodding along already" },
  { by: KESTREL, says: "saving that station for tomorrow" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP32 Hex Radio", () => {
  let cast: Cast;
  let pixel: TestUser;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    pixel = await person(browser, PIXEL, "Europe/Lisbon");
    await answerStreams(pixel.page, music());
    // A clean radio: no favorites from another take, the volume at its default.
    await pixel.page.evaluate(() => {
      window.localStorage.removeItem("retrohex.radio.favorites");
      window.localStorage.removeItem("retrohex.radio.volume");
    });
    cast.adopt(pixel);
    for (const who of [...FRIENDS.map((n) => cast.member(n)), pixel]) {
      await who.chat.sendMessage(`/join ${CHANNEL}`);
      await expect(who.chat.chatInput).toHaveAttribute(
        "placeholder",
        new RegExp(CHANNEL),
      );
    }
    await cast.play(EARLIER);
  });

  test.afterAll(async () => {
    await cast?.dismiss();
  });

  async function person(
    browser: Browser,
    nick: string,
    timezoneId: string,
  ): Promise<TestUser> {
    const ctx = await cameraContext(browser, nick, { timezoneId });
    const page = await ctx.newPage();
    const connect = new ConnectPage(page);
    const chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(nick, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, nick);
    await chat.waitUntilConnected();
    return { nick, chat, connect, page, ctx, password: PASSWORD };
  }

  const page = () => pixel.page;
  const radio = () => page().getByTestId("radio-window");
  const id = (testid: string) => page().getByTestId(testid);
  const state = () => id("hex-radio-status-state");

  async function press(target: Locator) {
    await pointAt(page(), target);
    await target.click();
    await page().waitForTimeout(250);
  }

  /** A slider moved to `value`, the pointer on it. */
  async function slide(target: Locator, value: string) {
    await pointAt(page(), target);
    await target.fill(value);
    await page().waitForTimeout(300);
  }

  async function atTheRadio(
    scene: number,
    action: (
      cue: (words: string) => Promise<void>,
      focus: (target: Locator | null) => Promise<void>,
    ) => Promise<void>,
  ) {
    await page().bringToFront();
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(scene),
      async ({ cue, focus, pace }) => {
        await pace(250);
        await focus(radio());
        await action(cue, focus);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  }

  test("01 some music", async () => {
    test.setTimeout(4 * 60_000);
    await page().bringToFront();
    await restCursor(page());
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(1),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await focus(id("chat-message-list"));
        await cast.play(ASK);
        await cue("Pixel opens Hex Radio");
        await focus(null);
        const trigger = id("start-menu-accessories-submenu");
        const entry = id("start-menu-item-open_radio");
        await pixel.chat.openStartGroup(trigger, entry);
        // Straight onto the entry: a glide over the other rows would shut the submenu.
        await entry.click();
        await expect(radio()).toBeVisible();
        await expect(id("hex-radio-station").first()).toBeVisible();
        await cue("It opens on the most played");
        await focus(id("hex-radio-stations"));
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 play", async () => {
    test.setTimeout(2 * 60_000);
    await atTheRadio(2, async (cue, focus) => {
      await press(id("hex-radio-station-e2e-modem"));
      await expect(state()).toHaveText("Playing");
      await focus(id("hex-radio-display"));
      await cue("The arrows");
      await focus(radio());
      await press(id("hex-radio-next"));
      await expect(id("hex-radio-station-name")).toHaveText("Eight Bits Jazz");
      await cue("The slider sets the volume");
      await slide(id("hex-radio-volume"), "55");
      await press(id("hex-radio-mute"));
      await page().waitForTimeout(1200);
      await press(id("hex-radio-mute"));
    });
  });

  test("03 find", async () => {
    test.setTimeout(2 * 60_000);
    await atTheRadio(3, async (cue) => {
      await press(id("hex-radio-genre-menu"));
      await press(id("hex-radio-section-chiptune"));
      await cue("FIND searches");
      await press(id("hex-radio-find"));
      await typeOnCamera(id("hex-radio-search-input"), "jazz");
      await id("hex-radio-search-input").press("Enter");
      await expect(id("hex-radio-station")).toHaveCount(1);
      await cue("For tonight");
      await press(id("hex-radio-genre-menu"));
      await press(id("hex-radio-section-chiptune"));
      await press(id("hex-radio-station-e2e-pixel"));
      await expect(id("hex-radio-station-name")).toHaveText("Pixel Wave FM");
    });
  });

  test("04 the display", async () => {
    test.setTimeout(2 * 60_000);
    await atTheRadio(4, async (cue, focus) => {
      await focus(id("hex-radio-display"));
      await cue("Click it");
      await press(id("hex-radio-scope"));
      await expect(id("hex-radio")).toHaveAttribute(
        "data-radio-visual",
        "scope",
      );
      await cue("Click again");
      await press(id("hex-radio-scope"));
      await expect(id("hex-radio")).toHaveAttribute(
        "data-radio-visual",
        "spectrum",
      );
    });
  });

  test("05 the equalizer", async () => {
    test.setTimeout(2 * 60_000);
    await atTheRadio(5, async (cue, focus) => {
      await press(id("hex-radio-equalizer-toggle"));
      await expect(id("hex-radio-equalizer")).toBeVisible();
      await focus(id("hex-radio-equalizer"));
      await slide(id("hex-radio-band-0"), "8");
      await slide(id("hex-radio-band-1"), "6");
      await slide(id("hex-radio-band-8"), "-4");
      await cue("PRE raises");
      await slide(id("hex-radio-preamp"), "4");
      await press(id("hex-radio-eq-power"));
      await page().waitForTimeout(800);
      await press(id("hex-radio-eq-power"));
      await cue("FLAT puts every slider");
      await press(id("hex-radio-eq-flat"));
    });
  });

  test("00 cold open", async () => {
    test.setTimeout(2 * 60_000);
    await atTheRadio(0, async (cue, focus) => {
      await focus(id("hex-radio-display"));
      await cue("ten sliders shape the sound");
      await focus(radio());
      await slide(id("hex-radio-band-0"), "6");
      await slide(id("hex-radio-band-2"), "3");
      await slide(id("hex-radio-band-6"), "-3");
      await cue("This is Hex Radio");
      await restCursor(page());
    });
  });

  test("06 the SIM light", async () => {
    test.setTimeout(2 * 60_000);
    await atTheRadio(6, async (cue, focus) => {
      await press(id("hex-radio-section-top"));
      await press(id("hex-radio-station-e2e-neon"));
      await expect(id("hex-radio")).toHaveAttribute("data-radio-mode", "plain");
      // Off the list: a pointer resting on a row shows its genres over the next one.
      await restCursor(page());
      await cue("They still play");
      await focus(id("hex-radio-display"));
      await cue("The equalizer cannot");
      await focus(id("hex-radio-equalizer"));
    });
  });

  test("07 favourites", async () => {
    test.setTimeout(3 * 60_000);
    await page().bringToFront();
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(7),
      async ({ cue, focus, pace }) => {
        await pace(250);
        await focus(radio());
        await press(id("hex-radio-station-e2e-pixel"));
        await expect(id("hex-radio-station-name")).toHaveText("Pixel Wave FM");
        await press(id("hex-radio-star"));
        await press(id("hex-radio-section-favorites"));
        await expect(id("hex-radio-station")).toHaveCount(1);
        await cue("Minimize the window");
        await press(radio().locator("[data-window-control='minimize']"));
        await expect(radio()).toBeHidden();
        await expect(id("hex-radio")).toHaveAttribute(
          "data-radio-state",
          "playing",
        );
        await focus(id("chat-message-list"));
        await restCursor(page());
        await cast.play(TALK);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
