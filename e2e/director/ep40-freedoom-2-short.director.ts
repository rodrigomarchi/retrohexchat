/**
 * EP40 Short — Freedoom: Phase 2. Script: ../retro_hex_chat_videos/episodes/40-freedoom-2-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { FREEDOOM_2 } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP40 Short Freedoom: Phase 2 on a phone",
  game: FREEDOOM_2,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has the whole Freedoom project now" },
    { by: "bytebard", says: "all of it free? nice" },
  ],
  lively: { by: "lumen", says: "Phase 2 on the train again? 🔫", then: 0 },
  steps: 4,
});
