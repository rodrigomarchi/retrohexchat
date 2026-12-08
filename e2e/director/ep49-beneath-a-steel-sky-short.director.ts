/**
 * EP49 Short — Beneath a Steel Sky. Script: ../retro_hex_chat_videos/episodes/49-beneath-a-steel-sky-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { STEEL_SKY } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP49 Short Beneath a Steel Sky on a phone",
  game: STEEL_SKY,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Beneath a Steel Sky" },
    { by: "bytebard", says: "the one drawn by the Watchmen guy?" },
  ],
  lively: {
    by: "lumen",
    says: "back in Union City on the train again? 🎮",
    then: 0,
  },
  steps: 3,
  padCue: "A few buttons appear",
  playCue: "Tap the picture",
  noFire: true,
});
