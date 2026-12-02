import { createSendButtonGuard, sendDisabled } from "../../../js/lib/chat/send_button.js";

// The Send button follows the textarea, whoever else writes it. A snapshot the
// form lock restores, or a render from an @input a round trip behind, once left
// it disabled under text ready to send.

function fixture() {
  document.body.innerHTML = `
    <div id="root">
      <form id="form">
        <textarea id="chat-input"></textarea>
        <button type="submit" data-testid="chat-input-send" data-can-send-empty="false" disabled></button>
      </form>
    </div>
  `;
  return {
    root: document.getElementById("root"),
    form: document.getElementById("form"),
    input: document.getElementById("chat-input"),
    button: document.querySelector("[data-testid='chat-input-send']"),
  };
}

const flushObserver = () => new Promise((resolve) => setTimeout(resolve, 0));

describe("sendDisabled", () => {
  it("is disabled with nothing to send", () => {
    expect(sendDisabled({ inputDisabled: false, length: 0, canSendEmpty: false })).toBe(true);
  });

  it("is enabled with text, or with an attachment alone", () => {
    expect(sendDisabled({ inputDisabled: false, length: 3, canSendEmpty: false })).toBe(false);
    expect(sendDisabled({ inputDisabled: false, length: 0, canSendEmpty: true })).toBe(false);
  });

  it("is disabled while the textarea is (the connection is down)", () => {
    expect(sendDisabled({ inputDisabled: true, length: 3, canSendEmpty: false })).toBe(true);
  });
});

describe("createSendButtonGuard", () => {
  afterEach(() => {
    document.body.innerHTML = "";
  });

  it("undoes a write that disables Send under text ready to send", async () => {
    const { root, input, button } = fixture();
    const guard = createSendButtonGuard(root, input);
    guard.start();

    input.value = "/join #retro";
    guard.sync();
    expect(button.disabled).toBe(false);

    // What the form lock's restore, or a render behind the textarea, does.
    button.disabled = true;
    await flushObserver();

    expect(button.disabled).toBe(false);
    guard.stop();
  });

  it("leaves Send alone while a submit is in flight, and checks it when the reply lands", async () => {
    const { root, form, input, button } = fixture();
    const guard = createSendButtonGuard(root, input);
    guard.start();
    input.value = "hello";
    guard.sync();

    form.classList.add("phx-submit-loading");
    button.disabled = true;
    await flushObserver();
    expect(button.disabled).toBe(true);

    form.classList.remove("phx-submit-loading");
    await flushObserver();
    expect(button.disabled).toBe(false);
    guard.stop();
  });

  it("stops checking once stopped", async () => {
    const { root, input, button } = fixture();
    const guard = createSendButtonGuard(root, input);
    guard.start();
    input.value = "hello";
    guard.sync();
    guard.stop();

    button.disabled = true;
    await flushObserver();
    expect(button.disabled).toBe(true);
  });
});
