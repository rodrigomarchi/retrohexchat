import { Page, Locator, expect } from "@playwright/test";

// Page Object for the sign-in window at /connect (`Site.Pages.Connect`).
// Mirrors the three steps in the LiveView state machine: :nickname, :register,
// :password (only one is visible at a time).
export class ConnectPage {
  readonly page: Page;
  readonly nicknameInput: Locator;
  readonly connectButton: Locator;
  readonly backButton: Locator;
  // :nickname step error feedback after submitting an invalid nickname.
  readonly nicknameError: Locator;
  // :register step (brand-new nickname)
  readonly registerPasswordInput: Locator;
  readonly registerPasswordConfirmInput: Locator;
  readonly registerButton: Locator;
  readonly registerError: Locator;
  // :password step (already-registered nickname)
  readonly authPasswordInput: Locator;
  readonly authButton: Locator;
  readonly authError: Locator;

  constructor(page: Page) {
    this.page = page;
    this.nicknameInput = page.locator("#nickname");
    this.connectButton = page.getByTestId("connect-btn");
    this.backButton = page.getByTestId("back-btn");
    // The validation error is the only .text-destructive paragraph inside
    // the :nickname step form (phx-submit=connect).
    this.nicknameError = page.locator(
      'form[phx-submit="connect"] p.text-destructive',
    );
    this.registerPasswordInput = page.locator("#reg-password");
    this.registerPasswordConfirmInput = page.locator("#reg-password-confirm");
    this.registerButton = page.getByTestId("register-btn");
    this.registerError = page.locator(
      'form[phx-submit="register"] p.text-destructive',
    );
    this.authPasswordInput = page.locator("#password");
    this.authButton = page.getByTestId("auth-btn");
    this.authError = page.locator(
      'form[phx-submit="authenticate"] p.text-destructive',
    );
  }

  // Click the "Back" button (visible in :register and :password steps).
  async clickBack() {
    await this.backButton.click();
    await expect(this.nicknameInput).toBeVisible();
  }

  // Type into the nickname field WITHOUT submitting.
  async typeNickname(nick: string) {
    await this.nicknameInput.fill(nick);
  }

  // `tips: true` keeps the contextual tips for a spec that is about them;
  // every other spec turns them off.
  async open(locale?: string, options: { tips?: boolean } = {}) {
    // Contextual tips are non-deterministic onboarding UI (the "first_join"
    // tip fires on the #lobby auto-join) that overlays the chat and flakes
    // specs and films. They are a setting of the person's, kept in their
    // session on the server, so they are turned off the way the person does
    // it — see `turnTipsOffInBrowser`.
    if (!options.tips) await this.page.addInitScript(turnTipsOffInBrowser);
    const target = locale ? `/locale/${locale}?return_to=/connect` : "/connect";
    await this.page.goto(target);
    // A remembered terminal opens on its cards instead of the empty field.
    await expect(
      this.page
        .locator('#nickname, [data-testid^="remembered-nick-login-"]')
        .first(),
    ).toBeVisible();
    // The sign-in window starts the chat at once, but a click that lands
    // before the view has joined has no LiveView to reach.
    await this.page.waitForFunction(
      () => document.documentElement.dataset.liveBoot === "ready",
      undefined,
      { timeout: 15_000 },
    );
  }

  async enterNickname(nick: string) {
    await this.nicknameInput.fill(nick);
    await expect(this.connectButton).toBeEnabled();
    await this.connectButton.click();
  }

  async registerWithPassword(password: string) {
    await expect(this.registerPasswordInput).toBeVisible();

    for (let attempt = 0; attempt < 3; attempt++) {
      await this.registerPasswordInput.fill("");
      await this.registerPasswordConfirmInput.fill("");
      await this.registerPasswordInput.fill(password);
      await this.registerPasswordConfirmInput.fill(password);
      await this.page.waitForTimeout(100);

      if (
        (await this.registerPasswordInput.inputValue()) === password &&
        (await this.registerPasswordConfirmInput.inputValue()) === password
      ) {
        break;
      }
    }

    await expect(this.registerPasswordInput).toHaveValue(password);
    await expect(this.registerPasswordConfirmInput).toHaveValue(password);
    await expect(this.registerButton).toBeEnabled();
    await this.registerButton.click();
  }

  async authenticateWithPassword(password: string) {
    await expect(this.authPasswordInput).toBeVisible();
    await this.authPasswordInput.fill(password);
    await expect(this.authButton).toBeEnabled();
    await this.authButton.click();
  }

  // Convenience for tests that reuse a SHARED nick across runs (e.g. the
  // built-in TestAdmin admin nick): tries register flow first, falls back
  // to auth if the nick already exists in the e2e database.
  async signIn(nick: string, password: string) {
    await this.enterNickname(nick);
    const stepInput = this.page.locator("#reg-password, #password").first();
    await expect(stepInput).toBeVisible();

    if ((await stepInput.getAttribute("id")) === "reg-password") {
      await this.registerWithPassword(password);
    } else {
      await this.authenticateWithPassword(password);
    }
  }
}

// Generates a nickname that satisfies the sign-in form's validation:
//   - starts with a letter
//   - 1–16 chars
//   - no spaces
// And is unique enough to avoid collisions across runs without a DB reset.
export function uniqueNickname(prefix = "e2e"): string {
  const rand = Math.random().toString(36).slice(2, 8);
  return `${prefix}${rand}`;
}

/**
 * Runs in the browser before the page's own scripts: whenever the chat says
 * its tips are on, it sends the event "Don't show tips again" sends
 * (`tips_suppressed_changed`), so the session — and, once the nickname is
 * registered, the saved setting — has them off. A tip that already opened
 * before the event arrived (one fired by the chat's very first render) is
 * closed the person's way too: its box ticked, its button pressed.
 *
 * Self-contained, because Playwright serialises it into the page.
 */
function turnTipsOffInBrowser(): void {
  const suppress = JSON.stringify([
    ["push", { event: "tips_suppressed_changed", value: { suppressed: true } }],
  ]);
  const sentFor = new WeakMap<HTMLElement, string>();
  const closed = new WeakSet<HTMLElement>();

  const tipsOn = (host: HTMLElement): boolean => {
    try {
      return JSON.parse(host.dataset.tipsState || "{}").suppressed !== true;
    } catch {
      return true;
    }
  };

  const check = () => {
    const host = document.getElementById("contextual-tips-hook");
    const live = (window as unknown as { liveSocket?: { execJS: Function } })
      .liveSocket;
    const joined = document
      .querySelector("[data-phx-main]")
      ?.classList.contains("phx-connected");
    // Once off, forget the send: signing in starts a new session that draws
    // the tips on again, and that one is turned off in its turn.
    if (host && !tipsOn(host)) sentFor.delete(host);
    if (host && live && joined && tipsOn(host)) {
      // One send until the server answers: the next patch says it landed.
      const state = host.dataset.tipsState ?? "";
      if (sentFor.get(host) !== state) {
        sentFor.set(host, state);
        live.execJS(host, suppress);
      }
    }
    document
      .querySelectorAll<HTMLElement>(".toast-notification[data-tip-id]")
      .forEach((tip) => {
        if (closed.has(tip)) return;
        closed.add(tip);
        const box = tip.querySelector<HTMLInputElement>(
          'input[type="checkbox"]',
        );
        if (box) box.checked = true;
        tip.querySelector("button")?.click();
      });
  };

  new MutationObserver(check).observe(document, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: ["data-tips-state", "class"],
  });
}
