/**
 * @section M - Admin, Server Operations, Bots
 * @flow M21 [done] The production provisioning script runs end to end with every line accepted by the Admin Console
 * @flow M22 [done] A newcomer joining a provisioned channel is greeted, and every advertised bot trigger answers
 * @flow M54 [done] A visitor opening a provisioned room with a picture (#doom-shareware) is drawn it as text art above the bot's welcome, for their eyes only, on a desktop and on a phone
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { test, expect, Page } from "@playwright/test";
import { readFileSync } from "node:fs";
import path from "node:path";
import {
  ADMIN_NICK,
  ADMIN_PW,
  closeUsers,
  knownSignedInUser,
  newSignedInUser,
} from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { channelPath } from "../helpers/urls";

/**
 * Runs docs/provisioning/en.md the way an operator does — paste the block
 * into the Admin Console, press Run — and reads the transcript back.
 *
 * The static lint in server_provision_test.exs proves the script is well formed.
 * Only this proves it works: a `/bot set` naming a capability that does not yet
 * exist, a topic promising a trigger nothing answers, a greeting that never
 * fires — all of those parse perfectly and still leave a dead server.
 */

const PROVISION_DOC = path.resolve(__dirname, "../../docs/provisioning/en.md");

// What en.md creates, read from en.md itself: a list kept here by hand fell
// behind the moment the script gained the game and arcade rooms, and the next
// run failed on `/cs register` for every room the teardown did not know.
const BOTS = unique(
  commandLines(provisioningScript()).flatMap((line) => {
    const created = line.match(/^\/bot create (\S+)/);
    return created ? [created[1]] : [];
  }),
);
const CHANNELS = unique(
  commandLines(provisioningScript()).flatMap((line) => {
    const joined = line.match(/^\/join (#\S+)/);
    return joined ? [joined[1]] : [];
  }),
);

function unique(values: string[]): string[] {
  return [...new Set(values)];
}

/** The first fenced block that carries the provisioning banner. */
function provisioningScript(): string {
  const md = readFileSync(PROVISION_DOC, "utf8");
  const blocks = [...md.matchAll(/```\n([\s\S]*?)```/g)].map((m) => m[1]);
  const script = blocks.find((b) =>
    b.includes("RetroHexChat — Production Setup"),
  );
  if (!script) throw new Error("provisioning block not found in the markdown");
  return script.trimEnd();
}

/** Commands the transcript should echo, in order — comments and blanks removed. */
function commandLines(script: string): string[] {
  return script
    .split("\n")
    .map((l) => l.trim())
    .filter((l) => l.startsWith("/"));
}

/** Opens a channel's address without an account, as a visitor arriving from a link. */
async function openAsVisitor(page: Page, channel: string) {
  await page.addInitScript(() => {
    try {
      window.localStorage.setItem("retro_hex_chat_tips_suppressed", "true");
    } catch {
      /* localStorage unavailable — the tips only overlay, they do not block */
    }
  });
  await page.goto(channelPath(channel));
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
    { timeout: 10_000 },
  );
  await expect(page.getByTestId("visitor-composer")).toBeVisible();
}

async function runInConsole(page: Page, input: string) {
  await page.locator("#admin-console-input").fill(input);
  await page
    .locator("#admin-console-form")
    .getByRole("button", { name: "Run" })
    .click();
}

/**
 * Best-effort reset. The e2e database survives between runs, so a second run
 * would otherwise trip over its own channels and bots. Failures here are
 * expected on a clean database and are deliberately not asserted on.
 */
async function teardown(page: Page) {
  const lines = [
    ...BOTS.map((b) => `/bot destroy ${b}`),
    ...CHANNELS.flatMap((c) => [`/join ${c}`, "/cs drop"]),
    // A sentinel to wait on: the console echoes each line as it runs, and
    // "not empty" only proves the first one landed. Starting the real script
    // while this batch was still deleting bots left half of them behind.
    "/bot list",
  ];
  await runInConsole(page, lines.join("\n"));
  await expect(page.getByTestId("admin-console-output")).toContainText(
    "/bot list",
    {
      timeout: 30_000,
    },
  );
  await page.getByRole("button", { name: "Clear" }).click();
}

test.describe("server provisioning script", () => {
  test.describe.configure({ mode: "serial", timeout: 180_000 });

  /**
   * Unprovision once both tests have had the provisioned server they need.
   *
   * Tearing down only at the start was enough to make this spec repeatable and
   * nothing else: the bots stayed for the rest of the run. `Patches` greets
   * every arrival in `#lobby`, and `#lobby` is where most specs work — so every
   * later sign-in flooded the room with "just walked in" lines, and an
   * assertion on a reply that had arrived seconds earlier failed because the
   * flood had already pushed it out of the stream. Three admin specs went flaky
   * on exactly that.
   *
   * Best-effort, like the opening teardown: this is cleanup, and a failure here
   * must not turn a green run red.
   */
  test.afterAll(async ({ browser }) => {
    const admin = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await admin.chat.openAdminWindow("open_admin_console");
      await teardown(admin.page);
    } catch {
      // The opening teardown catches whatever survives.
    } finally {
      await closeUsers([admin]);
    }
  });

  test("the whole script runs with every line accepted", async ({
    browser,
  }) => {
    const admin = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await admin.chat.openAdminWindow("open_admin_console");
      await teardown(admin.page);

      const script = provisioningScript();
      const expected = commandLines(script);
      expect(expected.length).toBeGreaterThan(100);

      await runInConsole(admin.page, script);

      const output = admin.page.getByTestId("admin-console-output");
      // The last line of the script is Harold joining #help; when its echo
      // lands, the batch is done.
      await expect(output).toContainText("/bot join Harold #help", {
        timeout: 60_000,
      });

      await shot(admin.page, "provision-transcript");

      // Nothing scrolled out of the transcript, so what we assert on is all of it.
      await expect(admin.page.getByTestId("admin-console-trimmed")).toHaveCount(
        0,
      );

      // A failed line renders red. There must be none.
      const failures = output.locator(".text-red-400");
      const failureCount = await failures.count();
      if (failureCount > 0) {
        const texts = await failures.allInnerTexts();
        throw new Error(
          `provisioning reported ${failureCount} failed line(s):\n${texts.join("\n")}`,
        );
      }

      // Every command echoed, so nothing was silently skipped.
      const transcript = await output.innerText();
      const missing = expected.filter((line) => !transcript.includes(line));
      expect(missing, "commands missing from the transcript").toEqual([]);

      // The settings that only exist after their first write — the class of bug
      // that silently dropped values before.
      expect(transcript).toContain("trivia.category");
      expect(transcript).toContain("moderation.action");
      expect(transcript).toContain("dice.default_notation");
    } finally {
      await closeUsers([admin]);
    }
  });

  test("a visitor is drawn the room's picture above its welcome (M54)", async ({
    browser,
  }) => {
    const member = await newSignedInUser(browser, "doomer");
    const desktopCtx = await browser.newContext();
    const desktop = await desktopCtx.newPage();
    const phoneCtx = await browser.newContext({
      viewport: { width: 390, height: 844 },
      hasTouch: true,
    });
    const phone = await phoneCtx.newPage();

    try {
      await member.chat.sendMessage("/join #doom-shareware");
      await member.chat.expectTabVisible("#doom-shareware");
      // A member arriving is drawn it too, once, with the welcome.
      const memberArt = member.page
        .getByTestId("chat-message-list")
        .locator("pre.irc-art");
      await expect(memberArt).toHaveCount(1);
      await expect(memberArt).toContainText("KNEE-DEEP IN THE DEAD");
      await shot(member.page, "doom-art-member");

      for (const [page, name] of [
        [desktop, "doom-art-desktop"],
        [phone, "doom-art-phone"],
      ] as const) {
        await openAsVisitor(page, "#doom-shareware");
        const list = page.getByTestId("chat-message-list");

        // The picture, as a block of text art, then Pixel's line for visitors.
        const art = list.locator("pre.irc-art").last();
        await expect(art).toContainText("KNEE-DEEP IN THE DEAD");
        // Its letters are painted cells, in DOOM's yellow.
        await expect(art.locator(".irc-bg-8").first()).toBeVisible();
        await expect(list).toContainText("You're watching #doom-shareware");
        await art.scrollIntoViewIfNeeded();
        await shot(page, name);

        // Never a scroll box: a painted row reaches past its line, and a
        // browser with classic scroll bars drew them on both sides of it.
        expect(
          await art.evaluate((el) => {
            const style = getComputedStyle(el);
            return [style.overflowX, style.overflowY];
          }),
        ).toEqual(["hidden", "hidden"]);

        // The panel fits the screen: nothing of it is cut at the right edge.
        const box = await art.boundingBox();
        const width = page.viewportSize()!.width;
        expect(box!.x + box!.width).toBeLessThanOrEqual(width);
      }

      // For the visitor's eyes only: the member in the room is not drawn it again.
      await expect(memberArt).toHaveCount(1);
    } finally {
      await desktopCtx.close();
      await phoneCtx.close();
      await closeUsers([member]);
    }
  });

  test("a newcomer is greeted, and the advertised triggers answer", async ({
    browser,
  }) => {
    const admin = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);
    const visitor = await newSignedInUser(browser, "guest");

    try {
      // #lobby is the room a new connection lands in, so the greeting has
      // already fired by the time we look.
      await visitor.chat.expectMessageVisible("lobby attendant");

      // That only one bot welcomes a newcomer is asserted statically instead:
      // the e2e database keeps its scrollback between runs, so counting lines
      // here would measure history, not this visit. See the provisioning lint
      // and greeter_test for the guarantee that Brutus stays silent.
      await shot(visitor.page, "lobby-greeting");

      // A custom command answers in its short form.
      await visitor.chat.sendMessage("!tour");
      await visitor.chat.expectMessageVisible("Talk to people in #lobby");

      // Cooldowns are per channel: give the bot its second back before asking
      // again, or the next command is dropped in silence.
      await visitor.page.waitForTimeout(1200);

      // dice only answers the long form — the exact thing the topic used to get
      // wrong by promising a bare !roll.
      await visitor.chat.sendMessage("!Patches roll 1d20");
      await visitor.chat.expectMessageVisible("Rolling 1d20");

      // Trivia, likewise, is long-form only.
      await visitor.chat.sendMessage("/join #trivia");
      await visitor.chat.expectMessageVisible("Wanda here");
      await visitor.page.waitForTimeout(1200);
      await visitor.chat.sendMessage("!Wanda trivia start");
      await visitor.chat.expectMessageVisible("Q1/10:");
      await shot(visitor.page, "trivia-round");
      await visitor.chat.sendMessage("!Wanda trivia stop");
    } finally {
      await closeUsers([admin, visitor]);
    }
  });
});
