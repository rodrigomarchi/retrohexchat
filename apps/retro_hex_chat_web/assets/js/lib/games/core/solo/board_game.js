/**
 * What a one-player board game drawn from an atlas shares with every other —
 * Hex Mines and Hex Sudoku: the definition's fixed parts (one player, the
 * pointer, pixel art at twice the pixels, its sounds and colours, the score as
 * it stands), the atlas loaded in the background, the end of a tick in play
 * (the sounds of its events, the match's step, the effects, a frame when
 * something moved or the clock's second turned), and the flow from play to
 * the board shown as the match ended, to its result.
 *
 * @module games/core/solo/board_game
 */

import { log } from "../../../logger.js";
import { browserAtlasIO, createAtlasLoader } from "../atlas.js";
import { playFlags } from "../events.js";
import { soloResult } from "../result.js";
import { active, createEffects, stepEffects } from "./effects.js";
import { PHASE } from "./phases.js";

/** The sound of each event bit, by the event's name: `EVENT.BOOM` plays `boom`. */
export const eventSounds = (EVENT) =>
  Object.entries(EVENT).map(([name, bit]) => [bit, name.toLowerCase()]);

/**
 * The parts of a definition every board game has the same: spread into
 * `defineGame({ ... })`. Its setup counts frames from 0, makes the effects
 * (fewer with motion reduced), runs the game's own `setup`, and loads the
 * atlas at `tilesUrl` (`name` in a warning when it fails).
 * @param {{ name: string, tilesUrl: string, sounds: object, masterVolume: number,
 *   theme: Function, finalScore: (state: object) => number,
 *   setup?: (game: object) => void }} game
 */
export const boardDefinition = ({
  name,
  tilesUrl,
  sounds,
  masterVolume,
  theme,
  finalScore,
  setup = () => {},
}) => ({
  players: 1,
  pointer: true,
  pixelArt: true,
  resolution: 2,
  inputs: {},
  audio: { sounds, masterVolume },
  theme,
  standing: (game) => soloResult(finalScore(game.gameState)),
  setup: (game) => {
    game.frameCount = 0;
    game.fx = createEffects({ reduced: reducedMotion() });
    setup(game);
    loadAtlas(game, tilesUrl, name);
  },
});

/**
 * A key's action, kept for the next tick while the match is in play: played
 * there in order with everything else, a match replays the same.
 */
export function queueKey(game, action) {
  if (action && game.gameState?.phase === PHASE.PLAYING) game.keys.push(action);
}

/** Each key's action kept since the last tick, played in order by `play`. */
export function playKeys(game, play) {
  const keys = game.keys;
  game.keys = [];
  for (const action of keys) play(game, action);
}

/**
 * The game's atlas, fetched in the background with `loader` (a card table's
 * checks its cards): `game.atlas` once it is here, a frame drawn.
 */
export function loadAtlas(game, url, name, loader = createAtlasLoader(browserAtlasIO)) {
  game.atlas = null;
  loader(url)
    .then((atlas) => {
      game.atlas = atlas;
      game.invalidate();
    })
    .catch((error) => log.warn(`[${name}] the atlas did not load`, error));
}

/** The sounds of how a match ended, played once: its events are cleared, and a frame drawn. */
export function soundTheEnd(game, sounds) {
  playFlags(game, sounds, game.gameState.events);
  game.gameState = { ...game.gameState, events: 0 };
  game.invalidate();
}

/**
 * The end of a tick in play, once its actions are played: their sounds, the
 * match's `step`, the effects, and a frame when anything moved or the clock
 * turned a second.
 */
export function endTick(game, { step, sounds }) {
  const second = Math.floor(game.gameState.clock.ticks / 60);
  playFlags(game, sounds, game.gameState.events);
  game.gameState = step(game.gameState);
  const moving = active(game.fx);
  stepEffects(game.fx, game.frameCount);
  if (moving || Math.floor(game.gameState.clock.ticks / 60) !== second) game.invalidate();
}

/**
 * The flow of a board game: in play (`tick`), then the board shown as the
 * match ended for `showTicks(state)` ticks — or until `settled(game)`, its
 * effects run out — then the result, with the sounds of an end that came
 * without a show.
 * The show steps the game's own effects (`stepEffects`): a card table's
 * cascade moves only under its own.
 * @param {{ tick: Function, sounds: Array, showTicks: (state: object) => number,
 *   finalScore: (state: object) => number, onShow?: (game: object) => void,
 *   settled?: (game: object) => boolean, onFinish?: (game: object) => void,
 *   stepEffects?: (fx: object, now: number) => void }} flow
 */
export const boardFlow = ({
  tick,
  sounds,
  showTicks,
  finalScore,
  onShow = () => {},
  settled = () => false,
  onFinish = () => {},
  stepEffects: stepShow = stepEffects,
}) => ({
  phases: PHASE,
  initial: "WAITING",
  begin: "PLAYING",
  states: {
    PLAYING: { tick },
    CELEBRATING: {
      enter: (game) => {
        onShow(game);
        game.shown = 0;
        soundTheEnd(game, sounds);
      },
      tick: (game) => {
        game.frameCount++;
        game.shown++;
        stepShow(game.fx, game.frameCount);
        game.invalidate();
        if (settled(game) || game.shown >= showTicks(game.gameState)) {
          game.gameState = { ...game.gameState, phase: PHASE.FINISHED };
        }
      },
    },
    FINISHED: {
      final: true,
      enter: (game) => {
        onFinish(game);
        soundTheEnd(game, sounds);
        game.finish({ result: soloResult(finalScore(game.gameState)) });
      },
    },
  },
});

/** Whether the player asked for less motion: a board's effects then hop, shake and run less. */
export const reducedMotion = () =>
  globalThis.matchMedia?.("(prefers-reduced-motion: reduce)")?.matches === true;

/**
 * The match moved from `before` to the state the game holds now: the effects
 * `effects` (a game's `(fx, { before, after, laid, now, random })`) draws of
 * it, and a frame.
 */
export function drawMoved(game, before, effects) {
  effects(game.fx, {
    before,
    after: game.gameState,
    laid: game.laid,
    now: game.frameCount,
    random: game.fxRandom,
  });
  game.invalidate();
}

/** What a board game's picture is drawn from: the match, the layout, the effects, the atlas, the colours, the frame. */
export const boardScene = (game) => ({
  state: game.gameState,
  laid: game.laid,
  fx: game.fx,
  atlas: game.atlas,
  colors: game.colors,
  now: game.frameCount,
});
