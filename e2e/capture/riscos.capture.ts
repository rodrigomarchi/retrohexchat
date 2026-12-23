/**
 * The pictures of the Risc PC's catalogue: every program on the Risc PC, as
 * retro-wasm-builder's photo pass saw it open (`scripts/riscos_shots.mjs`,
 * the Risc PC's screen alone at 800x600).
 *
 *   make riscos.shots
 *
 * Not a test: it runs only under `make riscos.shots` (the `capture` project
 * of `playwright.config.ts`). Writes
 * `apps/retro_hex_chat_web/priv/static/images/riscos/` (`pc-catalogue.ts`).
 */
import { test } from "@playwright/test";
import { captureCatalogue } from "./pc-catalogue";

test("turns the photo pass's pictures into the catalogue's", async ({
  page,
}) => {
  test.setTimeout(5 * 60_000);
  await captureCatalogue(page, {
    pc: "riscos",
    shots: "tmp/riscos/shots",
    make: "make riscos.shots",
  });
});
