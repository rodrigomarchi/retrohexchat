/**
 * The pictures of the DSL PC's catalogue: every program on the PC, as
 * retro-wasm-builder's photo pass saw it open (`scripts/dsl_shots.mjs`,
 * the PC's screen alone at 1024x768).
 *
 *   make dsl.shots
 *
 * Not a test: it runs only under `make dsl.shots` (the `capture` project
 * of `playwright.config.ts`). Writes
 * `apps/retro_hex_chat_web/priv/static/images/dsl/` (`pc-catalogue.ts`).
 */
import { test } from "@playwright/test";
import { captureCatalogue } from "./pc-catalogue";

test("turns the photo pass's pictures into the catalogue's", async ({
  page,
}) => {
  test.setTimeout(5 * 60_000);
  await captureCatalogue(page, {
    pc: "dsl",
    shots: "tmp/dsl/shots",
    make: "make dsl.shots",
  });
});
