/**
 * EP44 Short — REKKR. Script: ../retro_hex_chat_videos/episodes/44-rekkr-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { REKKR } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP44 Short REKKR on a phone",
  game: REKKR,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has REKKR now, the Viking one" },
    { by: "bytebard", says: "the one where every pixel is drawn by hand?" },
  ],
  lively: {
    by: "lumen",
    says: "swinging an axe on the train again? ⚔️",
    then: 0,
  },
  steps: 3,
});
