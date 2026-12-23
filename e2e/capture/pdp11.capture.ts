/**
 * The pictures of the PDP-11's catalogue: every program on the PDP-11, as
 * retro-wasm-builder's photo pass saw it open (`scripts/pdp11_shots.mjs`,
 * the console alone).
 *
 *   make pdp11.shots
 *
 * Not a test: it runs only under `make pdp11.shots` (the `capture` project
 * of `playwright.config.ts`). Writes
 * `apps/retro_hex_chat_web/priv/static/images/pdp11/` (`pc-catalogue.ts`).
 */
import { test } from "@playwright/test";
import { captureCatalogue } from "./pc-catalogue";

test("turns the photo pass's pictures into the catalogue's", async ({
  page,
}) => {
  test.setTimeout(5 * 60_000);
  await captureCatalogue(page, {
    pc: "pdp11",
    shots: "tmp/pdp11/shots",
    make: "make pdp11.shots",
  });
});
