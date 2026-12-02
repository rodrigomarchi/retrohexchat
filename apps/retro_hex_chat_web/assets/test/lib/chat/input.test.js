import {
  insertAtCursor,
  detectTrigger,
  getArgumentContext,
  computeMaxHeight,
  autoResize,
  parseSlashCommand,
  syncPlaceholder,
} from "../../../js/lib/chat/input.js";
import "../../helpers/hook_helper.js"; // for scrollIntoView stub
import { cleanupDOM } from "../../helpers/hook_helper.js";

describe("lib/input", () => {
  afterEach(() => {
    cleanupDOM();
  });

  // ── insertAtCursor ─────────────────────────────────────

  describe("insertAtCursor", () => {
    function makeInput(value = "", selStart = 0, selEnd = 0) {
      const el = document.createElement("textarea");
      document.body.appendChild(el);
      el.value = value;
      el.selectionStart = selStart;
      el.selectionEnd = selEnd;
      return el;
    }

    it("inserts at empty input", () => {
      const el = makeInput();
      insertAtCursor(el, "hello");
      expect(el.value).toBe("hello");
      expect(el.selectionStart).toBe(5);
    });

    it("inserts in the middle", () => {
      const el = makeInput("abcd", 2, 2);
      insertAtCursor(el, "XY");
      expect(el.value).toBe("abXYcd");
      expect(el.selectionStart).toBe(4);
    });

    it("replaces selection", () => {
      const el = makeInput("hello world", 6, 11);
      insertAtCursor(el, "earth");
      expect(el.value).toBe("hello earth");
    });

    it("dispatches input event", () => {
      const el = makeInput();
      let fired = false;
      el.addEventListener("input", () => {
        fired = true;
      });
      insertAtCursor(el, "x");
      expect(fired).toBe(true);
    });

    it("inserts at end", () => {
      const el = makeInput("abc", 3, 3);
      insertAtCursor(el, "!");
      expect(el.value).toBe("abc!");
      expect(el.selectionStart).toBe(4);
    });
  });

  // ── detectTrigger ──────────────────────────────────────

  describe("detectTrigger", () => {
    const getCtx = getArgumentContext;

    it("detects command trigger /cmd", () => {
      expect(detectTrigger("/join", 5, getCtx)).toEqual({ type: "command", partial: "join" });
    });

    it("detects empty command /", () => {
      expect(detectTrigger("/", 1, getCtx)).toEqual({ type: "command", partial: "" });
    });

    it("detects arg_nick for /msg user", () => {
      expect(detectTrigger("/msg alice", 10, getCtx)).toEqual({
        type: "arg_nick",
        partial: "alice",
        command: "msg",
      });
    });

    it("detects arg_channel for /join #ch", () => {
      expect(detectTrigger("/join #gen", 10, getCtx)).toEqual({
        type: "arg_channel",
        partial: "#gen",
        command: "join",
      });
    });

    it("detects @nick at word boundary", () => {
      expect(detectTrigger("hey @rod", 8, getCtx)).toEqual({ type: "nick", partial: "rod" });
    });

    it("detects @nick at start", () => {
      expect(detectTrigger("@alice", 6, getCtx)).toEqual({ type: "nick", partial: "alice" });
    });

    it("detects #channel at word boundary", () => {
      expect(detectTrigger("go #gen", 7, getCtx)).toEqual({ type: "channel", partial: "gen" });
    });

    it("returns null for plain text", () => {
      expect(detectTrigger("hello world", 11, getCtx)).toBeNull();
    });

    it("returns null for empty/null", () => {
      expect(detectTrigger("", 0, getCtx)).toBeNull();
      expect(detectTrigger(null, 0, getCtx)).toBeNull();
    });

    it("requires min 1 char after @ trigger", () => {
      expect(detectTrigger("@", 1, getCtx)).toBeNull();
    });

    it("requires min 1 char after # trigger", () => {
      expect(detectTrigger("#", 1, getCtx)).toBeNull();
    });
  });

  // ── getArgumentContext ─────────────────────────────────

  describe("getArgumentContext", () => {
    it("returns arg_nick for nick commands", () => {
      expect(getArgumentContext("msg")).toBe("arg_nick");
      expect(getArgumentContext("whois")).toBe("arg_nick");
      expect(getArgumentContext("kick")).toBe("arg_nick");
      expect(getArgumentContext("invite")).toBe("arg_nick");
    });

    it("returns arg_channel for channel commands", () => {
      expect(getArgumentContext("join")).toBe("arg_channel");
      expect(getArgumentContext("part")).toBe("arg_channel");
      expect(getArgumentContext("topic")).toBe("arg_channel");
    });

    it("returns arg_subcommand for subcommand commands", () => {
      expect(getArgumentContext("ns")).toBe("arg_subcommand");
      expect(getArgumentContext("cs")).toBe("arg_subcommand");
      expect(getArgumentContext("autojoin")).toBe("arg_subcommand");
      expect(getArgumentContext("alias")).toBe("arg_subcommand");
      expect(getArgumentContext("notify")).toBe("arg_subcommand");
      expect(getArgumentContext("perform")).toBe("arg_subcommand");
      expect(getArgumentContext("autorespond")).toBe("arg_subcommand");
      expect(getArgumentContext("timer")).toBe("arg_subcommand");
    });

    it("returns null for unknown commands", () => {
      expect(getArgumentContext("quit")).toBeNull();
      expect(getArgumentContext("help")).toBeNull();
    });
  });

  // ── detectTrigger: subcommand ───────────────────────────

  describe("detectTrigger subcommand", () => {
    const getCtx = getArgumentContext;

    it("detects subcommand trigger /ns reg", () => {
      expect(detectTrigger("/ns reg", 7, getCtx)).toEqual({
        type: "arg_subcommand",
        partial: "reg",
        command: "ns",
      });
    });

    it("detects subcommand trigger /ns with empty partial", () => {
      expect(detectTrigger("/ns ", 4, getCtx)).toEqual({
        type: "arg_subcommand",
        partial: "",
        command: "ns",
      });
    });

    it("does not trigger subcommand after second space", () => {
      expect(detectTrigger("/ns register password", 21, getCtx)).toBeNull();
    });
  });

  // ── computeMaxHeight ───────────────────────────────────

  describe("computeMaxHeight", () => {
    it("computes positive value", () => {
      const el = document.createElement("textarea");
      document.body.appendChild(el);
      const result = computeMaxHeight(el, 5);
      expect(result).toBeGreaterThan(0);
    });
  });

  // ── autoResize ─────────────────────────────────────────

  describe("autoResize", () => {
    it("sets height style on element", () => {
      const el = document.createElement("textarea");
      document.body.appendChild(el);
      el.value = "test";
      autoResize(el, 100);
      expect(el.style.height).toBeDefined();
    });

    it("keeps an empty textarea to one row even when placeholder inflates scrollHeight", () => {
      const el = document.createElement("textarea");
      document.body.appendChild(el);
      el.value = "";
      el.placeholder = "Message to #lobby - / for commands";
      el.style.minHeight = "40px";
      Object.defineProperty(el, "scrollHeight", { configurable: true, value: 82 });

      autoResize(el, 100);

      expect(el.style.height).toBe("40px");
      expect(el.style.overflowY).toBe("hidden");
    });

    it("still expands non-empty textarea content up to the maximum height", () => {
      const el = document.createElement("textarea");
      document.body.appendChild(el);
      el.value = "line 1\nline 2\nline 3";
      Object.defineProperty(el, "scrollHeight", { configurable: true, value: 82 });

      autoResize(el, 100);

      expect(el.style.height).toBe("82px");
      expect(el.style.overflowY).toBe("hidden");
    });

    it("adds a border-box field's border, so the last line is not cut", () => {
      const el = document.createElement("textarea");
      document.body.appendChild(el);
      el.style.boxSizing = "border-box";
      el.style.border = "1px solid";
      el.value = "line 1\nline 2";
      Object.defineProperty(el, "scrollHeight", { configurable: true, value: 50 });

      autoResize(el, 100);

      expect(el.style.height).toBe("52px");
      expect(el.style.overflowY).toBe("hidden");
    });

    it("scrolls once the content and its border pass the maximum", () => {
      const el = document.createElement("textarea");
      document.body.appendChild(el);
      el.style.boxSizing = "border-box";
      el.style.border = "1px solid";
      el.value = "a long draft";
      Object.defineProperty(el, "scrollHeight", { configurable: true, value: 99 });

      autoResize(el, 100);

      expect(el.style.height).toBe("100px");
      expect(el.style.overflowY).toBe("auto");
    });
  });
});

describe("parseSlashCommand", () => {
  it("is none for a non-slash value", () => {
    expect(parseSlashCommand("hello").kind).toBe("none");
    expect(parseSlashCommand("").kind).toBe("none");
  });

  it("is pending until the command name is unambiguous", () => {
    expect(parseSlashCommand("/").kind).toBe("pending");
    expect(parseSlashCommand("/j").kind).toBe("pending");
  });

  it("queries once there is a 2+ char name", () => {
    expect(parseSlashCommand("/jo")).toEqual({ kind: "query", command: "jo", args: "" });
  });

  it("queries a one-letter command once a space follows it", () => {
    expect(parseSlashCommand("/j ")).toEqual({ kind: "query", command: "j", args: "" });
  });

  it("splits command and args on the first space", () => {
    expect(parseSlashCommand("/join #general now")).toEqual({
      kind: "query",
      command: "join",
      args: "#general now",
    });
  });
});

describe("syncPlaceholder", () => {
  afterEach(() => {
    document.body.innerHTML = "";
  });

  it("puts the composer's placeholder on the field", () => {
    document.body.innerHTML = `<div data-placeholder="Message to #retro"><form><textarea placeholder="Message to lumen"></textarea></form></div>`;
    const field = document.querySelector("textarea");

    syncPlaceholder(field);

    expect(field.placeholder).toBe("Message to #retro");
  });

  it("leaves a field outside a composer alone", () => {
    document.body.innerHTML = `<textarea placeholder="Search"></textarea>`;
    const field = document.querySelector("textarea");

    syncPlaceholder(field);

    expect(field.placeholder).toBe("Search");
  });
});
