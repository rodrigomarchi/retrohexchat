import {
  capturePointer,
  copyText,
  findClosestWithData,
  isEditableTarget,
} from "../../../js/lib/ui/dom.js";

describe("findClosestWithData", () => {
  it("returns data attribute from matching ancestor", () => {
    const ul = document.createElement("ul");
    const li = document.createElement("li");
    li.setAttribute("phx-value-nick", "Alice");
    ul.appendChild(li);
    const span = document.createElement("span");
    li.appendChild(span);

    expect(findClosestWithData(span, "li[phx-value-nick]", "phx-value-nick")).toBe("Alice");
  });

  it("returns dataset value when using dataset key", () => {
    const table = document.createElement("table");
    const tr = document.createElement("tr");
    tr.dataset.nickname = "Bob";
    table.appendChild(tr);
    const td = document.createElement("td");
    tr.appendChild(td);

    expect(findClosestWithData(td, "tr[data-nickname]", "nickname")).toBe("Bob");
  });

  it("returns null when no matching ancestor", () => {
    const div = document.createElement("div");
    expect(findClosestWithData(div, "li[phx-value-nick]", "phx-value-nick")).toBeNull();
  });

  it("returns null when target is null", () => {
    expect(findClosestWithData(null, "li", "data-id")).toBeNull();
  });

  it("returns null when target lacks closest method", () => {
    expect(findClosestWithData({}, "li", "data-id")).toBeNull();
  });

  it("matches the target element itself", () => {
    const li = document.createElement("li");
    li.dataset.channel = "#general";
    expect(findClosestWithData(li, "[data-channel]", "channel")).toBe("#general");
  });
});

describe("isEditableTarget", () => {
  it("is false for a non-element target", () => {
    expect(isEditableTarget(null)).toBe(false);
    expect(isEditableTarget(document.createTextNode("x"))).toBe(false);
  });

  it("is true for form fields and text-editable roles", () => {
    for (const html of [
      "<input>",
      "<textarea></textarea>",
      "<select></select>",
      '<div contenteditable="true"></div>',
      '<div contenteditable=""></div>',
      '<div contenteditable="plaintext-only"></div>',
      '<div role="textbox"></div>',
    ]) {
      const host = document.createElement("div");
      host.innerHTML = html;
      expect(isEditableTarget(host.firstChild)).toBe(true);
    }
  });

  it("is true for a descendant of an editable element", () => {
    const host = document.createElement("div");
    host.innerHTML = '<div contenteditable="true"><span>inner</span></div>';
    expect(isEditableTarget(host.querySelector("span"))).toBe(true);
  });

  it("is false for a plain element", () => {
    const div = document.createElement("div");
    expect(isEditableTarget(div)).toBe(false);
  });

  it('is false for contenteditable="false"', () => {
    const host = document.createElement("div");
    host.innerHTML = '<div contenteditable="false"></div>';
    expect(isEditableTarget(host.firstChild)).toBe(false);
  });
});

describe("copyText", () => {
  afterEach(() => vi.unstubAllGlobals());

  it("writes to the clipboard", async () => {
    const writeText = vi.fn().mockResolvedValue(undefined);
    vi.stubGlobal("navigator", { clipboard: { writeText } });

    await copyText("hello");

    expect(writeText).toHaveBeenCalledWith("hello");
  });

  it("runs the fallback when the clipboard refuses, and resolves", async () => {
    vi.stubGlobal("navigator", {
      clipboard: { writeText: vi.fn().mockRejectedValue(new Error("no")) },
    });
    const fallback = vi.fn();

    await copyText("hello", { fallback });

    expect(fallback).toHaveBeenCalledOnce();
  });

  // A page without the async clipboard (an insecure origin) used to throw
  // synchronously, out of reach of the caller's .catch.
  it("rejects, rather than throwing, when there is no clipboard", async () => {
    vi.stubGlobal("navigator", {});

    await expect(copyText("hello")).rejects.toThrow("clipboard");
  });

  it("runs the fallback when there is no clipboard", async () => {
    vi.stubGlobal("navigator", {});
    const fallback = vi.fn();

    await copyText("hello", { fallback });

    expect(fallback).toHaveBeenCalledOnce();
  });
});

describe("capturePointer", () => {
  it("captures the pointer and says so", () => {
    const el = { setPointerCapture: vi.fn() };

    expect(capturePointer(el, 7, "test")).toBe(true);
    expect(el.setPointerCapture).toHaveBeenCalledWith(7);
  });

  // A pointer that is no longer active (released before the handler ran, or
  // one the browser never tracked) makes the call throw. The press that asked
  // for it still has to be handled.
  it("survives a refusal and says capture did not happen", () => {
    const refused = new DOMException(
      "No active pointer with the given id (2) is found.",
      "NotFoundError",
    );
    const el = {
      setPointerCapture: () => {
        throw refused;
      },
    };

    expect(capturePointer(el, 2, "test")).toBe(false);
  });

  it("is a no-op where the element has no capture at all", () => {
    expect(capturePointer({}, 1, "test")).toBe(false);
  });

  it("captures on a real element whose pointer is not active, without throwing", () => {
    const el = document.createElement("div");
    document.body.appendChild(el);

    expect(() => capturePointer(el, 99, "test")).not.toThrow();
    el.remove();
  });
});
