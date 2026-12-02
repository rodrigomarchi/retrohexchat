import { Page } from "@playwright/test";
import { ON_SCREEN_KEYBOARD, setOnScreenKeyboard } from "../helpers/touch";

/**
 * A phone's on-screen keyboard, on film.
 *
 * Headless Chrome has no keyboard to raise: the page is told one is up (the
 * suite's `setOnScreenKeyboard`, which needs `installOnScreenKeyboard` in the
 * context), so it lays itself out above it the way it does on a phone, and the
 * keyboard itself is drawn over the space it takes — a plain light keyboard
 * with no brand on it. Keys do not light up: the text arrives as typed.
 */

const ROWS = [
  ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
  ["a", "s", "d", "f", "g", "h", "j", "k", "l"],
  ["⇧", "z", "x", "c", "v", "b", "n", "m", "⌫"],
  ["?123", ",", " ", ".", "⏎"],
];

/** Raises the keyboard: the page shrinks above it, and it is drawn below. */
export async function keyboardUp(page: Page) {
  await setOnScreenKeyboard(page, ON_SCREEN_KEYBOARD);
  await page.evaluate(
    ([height, rows]) => {
      document.getElementById("director-keyboard")?.remove();
      const board = document.createElement("div");
      board.id = "director-keyboard";
      board.setAttribute("aria-hidden", "true");
      Object.assign(board.style, {
        position: "fixed",
        left: "0",
        right: "0",
        bottom: "0",
        height: `${height}px`,
        background: "#d6d9de",
        borderTop: "1px solid #b8bcc2",
        zIndex: "2147483646",
        pointerEvents: "none",
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        gap: "10px",
        padding: "10px 4px 18px",
        boxSizing: "border-box",
        fontFamily: "Roboto, Arial, sans-serif",
      });
      for (const row of rows as string[][]) {
        const line = document.createElement("div");
        Object.assign(line.style, {
          display: "flex",
          justifyContent: "center",
          gap: "5px",
        });
        for (const key of row) {
          const cap = document.createElement("div");
          const wide = key === " " ? 5 : key.length > 1 ? 1.5 : 1;
          Object.assign(cap.style, {
            flex: `${wide} 1 0`,
            maxWidth: key === " " ? "none" : `${wide * 31}px`,
            height: "46px",
            borderRadius: "6px",
            background:
              key.length > 1 || "⇧⌫⏎".includes(key) ? "#bcc0c7" : "#fff",
            boxShadow: "0 1px 0 #9aa0a6",
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            fontSize: key.length > 1 ? "14px" : "20px",
            color: "#202124",
          });
          cap.textContent = key;
          line.appendChild(cap);
        }
        board.appendChild(line);
      }
      document.documentElement.appendChild(board);
    },
    [ON_SCREEN_KEYBOARD, ROWS] as const,
  );
}

/** Puts the keyboard away. */
export async function keyboardDown(page: Page) {
  await page.evaluate(() =>
    document.getElementById("director-keyboard")?.remove(),
  );
  await setOnScreenKeyboard(page, 0);
}
