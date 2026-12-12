/**
 * The pictures of the KolibriOS PC's catalogue: every program on the PC, as
 * retro-wasm-builder's photo pass saw it open (`scripts/kolibrios_shots.mjs`,
 * the PC's screen alone at 1024x768).
 *
 *   make kolibrios.shots
 *
 * Not a test: it runs only under `make kolibrios.shots` (the `capture` project
 * of `playwright.config.ts`). Writes
 * `apps/retro_hex_chat_web/priv/static/images/kolibrios/` (`pc-catalogue.ts`).
 */
import { test } from "@playwright/test";
import { captureCatalogue } from "./pc-catalogue";

test("turns the photo pass's pictures into the catalogue's", async ({ page }) => {
  test.setTimeout(5 * 60_000);
  await captureCatalogue(page, {
    pc: "kolibrios",
    shots: "tmp/kolibrios/shots",
    make: "make kolibrios.shots",
  });
});
