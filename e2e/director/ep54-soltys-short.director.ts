/**
 * EP54 Short — Soltys. Script: ../retro_hex_chat_videos/episodes/54-soltys-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { SOLTYS } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP54 Short Soltys on a phone",
  game: SOLTYS,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Sołtys" },
    { by: "bytebard", says: "the Polish one with the runaway groom? no way" },
  ],
  lively: {
    by: "lumen",
    says: "back in Poraż with the chief? 🐓",
    then: 0,
  },
  steps: 3,
  padCue: "A few buttons appear",
  playCue: "Tap the shed's door",
  noFire: true,
});
