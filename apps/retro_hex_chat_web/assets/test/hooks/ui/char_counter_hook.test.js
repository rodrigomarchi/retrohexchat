import { mountHook, cleanupDOM } from "../../helpers/hook_helper.js";
import CharCounterHook from "../../../js/hooks/ui/char_counter_hook.js";

describe("CharCounterHook", () => {
  let hook;

  beforeEach(() => {
    hook = mountHook(CharCounterHook, {
      html: `
        <textarea id="chat-input"></textarea>
        <button data-testid="chat-input-send" disabled></button>
        <span data-testid="char-counter"></span>
      `,
    });
  });

  afterEach(() => {
    hook.destroyed?.();
    cleanupDOM();
  });

  it("shows 0/1000 on mount with empty input", () => {
    const counter = hook.el.querySelector("[data-testid='char-counter']");
    expect(counter.textContent).toBe("0/1000");
  });

  it("updates counter on input", () => {
    const input = hook.el.querySelector("#chat-input");
    const counter = hook.el.querySelector("[data-testid='char-counter']");
    input.value = "hello";
    input.dispatchEvent(new Event("input", { bubbles: true }));
    expect(counter.textContent).toBe("5/1000");
  });

  it("adds warning class above 450 chars", () => {
    const input = hook.el.querySelector("#chat-input");
    const counter = hook.el.querySelector("[data-testid='char-counter']");
    input.value = "x".repeat(451);
    input.dispatchEvent(new Event("input", { bubbles: true }));
    expect(counter.classList.contains("char-counter--warning")).toBe(true);
    expect(counter.classList.contains("char-counter--danger")).toBe(false);
  });

  it("adds danger class above 900 chars", () => {
    const input = hook.el.querySelector("#chat-input");
    const counter = hook.el.querySelector("[data-testid='char-counter']");
    input.value = "x".repeat(901);
    input.dispatchEvent(new Event("input", { bubbles: true }));
    expect(counter.classList.contains("char-counter--danger")).toBe(true);
    expect(counter.classList.contains("char-counter--warning")).toBe(false);
  });

  it("keeps Send button disabled while textarea is empty", () => {
    const button = hook.el.querySelector("[data-testid='chat-input-send']");
    expect(button.disabled).toBe(true);
  });

  it("enables Send button when textarea has content", () => {
    const input = hook.el.querySelector("#chat-input");
    const button = hook.el.querySelector("[data-testid='chat-input-send']");
    input.value = "hello";
    input.dispatchEvent(new Event("input", { bubbles: true }));
    expect(button.disabled).toBe(false);
  });

  it("re-disables Send button when textarea is cleared", () => {
    const input = hook.el.querySelector("#chat-input");
    const button = hook.el.querySelector("[data-testid='chat-input-send']");
    input.value = "hello";
    input.dispatchEvent(new Event("input", { bubbles: true }));
    input.value = "";
    input.dispatchEvent(new Event("input", { bubbles: true }));
    expect(button.disabled).toBe(true);
  });

  // A pending attachment is a message on its own; the server says so on the
  // button, and a patch that runs updated() must not take that back.
  it("keeps Send enabled with an empty textarea when an attachment is pending", () => {
    const button = hook.el.querySelector("[data-testid='chat-input-send']");
    button.dataset.canSendEmpty = "true";
    button.disabled = false;

    hook.updated();

    expect(button.disabled).toBe(false);
  });

  it("disables Send again once the attachment is gone", () => {
    const button = hook.el.querySelector("[data-testid='chat-input-send']");
    button.dataset.canSendEmpty = "true";
    hook.updated();
    button.dataset.canSendEmpty = "false";
    hook.updated();

    expect(button.disabled).toBe(true);
  });

  // LiveView writes the button too — the form lock's restore, a render from an
  // @input behind the textarea — without passing through this hook's
  // updated(). After a run of lines that left Send disabled under text.
  it("undoes a write that disables Send while the textarea holds text", async () => {
    const input = hook.el.querySelector("#chat-input");
    const button = hook.el.querySelector("[data-testid='chat-input-send']");
    input.value = "/join #retro";
    input.dispatchEvent(new Event("input", { bubbles: true }));

    button.disabled = true;
    await new Promise((resolve) => setTimeout(resolve, 0));

    expect(button.disabled).toBe(false);
  });

  it("removes classes when back to normal", () => {
    const input = hook.el.querySelector("#chat-input");
    const counter = hook.el.querySelector("[data-testid='char-counter']");
    input.value = "x".repeat(901);
    input.dispatchEvent(new Event("input", { bubbles: true }));
    input.value = "short";
    input.dispatchEvent(new Event("input", { bubbles: true }));
    expect(counter.classList.contains("char-counter--danger")).toBe(false);
    expect(counter.classList.contains("char-counter--warning")).toBe(false);
  });
});
