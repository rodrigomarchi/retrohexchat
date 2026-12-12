/**
 * The pictures of the ReactOS PC's catalogue: every program on the PC, as
 * retro-wasm-builder's photo pass saw it open (`scripts/reactos_shots.mjs`,
 * the PC's screen alone at 800x600).
 *
 *   make reactos.shots
 *
 * Not a test: it runs only under `make reactos.shots` (the `capture` project
 * of `playwright.config.ts`). Writes
 * `apps/retro_hex_chat_web/priv/static/images/reactos/` (`pc-catalogue.ts`).
 */
import { test } from "@playwright/test";
import { captureCatalogue } from "./pc-catalogue";

test("turns the photo pass's pictures into the catalogue's", async ({ page }) => {
  test.setTimeout(5 * 60_000);
  await captureCatalogue(page, {
    pc: "reactos",
    shots: "tmp/reactos/shots",
    make: "make reactos.shots",
  });
});
