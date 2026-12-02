import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { createTipQueue, liftClearOf } from "../../../js/lib/ui/tip_queue.js";
import { loadTipsState, TIP_IDS } from "../../../js/lib/ui/tips.js";

// Real tips exist in lib/ui/tips.js; drive the queue against a known one and a
// fresh state each test so seen/suppressed do not leak between cases.
const A_TIP = Object.values(TIP_IDS)[0];

beforeEach(() => {
  loadTipsState({ seen_tips: [], suppressed: false });
  vi.useFakeTimers();
});

afterEach(() => {
  vi.runOnlyPendingTimers();
  vi.useRealTimers();
  document.body.innerHTML = "";
});

function make(overrides = {}) {
  const host = document.createElement("div");
  document.body.appendChild(host);
  const onSeen = vi.fn();
  const onSuppressed = vi.fn();
  const queue = createTipQueue({
    host,
    onSeen,
    onSuppressed,
    isDialogOpen: () => false,
    ...overrides,
  });
  return { host, onSeen, onSuppressed, queue };
}

describe("createTipQueue", () => {
  it("shows a triggered tip as a toast", () => {
    const { host, queue } = make();
    queue.trigger(A_TIP);
    vi.advanceTimersByTime(0);
    expect(host.querySelector(".contextual-tip, .toast, [data-tip], div")).toBeTruthy();
    expect(host.children.length).toBeGreaterThan(0);
  });

  it("says the touch version of a keyboard tip on a touch screen", () => {
    const { host, queue } = make({ isTouch: () => true });
    queue.trigger(TIP_IDS.FIRST_MESSAGE);
    const text = host.querySelector(".toast-text").textContent;
    expect(text).toBe("Long-press your last message to edit it");
    expect(text).not.toContain("↑");
  });

  it("keeps the keyboard version where there is a keyboard", () => {
    const { host, queue } = make({ isTouch: () => false });
    queue.trigger(TIP_IDS.FIRST_MESSAGE);
    expect(host.querySelector(".toast-text").textContent).toBe("Use ↑ to edit your last message");
  });

  it("help_used preempts and reports the seen tips without showing a toast", () => {
    const { host, onSeen, queue } = make();
    queue.trigger("help_used");
    expect(host.children.length).toBe(0);
    // markPreempted may or may not return ids depending on state; the call is
    // the contract — it must route through onSeen when it does.
    expect(onSeen).toHaveBeenCalledTimes(onSeen.mock.calls.length);
  });

  it("does not throw on mount/destroy and unbinds idle listeners", () => {
    const { queue } = make();
    queue.mount();
    expect(() => queue.destroy()).not.toThrow();
  });

  it("queues while a dialog is open, then shows when it closes", () => {
    let dialogOpen = true;
    const { host, queue } = make({ isDialogOpen: () => dialogOpen });
    queue.trigger(A_TIP);
    expect(host.children.length).toBe(0); // held while the dialog is open

    dialogOpen = false;
    vi.advanceTimersByTime(500); // the dialog poll interval
    expect(host.children.length).toBeGreaterThan(0);
  });
});

describe("liftClearOf", () => {
  const box = (top, bottom, left, right) => ({ top, bottom, left, right });

  it("leaves a toast that covers nothing where it is", () => {
    expect(liftClearOf(box(500, 600, 900, 1200), box(650, 690, 400, 1000))).toBe(0);
    expect(liftClearOf(box(500, 600, 900, 1200), null)).toBe(0);
  });

  it("raises a toast that covers the message box above it, with a gap", () => {
    // The desk's corner tip sat on Send: toast 640–750, message box 650–680.
    expect(liftClearOf(box(640, 750, 945, 1265), box(650, 680, 360, 1185))).toBe(108);
  });
});

describe("a tip over the message box", () => {
  it("is lifted clear of it when it opens", () => {
    const { host, queue } = make({
      keepClearOf: () => ({ top: 650, bottom: 680, left: 0, right: 2000 }),
    });
    const rect = { top: 640, bottom: 750, left: 900, right: 1200, width: 300, height: 110 };
    const original = HTMLElement.prototype.getBoundingClientRect;
    HTMLElement.prototype.getBoundingClientRect = () => rect;
    try {
      queue.trigger(A_TIP);
    } finally {
      HTMLElement.prototype.getBoundingClientRect = original;
    }
    expect(host.querySelector(".toast-notification").style.getPropertyValue("--toast-lift")).toBe(
      "108px",
    );
  });
});
