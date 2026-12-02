/**
 * The composer's Send button, decided by the textarea — controller, no LiveView.
 *
 * The server renders `disabled={@char_count == 0}`, which is right on the first
 * paint and a round trip behind the textarea after it. LiveView also writes the
 * button on its own: a render computed from an @input that has not caught up
 * yet, and the form lock around every change and submit, which puts the button
 * back from a snapshot when the reply lands. Neither passes through the hook
 * that owns this element — the lock is undone on the form, below it — so after
 * a run of lines the button could stay disabled under text ready to send.
 *
 * So every write to the button is checked against the textarea, except while a
 * submit is in flight: LiveView holds the button disabled then on purpose, and
 * the class it takes off the form when the reply lands brings the check back.
 */

const SEND_BUTTON = "[data-testid='chat-input-send']";

/**
 * Whether Send is disabled: nothing to send, or no way to send it.
 *
 * A pending attachment is something to send on its own, which only the server
 * knows (it says so on the button); a disabled textarea is the connection down.
 */
export function sendDisabled({ inputDisabled, length, canSendEmpty }) {
  return inputDisabled || (length === 0 && !canSendEmpty);
}

/** Keeps the Send button under `root` in step with `input`. */
export function createSendButtonGuard(root, input) {
  const sync = () => {
    const button = root.querySelector(SEND_BUTTON);
    if (!button) return;
    if (button.form?.classList.contains("phx-submit-loading")) return;

    const disabled = sendDisabled({
      inputDisabled: input.disabled,
      length: input.value.length,
      canSendEmpty: button.dataset.canSendEmpty === "true",
    });
    if (button.disabled !== disabled) button.disabled = disabled;
  };

  const observer = new MutationObserver(sync);

  return {
    sync,

    start() {
      observer.observe(root, {
        subtree: true,
        attributes: true,
        attributeFilter: ["disabled", "class"],
      });
      sync();
    },

    stop() {
      observer.disconnect();
    },
  };
}
