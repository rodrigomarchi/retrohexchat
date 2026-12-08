/**
 * EP46 Short — Wolfenstein 3D. Script: ../retro_hex_chat_videos/episodes/46-wolfenstein-3d-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { WOLFENSTEIN_3D } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP46 Short Wolfenstein 3D on a phone",
  game: WOLFENSTEIN_3D,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Wolfenstein 3D" },
    { by: "bytebard", says: "the shareware one, from the BBS days?" },
  ],
  lively: {
    by: "lumen",
    says: "breaking out of the castle on the train again? 🎮",
    then: 0,
  },
  steps: 3,
});
