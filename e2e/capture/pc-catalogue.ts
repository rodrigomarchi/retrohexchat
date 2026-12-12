/**
 * Turns a PC's proof pictures into its catalogue's: one PNG per program,
 * written by retro-wasm-builder's proof into its `tmp/<pc>/shots/`, becomes
 * `<id>.webp` and a halved `<id>-half.webp`, and their sizes go in
 * `manifest.json`, which the app's sheets read at compile time
 * (`RetroHexChatWeb.Pcs.Sheets`). A program with no picture is reported,
 * never guessed.
 *
 * Used by `dos.capture.ts`, `reactos.capture.ts`, `kolibrios.capture.ts`, `riscos.capture.ts`, `atarist.capture.ts`, `dsl.capture.ts` and `pdp11.capture.ts`.
 */
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import type { Page } from "@playwright/test";
import { sortKeys, toWebp } from "../scripts/lib/images.mjs";

export const BUILDER = path.resolve(__dirname, "../../../retro-wasm-builder");
const WEBP_QUALITY = 0.85;

export async function captureCatalogue(
  page: Page,
  { pc, shots, make }: { pc: string; shots: string; make: string },
): Promise<void> {
  const outDir = path.resolve(
    __dirname,
    `../../apps/retro_hex_chat_web/priv/static/images/${pc}`,
  );
  const catalogue = JSON.parse(
    readFileSync(path.join(BUILDER, `priv/${pc}/programs.json`), "utf8"),
  ) as { programs: { id: string }[] };
  mkdirSync(outDir, { recursive: true });
  await page.goto("about:blank");

  const manifest: Record<string, { width: number; height: number }> = {};
  const missing: string[] = [];
  for (const { id } of catalogue.programs) {
    const file = path.join(BUILDER, shots, `${id}.png`);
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
    writeFileSync(path.join(outDir, `${id}.webp`), full.webp);
    writeFileSync(path.join(outDir, `${id}-half.webp`), half.webp);
    manifest[id] = { width: full.width, height: full.height };
  }

  writeFileSync(
    path.join(outDir, "manifest.json"),
    JSON.stringify(sortKeys(manifest), null, 2) + "\n",
  );
  if (missing.length)
    throw new Error(`no picture for ${missing.join(", ")}: run ${make}`);
}
