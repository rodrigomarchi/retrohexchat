/**
 * Input processing utilities for the chat input.
 *
 * Extracted from: autocomplete_hook.js, format_toolbar_hook.js, emoji_picker_hook.js
 */

/**
 * Insert text at the current cursor position in an input/textarea.
 *
 * @param {HTMLInputElement|HTMLTextAreaElement} el
 * @param {string} text
 */
export function insertAtCursor(el, text) {
  const start = el.selectionStart;
  const end = el.selectionEnd;
  const value = el.value;
  el.value = value.slice(0, start) + text + value.slice(end);
  el.selectionStart = el.selectionEnd = start + text.length;
  el.dispatchEvent(new Event("input", { bubbles: true }));
}

/**
 * Detect an autocomplete trigger in the input value.
 *
 * @param {string} value - Current input value
 * @param {number} cursorPos - Cursor position
 * @param {Function} getArgContext - Function to resolve command argument context
 * @returns {{ type: string, partial: string, command?: string } | null}
 */
export function detectTrigger(value, cursorPos, getArgContext) {
  if (!value) return null;

  // Command trigger: "/" at position 0
  if (value.startsWith("/") && !value.includes(" ")) {
    return { type: "command", partial: value.slice(1) };
  }

  // Command argument trigger: "/command " followed by partial arg
  if (value.startsWith("/")) {
    const spaceIdx = value.indexOf(" ");
    if (spaceIdx > 1) {
      const cmdName = value.slice(1, spaceIdx);
      const argText = value.slice(spaceIdx + 1);
      const argContext = getArgContext(cmdName);
      if (argContext === "arg_subcommand") {
        // Only trigger for the first argument (the subcommand itself)
        if (!argText.includes(" ")) {
          return { type: argContext, partial: argText, command: cmdName };
        }
      } else if (argContext && argText.length >= 0) {
        return { type: argContext, partial: argText, command: cmdName };
      }
    }
  }

  const textBeforeCursor = value.slice(0, cursorPos);

  const nick = triggerBefore(textBeforeCursor, "@");
  if (nick !== null) return { type: "nick", partial: nick };

  const channel = triggerBefore(textBeforeCursor, "#");
  if (channel !== null) return { type: "channel", partial: channel };

  return null;
}

/**
 * The word being typed when it starts with `char` ("@" or "#") at a word
 * boundary and has at least one character after it, else null.
 * @param {string} text - the text before the cursor
 * @param {string} char
 * @returns {string | null}
 */
function triggerBefore(text, char) {
  for (let i = text.length - 1; i >= 0; i--) {
    const ch = text[i];
    if (ch === " " || ch === "\t") return null;
    if (ch === char) {
      const atWordStart = i === 0 || /\s/.test(text[i - 1]);
      const partial = text.slice(i + 1);
      return atWordStart && partial.length >= 1 ? partial : null;
    }
  }
  return null;
}

/**
 * Determine the argument context for a command name.
 *
 * @param {string} cmdName
 * @returns {"arg_nick" | "arg_channel" | "arg_subcommand" | null}
 */
export function getArgumentContext(cmdName) {
  const subcommand = ["ns", "cs", "autojoin", "alias", "notify", "perform", "autorespond", "timer"];
  const nickAll = ["msg", "query", "whois", "whowas", "notice", "invite"];
  const nickCurrent = ["kick", "ban", "call", "p2p", "sendfile"];
  const channel = ["join", "part", "topic", "mode"];

  if (subcommand.includes(cmdName)) return "arg_subcommand";
  if (nickAll.includes(cmdName)) return "arg_nick";
  if (nickCurrent.includes(cmdName)) return "arg_nick";
  if (channel.includes(cmdName)) return "arg_channel";
  return null;
}

/**
 * Compute the max height for a textarea based on line count.
 *
 * @param {HTMLTextAreaElement} el
 * @param {number} maxLines
 * @returns {number} maxHeight in pixels
 */
export function computeMaxHeight(el, maxLines) {
  const { lineHeight, around } = boxMetrics(el);
  return around(lineHeight * maxLines);
}

function computeSingleLineHeight(el) {
  const { style, lineHeight, around } = boxMetrics(el);
  return Math.max(parsePixelValue(style.minHeight), around(lineHeight));
}

/**
 * A textarea's line height, and `around(height)`: that height with the
 * padding and border above and below added, in that order.
 * @param {HTMLTextAreaElement} el
 */
function boxMetrics(el) {
  const style = getComputedStyle(el);
  const paddingTop = parsePixelValue(style.paddingTop);
  const paddingBottom = parsePixelValue(style.paddingBottom);
  const borderTop = parsePixelValue(style.borderTopWidth);
  const borderBottom = parsePixelValue(style.borderBottomWidth);
  return {
    style,
    lineHeight: parsePixelValue(style.lineHeight, 18.2),
    around: (height) => height + paddingTop + paddingBottom + borderTop + borderBottom,
  };
}

function parsePixelValue(value, fallback = 0) {
  const parsed = Number.parseFloat(value);
  return Number.isFinite(parsed) ? parsed : fallback;
}

/**
 * Auto-resize a textarea up to a maximum height.
 *
 * @param {HTMLTextAreaElement} el
 * @param {number} maxHeight
 */
export function autoResize(el, maxHeight) {
  if (!el.value) {
    el.style.height = computeSingleLineHeight(el) + "px";
    el.style.overflowY = "hidden";
    return;
  }

  el.style.height = "auto";
  // `scrollHeight` is the content and the padding; a border-box height also
  // holds the border, which would otherwise take the last pixels of the text.
  const needed = el.scrollHeight + borderHeight(el);
  el.style.height = Math.min(needed, maxHeight) + "px";
  el.style.overflowY = needed > maxHeight ? "auto" : "hidden";
}

function borderHeight(el) {
  const style = getComputedStyle(el);
  if (style.boxSizing !== "border-box") return 0;
  return parsePixelValue(style.borderTopWidth) + parsePixelValue(style.borderBottomWidth);
}

/**
 * Parse a composer value as a slash command for the syntax tooltip.
 *
 * Three outcomes: "none" when it is not a slash command (the caller dismisses
 * any open tooltip), "query" once the command name is unambiguous (2+ chars, or
 * a space after the name), and "pending" in between, where the caller does
 * nothing and waits for more input.
 *
 * @param {string} value
 * @returns {{kind: "none"}|{kind: "pending"}|{kind: "query", command: string, args: string}}
 */
export function parseSlashCommand(value) {
  if (!value || !value.startsWith("/")) return { kind: "none" };

  const spaceIdx = value.indexOf(" ");

  if (spaceIdx > 1) {
    return { kind: "query", command: value.slice(1, spaceIdx), args: value.slice(spaceIdx + 1) };
  }

  if (spaceIdx === -1 && value.length > 2) {
    return { kind: "query", command: value.slice(1), args: "" };
  }

  return { kind: "pending" };
}

/**
 * Puts on the composer's field the placeholder the server last rendered.
 *
 * The server writes it on the composer's wrapper (`data-placeholder`), outside
 * the form. The form and the field are locked around every change and submit,
 * and LiveView restores them from a snapshot when the reply lands — a snapshot
 * that can still name the conversation before the one now on screen. The
 * wrapper is never locked, so it is the value to trust.
 *
 * @param {HTMLTextAreaElement|HTMLInputElement} input
 */
export function syncPlaceholder(input) {
  const placeholder = input.closest("[data-placeholder]")?.dataset.placeholder;
  if (placeholder !== undefined && input.placeholder !== placeholder) {
    input.placeholder = placeholder;
  }
}
