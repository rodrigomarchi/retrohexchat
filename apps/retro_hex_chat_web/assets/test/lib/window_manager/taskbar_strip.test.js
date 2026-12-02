import { describe, it, expect } from "vitest";
import { overflowEdges, revealScrollLeft } from "../../../js/lib/window_manager/taskbar_strip";

describe("which edges of the taskbar strip have buttons past them", () => {
  it("none when every button fits", () => {
    expect(overflowEdges({ scrollLeft: 0, scrollWidth: 200, clientWidth: 200 })).toEqual({
      start: false,
      end: false,
    });
  });

  it("a sub-pixel overflow is not an edge", () => {
    expect(overflowEdges({ scrollLeft: 0, scrollWidth: 200.6, clientWidth: 200 })).toEqual({
      start: false,
      end: false,
    });
  });

  it("the far end while the strip is at its start", () => {
    expect(overflowEdges({ scrollLeft: 0, scrollWidth: 320, clientWidth: 200 })).toEqual({
      start: false,
      end: true,
    });
  });

  it("both while it is in the middle", () => {
    expect(overflowEdges({ scrollLeft: 60, scrollWidth: 320, clientWidth: 200 })).toEqual({
      start: true,
      end: true,
    });
  });

  it("the start once it is scrolled to the end", () => {
    expect(overflowEdges({ scrollLeft: 120, scrollWidth: 320, clientWidth: 200 })).toEqual({
      start: true,
      end: false,
    });
  });
});

describe("scrolling a button into the strip", () => {
  const strip = { left: 80, right: 280 };

  it("leaves a button already whole in view where it is", () => {
    expect(revealScrollLeft({ left: 120, right: 160 }, strip, 40, 16)).toBeNull();
  });

  it("scrolls back to a button past the start, clear of the arrow", () => {
    expect(revealScrollLeft({ left: 50, right: 90 }, strip, 100, 16)).toBe(54);
  });

  it("never scrolls before the start", () => {
    expect(revealScrollLeft({ left: 0, right: 40 }, strip, 20, 16)).toBe(0);
  });

  it("scrolls on to a button past the end, clear of the arrow", () => {
    expect(revealScrollLeft({ left: 250, right: 300 }, strip, 0, 16)).toBe(36);
  });
});
