/**
 * Director — EP61, "Real compilers on a DOS PC".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/61-freedos-programming-tools/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-programming.spec.ts: AC97–AC107).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  commandOnPc,
  openDosPc,
  pressOnPc,
  promptBack,
  screenText,
  typeOnPc,
} from "../helpers/dosPc";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { startArcadeMirror } from "./arcade-mirror";
import { Cast, Line } from "./cast";
import {
  cameraContext,
  film,
  pointAt,
  restCursor,
  shotFor,
  turnTipsOff,
} from "./shots";

const PASSWORD = "retro1998";
const NICK = "kestrel";
const ROOM = "#dos";
const FRIENDS = ["lumen", "bytebard", "orbit"];

const EARLIER: Line[] = [
  {
    by: "lumen",
    says: "GCC on the DOS PC compiled my hello world, DJGPP still works",
  },
  {
    by: "bytebard",
    says: "the Free Pascal IDE has the Turbo Pascal keys, Ctrl+F9 and go",
  },
  {
    by: "orbit",
    says: "TinyASM built an invaders game from source in a second",
  },
];

test.describe.configure({ mode: "serial" });

test.describe("EP61 compilers on a DOS PC", () => {
  let cast: Cast;
  let ctx: BrowserContext;
  let viewer: Page;
  let chat: ChatPage;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    // The PC's static host, through this machine's mirror (arcade-mirror.ts).
    await startArcadeMirror();
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    for (const nick of FRIENDS)
      await cast.member(nick).chat.sendMessage(`/join ${ROOM}`);
    await cast.play(EARLIER);

    ctx = await cameraContext(browser, NICK, {
      timezoneId: "America/Sao_Paulo",
    });
    viewer = await ctx.newPage();
    const connect = new ConnectPage(viewer);
    chat = new ChatPage(viewer);
    await connect.open();
    await connect.signIn(NICK, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(viewer, NICK);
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

  const dosWindow = () => viewer.getByTestId("dos-window");

  /** Off camera: the DOS Prompt's window closed, so a scene opens it itself. */
  async function windowClosed() {
    await viewer.bringToFront();
    if (await dosWindow().count()) {
      await dosWindow().locator('[data-window-control="close"]').click();
      await expect(dosWindow()).toHaveCount(0);
    }
  }

  /** Off camera: the DOS Prompt's window open, on its first tab. */
  async function windowOpen() {
    await windowClosed();
    await chat.sendMessage("/dos");
    await expect(dosWindow()).toBeVisible();
    await expect(viewer.getByTestId("dos-page-freedos")).toBeVisible();
  }

  /** Off camera: a PC freshly booted in a tab of its own, at its prompt. */
  async function freshPc(): Promise<Page> {
    const tab = await ctx.newPage();
    await openDosPc(tab);
    await tab.waitForTimeout(800);
    return tab;
  }

  const graphical = (tab: Page) =>
    tab.evaluate(
      () =>
        getComputedStyle(
          document.querySelector("#screen_container canvas") as HTMLElement,
        ).display !== "none",
    );

  const lastRow = async (tab: Page) =>
    (await screenText(tab))
      .split("\n")
      .filter((r) => r.trim())
      .pop();

  const scancodes = (tab: Page, codes: number[]) =>
    tab.evaluate(
      (c) => (window as any).rhcDos.emulator.keyboard_send_scancodes(c, 30),
      codes,
    );

  const ALT_F9 = [0x38, 0x43, 0xc3, 0xb8];

  /** Off camera: lines written to a file one ECHO at a time, then a clear screen. */
  async function echoInto(tab: Page, file: string, lines: string[]) {
    for (const [i, line] of lines.entries())
      await commandOnPc(tab, `ECHO ${line} ${i ? ">>" : ">"} ${file}`);
    await commandOnPc(tab, "CLS");
  }

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, in the TEST folder, the line typed but not yet run.
      await commandOnPc(tab, "CD \\DEVEL\\TINYASM\\TEST");
      await commandOnPc(tab, "CLS");
      await typeOnPc(
        tab,
        "tinyasm -f bin invaders.asm -o inv.com -dcom_file=1",
      );
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(500);
        await pressOnPc(tab, "Enter");
        await promptBack(tab);
        await typeOnPc(tab, "inv\n", 60);
        await expect.poll(() => graphical(tab), { timeout: 20_000 }).toBe(true);
        await cue("The PC just built it");
        await cue("Here are nine of them");
      });
    } finally {
      await tab.close();
    }
  });

  test("01 where they are", async () => {
    test.setTimeout(3 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    await film(viewer, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      const tab = viewer.getByTestId("dos-tab-programming");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-gcc")).toBeVisible();
      await cue("Each sheet gives the command");
      const card = viewer.getByTestId("dos-card-gcc");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-gcc")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("Open the PC");
      await focus(null);
    });
  });

  test("02 gcc", async () => {
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      // GCC takes longer than the scene: off camera, the file is written and
      // compiled, both commands left on the screen.
      await commandOnPc(tab, 'ECHO main() { puts("Hello from C"); } > hello.c');
      await commandOnPc(tab, "GCC -o hello.exe hello.c", 120_000);
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(400);
        await cue("Here is a whole C program");
        await typeOnPc(tab, "TYPE hello.c\n", 50);
        await cue("GCC made it");
        await typeOnPc(tab, "DIR /B hello.*\n", 50);
        await cue("Type hello");
        await typeOnPc(tab, "hello\n", 60);
      });
    } finally {
      await tab.close();
    }
  });

  test("03 rhide", async () => {
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, the program built with F9 (half a minute); with nothing
      // left to build, Ctrl+F9 then runs it at once.
      await commandOnPc(
        tab,
        'ECHO main() { puts("Hello from C"); return 0; } > hello.c',
      );
      await typeOnPc(tab, "RHIDE hello.c\n");
      await expect
        .poll(() => screenText(tab), { timeout: 30_000 })
        .toContain("c:/hello.c");
      await tab.waitForTimeout(1_500);
      await pressOnPc(tab, "F9");
      await expect
        .poll(() => screenText(tab), { timeout: 120_000 })
        .toMatch(/Creating: hello\.exe[^\n]*\n[^\n]*no errors/);
      await tab.waitForTimeout(2_000);
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(400);
        await cue("Control F9 runs the program");
        await pressOnPc(tab, "Ctrl+F9");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("Program exit code: 0");
        await cue("Alt F5 shows the screen");
        await pressOnPc(tab, "Enter");
        await tab.waitForTimeout(600);
        await pressOnPc(tab, "Alt+F5");
      });
    } finally {
      await tab.close();
    }
  });

  test("04 free pascal", async () => {
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, the program written and compiled in the IDE (Alt+F9);
      // with nothing left to compile, Ctrl+F9 runs it at once.
      await commandOnPc(
        tab,
        "ECHO begin WriteLn('Hello from Pascal') end. > HELLO.PAS",
      );
      await typeOnPc(tab, "FP HELLO.PAS\n");
      await expect
        .poll(() => screenText(tab), { timeout: 30_000 })
        .toContain("Alt+F9 Compile");
      await tab.waitForTimeout(1_500);
      await scancodes(tab, ALT_F9);
      await expect
        .poll(() => screenText(tab), { timeout: 60_000 })
        .toContain("Done.");
      // The compile box stays until a key is pressed.
      await pressOnPc(tab, "Enter");
      await expect
        .poll(() => screenText(tab), { timeout: 10_000 })
        .not.toContain("Done.");
      await tab.waitForTimeout(1_000);
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(400);
        await cue("The same keys work here");
        await pressOnPc(tab, "Ctrl+F9");
        await cue("Alt F5 shows what");
        await pressOnPc(tab, "Alt+F5");
        await expect
          .poll(() => screenText(tab), { timeout: 10_000 })
          .toContain("Hello from Pascal");
      });
    } finally {
      await tab.close();
    }
  });

  test("05 bcc", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await commandOnPc(
        tab,
        'ECHO main() { printf("Hello from BCC\\n"); } > hello.c',
      );
      await commandOnPc(tab, "CLS");
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(400);
        await typeOnPc(tab, "type hello.c\n", 30);
        await cue("With dash M D");
        await typeOnPc(tab, "bcc -Md -o hello.com hello.c\n", 25);
        await promptBack(tab, 60_000);
        await typeOnPc(tab, "hello\n", 30);
        await cue("This whole program is about");
        await typeOnPc(tab, "dir hello.com\n", 30);
      });
    } finally {
      await tab.close();
    }
  });

  test("06 nasm and fasm", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await echoInto(tab, "HELLO.ASM", [
        "org 100h",
        "mov dx, msg",
        "mov ah, 9",
        "int 21h",
        "mov ax, 4C00h",
        "int 21h",
        "msg db 'Hello, assembly', 13, 10, '$'",
      ]);
      // Off camera, the source on the screen and NASM's line typed, not yet
      // run (small letters: a capital costs a Shift on the way to the PC).
      await commandOnPc(tab, "type hello.asm");
      await typeOnPc(tab, "nasm -f bin -o hello.com hello.asm");
      await film(tab, shotFor(6), async ({ cue, pace }) => {
        await pace(400);
        await pressOnPc(tab, "Enter");
        await promptBack(tab);
        await cue("NASM assembles them");
        await typeOnPc(tab, "hello\n", 30);
        await cue("The flat assembler reads");
        await typeOnPc(tab, "fasm hello.asm hello.com\n", 25);
        await promptBack(tab);
        await typeOnPc(tab, "hello\n", 30);
      });
    } finally {
      await tab.close();
    }
  });

  test("07 jwasm and tinyasm", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await echoInto(tab, "HELLO.ASM", [
        ".model tiny",
        ".code",
        "org 100h",
        "start: mov dx, offset msg",
        "mov ah, 9",
        "int 21h",
        "mov ax, 4C00h",
        "int 21h",
        "msg db 'Hello from JWasm', 13, 10, '$'",
        "end start",
      ]);
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(400);
        await typeOnPc(tab, "jwasm -bin -Fohello.com hello.asm\n", 25);
        await promptBack(tab);
        await typeOnPc(tab, "hello\n", 30);
        await cue("TinyASM is tiny enough");
        await typeOnPc(tab, "cd \\devel\\tinyasm\\test\n", 25);
        await promptBack(tab);
        await typeOnPc(
          tab,
          "tinyasm -f bin pillman.asm -o pil.com -dcom_file=1\n",
          30,
        );
        await promptBack(tab);
        await cue("Their sources are");
        await typeOnPc(tab, "pil\n", 60);
      });
    } finally {
      await tab.close();
    }
  });

  test("08 sqlite", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, SQLite started: it takes longer than its sentence.
      await typeOnPc(tab, "SQLITE3\n");
      await expect
        .poll(() => lastRow(tab), { timeout: 30_000 })
        .toBe("sqlite>");
      await tab.waitForTimeout(800);
      await film(tab, shotFor(8), async ({ cue, pace }) => {
        await pace(400);
        await cue("Create a table");
        await typeOnPc(tab, "create table games(name, year);\n", 25);
        await typeOnPc(
          tab,
          "insert into games values('Zork', 1980), ('NetHack', 1987);\n",
          25,
        );
        await typeOnPc(tab, "select * from games;\n", 25);
      });
    } finally {
      await tab.close();
    }
  });
});
