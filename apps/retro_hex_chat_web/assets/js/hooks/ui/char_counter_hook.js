/**
 * LiveView hook for real-time character counter on chat input.
 *
 * Updates counter text and applies warning/danger color classes, and binds
 * the Send button to the textarea (`lib/chat/send_button.js`): the button is
 * disabled exactly when there is nothing to send, whatever else wrote it.
 */
import { getCounterState } from "../../lib/ui/counter.js";
import { createSendButtonGuard } from "../../lib/chat/send_button.js";

const CharCounterHook = {
  mounted() {
    this.input = this.el.querySelector("#chat-input");
    this.counter = this.el.querySelector("[data-testid='char-counter']");
    if (!this.input || !this.counter) return;

    this.maxLength = 1000;
    this.sendButton = createSendButtonGuard(this.el, this.input);
    this.sendButton.start();
    this.refresh();

    this.input.addEventListener("input", () => this.refresh());
  },

  updated() {
    if (this.input && this.counter) {
      this.refresh();
    }
  },

  destroyed() {
    this.sendButton?.stop();
  },

  refresh() {
    this.updateCounter();
    this.sendButton.sync();
  },

  updateCounter() {
    const { text, severity } = getCounterState(this.input.value.length, this.maxLength);

    this.counter.textContent = text;
    this.counter.classList.toggle("char-counter--warning", severity === "warning");
    this.counter.classList.toggle("char-counter--danger", severity === "danger");
  },
};

export default CharCounterHook;
