/**
 * EP50 Short — Drascula. Script: ../retro_hex_chat_videos/episodes/50-drascula-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { DRASCULA } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP50 Short Drascula on a phone",
  game: DRASCULA,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Drascula now" },
    { by: "bytebard", says: "the Spanish vampire comedy? no way" },
  ],
  lively: {
    by: "lumen",
    says: "back in Transylvania with John Hacker? 🧛",
    then: 0,
  },
  steps: 3,
  padCue: "A few buttons appear",
  playCue: "Action and a tap",
  noFire: true,
});
