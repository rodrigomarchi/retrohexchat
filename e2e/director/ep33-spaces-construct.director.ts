/**
 * Director — EP33, "A room of your own: furnishing the Construct together".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in
 * `retro_hex_chat_videos/episodes/33-spaces-construct/script.md`; every beat is
 * a flow a spec in `e2e/tests/` already proves — its ID is in the script
 * (space-*.spec.ts: SP1, SP10, SP17–SP21, SP26, SP27, SP33).
 *
 * #lounge wants a place of its own: Pixel makes a character, goes through
 * the green gate into the channel's Construct, and lumen and bytebard come in
 * to furnish it together; then a lamp, a sofa and an armchair, and the room
 * kept for the next visit.
 *
 * The room is built from one scene to the next, so the scenes are filmed in
 * order: 1 to 6, then the cold open (the finished room), then 7.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { buildCharacter } from "../helpers/characters";
import {
  BEFORE_GATE,
  chooseInMenu,
  itemAt,
  mapDrawn,
  openConstruct,
  placePiece,
  RoomWatch,
  tilePoint,
  usePiece,
} from "../helpers/construct";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { Cast, Line } from "./cast";
import {
  cameraContext,
  filmCrew,
  restCursor,
  shotFor,
  turnTipsOff,
} from "./shots";
import { openSpace, Walker } from "./space";

const PASSWORD = "retro1998";
const CHANNEL = "#lounge";
const PIXEL = "Pixel";
const LUMEN = "lumen";
const BYTEBARD = "bytebard";
const FRIENDS = [LUMEN, BYTEBARD];

const EARLIER: Line[] = [
  { by: BYTEBARD, says: "we keep meeting in the lobby like strangers" },
];
const ASK: Line[] = [
  { by: LUMEN, says: "we need a place of our own. a living room?" },
];

/** Where the living room goes: east of where people arrive, clear of the gate. */
const SOFA = { x: 16, y: 17 };
const TABLE = { x: 16, y: 15 };
const ARMCHAIR = { x: 14, y: 15 };
const LAMP = { x: 19, y: 14 };
const PLANT = { x: 19, y: 17 };
const PLANT_MOVED = { x: 20, y: 18 };
const FLOOR_FROM = { x: 13, y: 13 };
const FLOOR_TO = { x: 20, y: 19 };

test.describe.configure({ mode: "serial" });

test.describe("EP33 Spaces Construct", () => {
  let cast: Cast;
  let pixel: TestUser;
  let space: Page;
  let walker: Walker;
  let room: RoomWatch;
  const friends: Record<
    string,
    { space: Page; walker: Walker; room: RoomWatch }
  > = {};
  let friendsIn: Promise<void> | null = null;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    pixel = await person(browser, PIXEL, "Europe/Lisbon");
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

  const id = (testid: string) => space.getByTestId(testid);

  async function tab(name: string) {
    await id(`space-creator-tab-${name}`).click();
    await space.waitForTimeout(700);
  }

  /** A scene in the room: Pixel's Space framed, the lines cued. */
  async function inTheRoom(
    scene: number,
    action: (cue: (words: string) => Promise<void>) => Promise<void>,
  ) {
    await space.bringToFront();
    await filmCrew(
      { [PIXEL]: space },
      shotFor(scene),
      async ({ cue, focus, pace }) => {
        await pace(250);
        await focus(null);
        await action(cue);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  }

  test("01 a character", async () => {
    test.setTimeout(4 * 60_000);
    await pixel.page.bringToFront();
    await restCursor(pixel.page);
    await filmCrew(
      { [PIXEL]: pixel.page },
      shotFor(1),
      async ({ cue, focus, follow, pace }) => {
        await pace(300);
        await focus(pixel.page.getByTestId("chat-message-list"));
        await cast.play(ASK);
        await cue("Pixel opens the channel's Space");
        await focus(null);
        space = await openSpace(pixel.page, pixel.ctx);
        walker = Walker.follow(space);
        room = RoomWatch.follow(space);
        await follow(space);
        await cue("Each tab is one part");
        for (const name of ["skin", "outfit", "hair", "hat", "face"])
          await tab(name);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 surprise me", async () => {
    test.setTimeout(3 * 60_000);
    await inTheRoom(2, async (cue) => {
      await tab("outfit");
      await id("space-creator-option-outfit-rob").click();
      await space.waitForTimeout(600);
      await id("space-creator-swatch-primary-3").click();
      await cue("Surprise me picks");
      for (let i = 0; i < 3; i++) {
        await id("space-creator-randomize").click();
        await space.waitForTimeout(700);
      }
      // Pixel's own look again, a piece at a time.
      await buildCharacter(space, "ranger");
      await cue("Walk in");
      await id("space-creator-enter").click();
      await mapDrawn(space);
    });
  });

  test("03 through the gate", async () => {
    test.setTimeout(4 * 60_000);
    await inTheRoom(3, async (cue) => {
      await walker.goTo(BEFORE_GATE);
      await cue("Press E");
      await space.keyboard.press("e");
      await expect(id("space-modal-yes")).toBeVisible();
      await id("space-modal-yes").click();
      await expect(space).toHaveURL(/\?avatar=/, { timeout: 15_000 });
      await mapDrawn(space);
      await expect(id("construct-palette")).toBeVisible();
      await cue("It belongs to the channel");
      // The friends come in, each from their own chat.
      friendsIn = (async () => {
        for (const [nick, look] of [
          [LUMEN, "mage"],
          [BYTEBARD, "sailor"],
        ] as const) {
          friends[nick] = await openConstruct(cast.member(nick), look);
        }
      })();
    });
    await friendsIn;
  });

  test("04 build", async () => {
    test.setTimeout(3 * 60_000);
    await inTheRoom(4, async (cue) => {
      await space.keyboard.press("b");
      await expect(id("construct-palette")).toHaveAttribute(
        "data-open",
        "true",
      );
      for (const name of ["garden", "gamer", "furniture"]) {
        await id(`construct-tab-${name}`).click();
        await space.waitForTimeout(500);
      }
      await cue("Pick one");
      await chooseInMenu(space, "furniture", { kind: "sofa" });
      const self = await walker.here();
      const at = await tilePoint(space, self, SOFA);
      await space.mouse.move(at.x - 120, at.y - 40);
      await space.mouse.move(at.x, at.y, { steps: 20 });
      await space.waitForTimeout(900);
      await cue("A click places it");
      await space.mouse.click(at.x, at.y);
      await space.keyboard.press("Escape");
      await space.waitForTimeout(300);
      await chooseInMenu(space, "furniture", { kind: "coffee_table" });
      const table = await tilePoint(space, self, TABLE);
      await space.mouse.move(table.x, table.y, { steps: 12 });
      await space.mouse.click(table.x, table.y);
      await space.keyboard.press("Escape");
      await expect.poll(() => room.items.length).toBe(2);
      await restCursor(space);
    });
  });

  test("05 together", async () => {
    test.setTimeout(3 * 60_000);
    await inTheRoom(5, async (cue) => {
      const lumen = friends[LUMEN];
      const bytebard = friends[BYTEBARD];
      await placePiece(
        lumen.space,
        lumen.walker,
        "furniture",
        "armchair",
        ARMCHAIR,
      );
      await placePiece(
        bytebard.space,
        bytebard.walker,
        "furniture",
        "lamp",
        LAMP,
      );
      await expect.poll(() => room.items.length).toBe(4);
      await cue("The Floor tab");
      await chooseInMenu(space, "floor", { material: "wood" });
      const self = await walker.here();
      const start = await tilePoint(space, self, FLOOR_FROM);
      const end = await tilePoint(space, self, FLOOR_TO);
      await space.mouse.move(start.x, start.y, { steps: 8 });
      await space.mouse.down();
      await space.mouse.move(end.x, end.y, { steps: 16 });
      await space.mouse.up();
      await space.keyboard.press("Escape");
      // Edits are paced per person: the next waits its turn, or a note says so.
      await space.waitForTimeout(1100);
      await cue("Drag a piece");
      await placePiece(space, walker, "garden", "bush", PLANT);
      await space.waitForTimeout(900);
      const from = await tilePoint(space, self, PLANT);
      const to = await tilePoint(space, self, PLANT_MOVED);
      await space.mouse.move(from.x, from.y - 4, { steps: 6 });
      await space.mouse.down();
      await space.mouse.move(to.x, to.y - 4, { steps: 12 });
      await space.mouse.up();
      await expect.poll(() => itemAt(room, PLANT_MOVED)?.kind).toBe("bush");
      await space.waitForTimeout(900);
      // Selected, R turns it.
      await space.mouse.click(to.x, to.y - 4);
      await space.keyboard.press("r");
      await space.waitForTimeout(500);
      await space.keyboard.press("Escape");
      await restCursor(space);
    });
    // Off camera: the lamp off, so E switches it on in the next scene.
    const bytebard = friends[BYTEBARD];
    await usePiece(bytebard.space, bytebard.walker, LAMP);
    await expect.poll(() => itemAt(room, LAMP)?.state?.on).toBe(false);
  });

  test("06 sit down", async () => {
    test.setTimeout(3 * 60_000);
    await inTheRoom(6, async (cue) => {
      await usePiece(space, walker, LAMP);
      await expect.poll(() => itemAt(room, LAMP)?.state?.on).toBe(true);
      await cue("Press F");
      // Around the coffee table: the walker's route knows the room, not what was built in it.
      await walker.goTo({ x: LAMP.x - 1, y: SOFA.y - 1 });
      await walker.goTo({ x: SOFA.x + 1, y: SOFA.y - 1 });
      await space.keyboard.press("f");
      await expect.poll(async () => (await walker.here()).pose).toBe("sitting");
      await cue("lumen takes the armchair");
      const lumen = friends[LUMEN];
      const at = await lumen.walker.here();
      await lumen.walker.goTo({ x: at.x, y: ARMCHAIR.y - 1 });
      await lumen.walker.goTo({ x: ARMCHAIR.x, y: ARMCHAIR.y - 1 });
      await lumen.space.keyboard.press("f");
      await expect
        .poll(async () => (await lumen.walker.here()).pose)
        .toBe("sitting");
    });
  });

  test("00 cold open", async () => {
    test.setTimeout(2 * 60_000);
    await inTheRoom(0, async (cue) => {
      await cue("Everyone in the channel");
      await cue("This is the Construct");
    });
  });

  test("07 kept", async () => {
    test.setTimeout(4 * 60_000);
    // Off camera: up from the sofa and over to the white gate, in the corner.
    await walker.goTo({ x: LAMP.x - 1, y: SOFA.y - 1 });
    await walker.goTo({ x: 12, y: 12 });
    await walker.goTo({ x: 11, y: 11 });
    await inTheRoom(7, async (cue) => {
      await space.keyboard.press("e");
      await expect(id("space-modal-yes")).toBeVisible();
      await id("space-modal-yes").click();
      await mapDrawn(space);
      await cue("Come back through the green gate");
      await walker.goTo(BEFORE_GATE);
      await space.keyboard.press("e");
      await expect(id("space-modal-yes")).toBeVisible();
      await id("space-modal-yes").click();
      await mapDrawn(space);
      await expect.poll(() => room.items.length).toBeGreaterThanOrEqual(5);
      await cue("Spaces are free");
    });
  });
});
