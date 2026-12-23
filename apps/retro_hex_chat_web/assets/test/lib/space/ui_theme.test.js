import { describe, it, expect, afterEach } from "vitest";

import { readUiTheme, UI_FONT_PX } from "../../../js/lib/space/ui_theme.js";

const FALLBACK = {
  bubbleInk: "ink",
  labelInk: "label",
  damage: "dmg",
  damageKo: "ko",
  damageOutline: "outline",
  hologramInk: "holo",
  family: "monospace",
};

afterEach(() => {
  document.body.replaceChildren();
});

describe("readUiTheme", () => {
  it("reads the kit's colours and font from the page it draws in", () => {
    // A browser inherits these from `.space-ui`; jsdom does not cascade custom
    // properties, so the canvas carries them itself here.
    const canvas = document.createElement("canvas");
    canvas.style.setProperty("--space-ui-bubble-ink", "rgb(1, 2, 3)");
    canvas.style.fontFamily = '"RH Pixel", monospace';
    document.body.appendChild(canvas);

    const theme = readUiTheme(canvas, FALLBACK);
    expect(theme.bubbleInk).toBe("rgb(1, 2, 3)");
    expect(theme.labelInk).toBe("label");
    // The family is the page's own computed value, quoted the way that engine
    // serializes it; the theme only puts the design size in front.
    const family = getComputedStyle(canvas).getPropertyValue("font-family");
    expect(family).toMatch(/RH Pixel/);
    expect(theme.family).toBe(family);
    expect(theme.font).toBe(`${UI_FONT_PX}px ${family}`);
  });

  it("keeps every fallback for a stand-in canvas", () => {
    const theme = readUiTheme({ getContext: () => null }, FALLBACK);
    expect(theme).toMatchObject({ bubbleInk: "ink", hologramInk: "holo" });
    expect(theme.font).toBe("12px monospace");
  });
});
