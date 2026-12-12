/**
 * The pictures of the DOS Prompt's catalogue: every program on the PC, as
 * retro-wasm-builder's proof saw it running (`scripts/dos_programs_check.mjs
 * --shots`, the PC's screen alone at 800x520).
 *
 *   make dos.shots
 *
 * Not a test: it runs only under `make dos.shots` (the `capture` project of
 * `playwright.config.ts`). Writes `apps/retro_hex_chat_web/priv/static/images/dos/`
 * (`pc-catalogue.ts`).
 */
import { test } from "@playwright/test";
import { captureCatalogue } from "./pc-catalogue";

test("turns the proof's pictures into the catalogue's", async ({ page }) => {
  test.setTimeout(5 * 60_000);
  await captureCatalogue(page, {
    pc: "dos",
    shots: "tmp/dos/shots",
    make: "the proof with --shots (make dos.shots)",
  });
});
