/**
 * The pictures of the Atari ST's catalogue: every program on the Atari ST, as
 * retro-wasm-builder's photo pass saw it open (`scripts/atarist_shots.mjs`,
 * the Atari ST's screen alone at 640x400).
 *
 *   make atarist.shots
 *
 * Not a test: it runs only under `make atarist.shots` (the `capture` project
 * of `playwright.config.ts`). Writes
 * `apps/retro_hex_chat_web/priv/static/images/atarist/` (`pc-catalogue.ts`).
 */
import { test } from "@playwright/test";
import { captureCatalogue } from "./pc-catalogue";

test("turns the photo pass's pictures into the catalogue's", async ({
  page,
}) => {
  test.setTimeout(5 * 60_000);
  await captureCatalogue(page, {
    pc: "atarist",
    shots: "tmp/atarist/shots",
    make: "make atarist.shots",
  });
});
