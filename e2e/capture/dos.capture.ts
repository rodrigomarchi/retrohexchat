/**
 * The pictures of the DOS Prompt's catalogue: every program on the PC, as
 * retro-wasm-builder's proof saw it running (`scripts/dos_programs_check.mjs
 * --shots`, the PC's screen alone at 800x520).
 *
 *   make dos.shots
 *
 * Not a test: it runs only under `make dos.shots` (the `capture` project of
 * `playwright.config.ts`). The proof writes one PNG per program into the
 * builder's `tmp/dos/shots/`; this turns each into `<id>.webp` and a halved
 * `<id>-half.webp`, and records their sizes in `manifest.json`, which
 * `RetroHexChatWeb.Dos.Sheets` reads at compile time. A program with no
 * picture is reported, never guessed.
 *
 * Writes `apps/retro_hex_chat_web/priv/static/images/dos/`.
 */
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { test } from "@playwright/test";
import { sortKeys, toWebp } from "../scripts/lib/images.mjs";

const BUILDER = path.resolve(__dirname, "../../../retro-wasm-builder");
const SHOTS = path.join(BUILDER, "tmp/dos/shots");
const OUT_DIR = path.resolve(
  __dirname,
  "../../apps/retro_hex_chat_web/priv/static/images/dos",
);
const WEBP_QUALITY = 0.85;

test("turns the proof's pictures into the catalogue's", async ({ page }) => {
  test.setTimeout(5 * 60_000);
  const catalogue = JSON.parse(
    readFileSync(path.join(BUILDER, "priv/dos/programs.json"), "utf8"),
  ) as { programs: { id: string }[] };
  mkdirSync(OUT_DIR, { recursive: true });
  await page.goto("about:blank");

  const manifest: Record<string, { width: number; height: number }> = {};
  const missing: string[] = [];
  for (const { id } of catalogue.programs) {
    const file = path.join(SHOTS, `${id}.png`);
    if (!existsSync(file)) {
      missing.push(id);
      continue;
    }
    const png = readFileSync(file);
    const full = await toWebp(page, png, { quality: WEBP_QUALITY });
    const half = await toWebp(page, png, {
      quality: WEBP_QUALITY,
      maxWidth: full.width / 2,
    });
    writeFileSync(path.join(OUT_DIR, `${id}.webp`), full.webp);
    writeFileSync(path.join(OUT_DIR, `${id}-half.webp`), half.webp);
    manifest[id] = { width: full.width, height: full.height };
  }

  writeFileSync(
    path.join(OUT_DIR, "manifest.json"),
    JSON.stringify(sortKeys(manifest), null, 2) + "\n",
  );
  if (missing.length)
    throw new Error(
      `no picture for ${missing.join(", ")}: run the proof with --shots (make dos.shots)`,
    );
});
