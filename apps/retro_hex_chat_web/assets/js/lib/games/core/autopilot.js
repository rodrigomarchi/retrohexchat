/**
 * A seat played by the game's own AI through the keyboard: the controller
 * decides, and the autopilot presses and releases the keys a person would, so
 * the match runs exactly as it does under a person's hands — the same key
 * handlers, the same inputs on the wire.
 *
 * Nothing turns it on but a page that sets `globalThis.__rhcAutopilot` before
 * the game loads — the video director films matches this way — and only on a
 * page the e2e server built: it carries `<meta name="rhc-autopilot">`, which no
 * other build prints, so a ranked match can never be handed to the computer.
 *
 * @module games/core/autopilot
 */

/**
 * The global a page sets to have its seat played: `{ difficulty, seed }` —
 * `seed`, when given, deals the match it plays (a film needs a known deal).
 */
export const AUTOPILOT_GLOBAL = "__rhcAutopilot";

/** The meta only the e2e server's pages carry. */
export const AUTOPILOT_META = 'meta[name="rhc-autopilot"]';

/**
 * The autopilot this page asked for, or null — always null on a page not
 * built by the e2e server.
 * @param {object} [scope]
 * @returns {{ difficulty: string|undefined, seed?: number }|null}
 */
export function autopilotRequest(scope = globalThis) {
  if (!scope?.document?.querySelector?.(AUTOPILOT_META)) return null;
  const request = scope[AUTOPILOT_GLOBAL];
  if (!request || typeof request !== "object") return null;
  const difficulty = typeof request.difficulty === "string" ? request.difficulty : undefined;
  return Number.isInteger(request.seed) && request.seed > 0
    ? { difficulty, seed: request.seed }
    : { difficulty };
}

/**
 * Leaves the state the autopilot was last shown on the page's request, as
 * `seen`, where the video director reads how far a match has gone (its
 * round, its phase) to film each part of it.
 * @param {object} observed - what the controller was shown this step
 * @param {object} [scope]
 */
export function reportSeen(observed, scope = globalThis) {
  const request = scope?.[AUTOPILOT_GLOBAL];
  if (request && typeof request === "object") request.seen = observed?.state ?? null;
}

/**
 * @param {object} options
 * @param {{ nextInputs: (observed: object) => object|null }} options.controller
 * @param {Record<string, readonly string[]>} options.inputs - each input's keys, the first pressed
 * @param {() => object} options.observe - what the controller is shown each step
 * @param {{ dispatchEvent: (event: Event) => boolean }} [options.target]
 * @param {(observed: object) => void} [options.report] - told what each step was shown
 * @returns {{ step: () => void, release: () => void, held: () => string[] }}
 */
export function createAutopilot({ controller, inputs, observe, target = globalThis, report }) {
  const held = new Set();

  const send = (type, name) => {
    const key = inputs[name][0];
    target.dispatchEvent(new KeyboardEvent(type, { key, bubbles: true, cancelable: true }));
  };

  return {
    step() {
      const observed = observe();
      report?.(observed);
      const next = controller.nextInputs(observed);
      if (!next) return;
      for (const name of Object.keys(inputs)) {
        const want = next[name] === true;
        if (want && !held.has(name)) {
          held.add(name);
          send("keydown", name);
        } else if (!want && held.has(name)) {
          held.delete(name);
          send("keyup", name);
        }
      }
    },
    release() {
      for (const name of held) send("keyup", name);
      held.clear();
    },
    held: () => [...held],
  };
}

/** Ticks a tap is held, and a drag takes to travel, as a hand would. */
const TAP_TICKS = 4;
const DRAG_TICKS = 14;

/**
 * A pointer game played by its player through the canvas: each action the
 * controller picks — a tap at a point, or a drag from one point to another,
 * in the canvas's own pixels — becomes the pointer events a hand makes
 * (down, the moves, up), sent to the canvas one tick at a time, then a
 * pause before the next.
 *
 * @param {object} options
 * @param {{ nextGesture: (observed: object) => object|null, pause?: number }} options.controller -
 *   `{ tap: {x, y}, button? }` (`button: "secondary"`, the right one), `{ drag: { from: {x, y},
 *   to: {x, y} } }` or null (nothing to do);
 *   its `pause`, the ticks it thinks between two actions, when it has one
 * @param {() => object} options.observe - what the controller is shown before each action
 * @param {HTMLCanvasElement} options.canvas - where the events are sent
 * @param {() => { width: number, height: number }} options.view - the canvas's pixels
 * @param {number} [options.pause] - ticks between two actions
 * @param {(observed: object) => void} [options.report]
 * @returns {{ step: () => void, release: () => void, held: () => string[] }}
 */
export function createPointerAutopilot({ controller, observe, canvas, view, pause = 24, report }) {
  let script = [];
  let wait = 0;
  let down = false;

  const client = ({ x, y }) => {
    const rect = canvas.getBoundingClientRect();
    const { width, height } = view();
    const scale = Math.min(rect.width / width, rect.height / height);
    const left = rect.left + (rect.width - width * scale) / 2;
    const top = rect.top + (rect.height - height * scale) / 2;
    return { clientX: left + (x + 0.5) * scale, clientY: top + (y + 0.5) * scale };
  };

  const send = (type, point, button = 0) => {
    const init = {
      ...client(point),
      bubbles: true,
      cancelable: true,
      button,
      pointerId: 1,
      pointerType: "mouse",
    };
    const Event = globalThis.PointerEvent ?? globalThis.MouseEvent;
    const event = new Event(type, init);
    // A page with no PointerEvent (a test's) still says which pointer.
    if (!("pointerId" in event)) Object.defineProperty(event, "pointerId", { value: 1 });
    if (!("pointerType" in event)) Object.defineProperty(event, "pointerType", { value: "mouse" });
    canvas.dispatchEvent(event);
    if (type === "pointerdown") down = true;
    if (type === "pointerup") down = false;
  };

  /** The events of an action, one list per tick. */
  const scripted = (action) => {
    if (action.tap) {
      // The secondary button, for a game that reads it (a flag in Mines).
      const button = action.button === "secondary" ? 2 : 0;
      const at = action.tap;
      return [
        [["pointerdown", at, button]],
        ...Array(TAP_TICKS - 1).fill([]),
        [["pointerup", at, button]],
      ];
    }
    const { from, to } = action.drag;
    const ticks = [[["pointerdown", from]]];
    for (let i = 1; i <= DRAG_TICKS; i++) {
      const t = i / DRAG_TICKS;
      const at = { x: from.x + (to.x - from.x) * t, y: from.y + (to.y - from.y) * t };
      ticks.push([["pointermove", at]]);
    }
    ticks.push([["pointerup", to]]);
    return ticks;
  };

  return {
    step() {
      if (script.length > 0) {
        for (const [type, point, button] of script.shift()) send(type, point, button);
        if (script.length === 0) wait = controller.pause ?? pause;
        return;
      }
      if (wait > 0) {
        wait--;
        return;
      }
      const observed = observe();
      report?.(observed);
      const action = controller.nextGesture(observed);
      if (action) script = scripted(action);
    },
    release() {
      script = [];
      if (down) send("pointercancel", { x: 0, y: 0 });
    },
    held: () => (down ? ["pointer"] : []),
  };
}
