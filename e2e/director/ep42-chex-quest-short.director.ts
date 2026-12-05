/**
 * EP42 Short — Chex Quest. Script: ../retro_hex_chat_videos/episodes/42-chex-quest-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { CHEX_QUEST } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP42 Short Chex Quest on a phone",
  game: CHEX_QUEST,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Chex Quest, the cereal box one" },
    { by: "bytebard", says: "the Flemoids! I had that CD" },
  ],
  lively: {
    by: "lumen",
    says: "zorching Flemoids on the train again? 🥣",
    then: 0,
  },
  steps: 3,
});
