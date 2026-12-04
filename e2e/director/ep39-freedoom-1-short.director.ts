/**
 * EP39 Short — Freedoom. Script: ../retro_hex_chat_videos/episodes/39-freedoom-1-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { FREEDOOM_1 } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP39 Short Freedoom on a phone",
  game: FREEDOOM_1,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has the whole Freedoom project now" },
    { by: "bytebard", says: "all of it free? nice" },
  ],
  lively: { by: "lumen", says: "Freedoom on the train again? 🔫", then: 0 },
  steps: 2,
});
