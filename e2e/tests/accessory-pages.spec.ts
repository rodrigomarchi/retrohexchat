/**
 * @section PW - Public Pages, Landing, And Showcase
 * @flow PW40 [done] /paint, /ascii-art, /radio, /dos, /reactos, /kolibrios, /riscos, /atarist, /dsl and /pdp11 show the program in real pictures, with its own title and share card
 * @flow PW42 [done] /dos, /reactos, /kolibrios, /riscos, /atarist, /dsl and /pdp11 fit a phone: the heading, Open button and pictures in view, with no sideways scroll
 * @flow PW41 [done] A visitor's Open Hex Paint asks for an account; a member's opens Hex Paint on the desktop
 * @flow PW46 [done] /paint, /ascii-art and /radio are one window in front of the chat, the program's sheet: what it is, what else it does and its help, a tab each, on a desktop and a phone, with no sideways scroll
 * @flow PW43 [done] A PC's page (/dos, /reactos, /kolibrios, /riscos, /atarist, /dsl, /pdp11) is one window in front of the chat, the PC's own: its tabs and program sheets for anyone, a category's picture at the top of its tab, the PC's help topics in First steps; a visitor's Open the PC opens the sign-in window in the same tab, naming the PC; a member's opens the PC in a tab of its own
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";

async function connected(page: Page) {
  await page.waitForFunction(
    () =>
      !!document
        .querySelector("[data-phx-main]")
        ?.classList.contains("phx-connected"),
  );
}

for (const page of [
  { path: "/paint", heading: "paint-heading", card: "/images/tools/og/paint" },
  {
    path: "/ascii-art",
    heading: "ascii-art-heading",
    card: "/images/tools/og/ascii_art",
  },
  { path: "/radio", heading: "radio-heading", card: "/images/tools/og/radio" },
  { path: "/dos", heading: "dos-heading", card: "/images/tools/og/dos" },
  {
    path: "/reactos",
    heading: "reactos-heading",
    card: "/images/tools/og/reactos",
  },
  {
    path: "/kolibrios",
    heading: "kolibrios-heading",
    card: "/images/tools/og/kolibrios",
  },
  {
    path: "/riscos",
    heading: "riscos-heading",
    card: "/images/tools/og/riscos",
  },
  {
    path: "/atarist",
    heading: "atarist-heading",
    card: "/images/tools/og/atarist",
  },
  {
    path: "/dsl",
    heading: "dsl-heading",
    card: "/images/tools/og/dsl",
  },
  {
    path: "/pdp11",
    heading: "pdp11-heading",
    card: "/images/tools/og/pdp11",
  },
]) {
  test(`${page.path} shows the program in real pictures, with its own card (PW40)`, async ({
    page: tab,
  }) => {
    await tab.goto(page.path);
    await expect(tab.locator(`#${page.heading}`)).toBeVisible();
    const pictures = tab.locator("img[src*='/images/tools/']");
    await expect(pictures.first()).toBeVisible();
    expect(
      await pictures
        .first()
        .evaluate((img: HTMLImageElement) => img.naturalWidth),
    ).toBeGreaterThan(0);
    await expect(tab.locator("meta[property='og:image']")).toHaveAttribute(
      "content",
      new RegExp(page.card),
    );
    await shot(tab, `${page.path} page`);
  });
}

test("a visitor's Open asks for an account, a member's opens Hex Paint (PW41)", async ({
  browser,
}) => {
  const visitorCtx = await browser.newContext();
  const visitor = await visitorCtx.newPage();
  const member = await newSignedInUser(browser, "pgpt");

  try {
    await visitor.goto("/paint");
    await connected(visitor);
    await visitor.getByTestId("paint-open").click();
    await expect(visitor.getByTestId("document-window-connect")).toContainText(
      "Hex Paint",
    );
    await shot(visitor, "visitor asked to register");

    await member.page.goto("/paint");
    await connected(member.page);
    await member.page.getByTestId("paint-open").click();
    await expect(member.page.getByTestId("paint-window")).toBeVisible();
    await expect(member.page.getByTestId("hex-paint-canvas")).toBeVisible();
    await shot(member.page, "member in hex paint");
  } finally {
    await visitorCtx.close();
    await closeUsers([member]);
  }
});

// A PC's page is the PC's own window: the category whose tab opens on a
// picture, and the name the sign-in window gives the PC.
const pcPages = [
  { key: "dos", category: "puzzles", named: "DOS Prompt" },
  { key: "reactos", category: "games", named: "ReactOS" },
  { key: "kolibrios", category: "games", named: "KolibriOS" },
  { key: "riscos", category: "games", named: "RISC OS" },
  { key: "atarist", category: "games", named: "Atari ST" },
  { key: "dsl", category: "games", named: "Damn Small Linux" },
  { key: "pdp11", category: "games", named: "PDP-11" },
];

for (const { key: pc } of pcPages) {
  test(`/${pc} fits a phone (PW42)`, async ({ browser }) => {
    const ctx = await browser.newContext({
      viewport: { width: 390, height: 844 },
      isMobile: true,
      hasTouch: true,
    });
    const tab = await ctx.newPage();
    try {
      await tab.goto(`/${pc}`);
      await connected(tab);
      await expect(tab.locator(`#${pc}-heading`)).toBeVisible();
      // The page is the PC's own window, whose button opens the PC.
      await expect(tab.getByTestId(`${pc}-open-pc`)).toBeInViewport();
      expect(
        await tab.evaluate(
          () => document.documentElement.scrollWidth <= window.innerWidth,
        ),
      ).toBe(true);
      await shot(tab, `/${pc} on a phone`);
    } finally {
      await ctx.close();
    }
  });
}

for (const pc of pcPages) {
  test(`/${pc.key} is the PC's own window in front of the chat (PW43)`, async ({
    browser,
  }) => {
    const visitorCtx = await browser.newContext();
    const visitor = await visitorCtx.newPage();
    const member = await newSignedInUser(browser, `pg${pc.key.slice(0, 4)}`);

    try {
      await visitor.goto(`/${pc.key}`);
      await connected(visitor);
      const sheet = visitor.getByTestId(`site-window-${pc.key}`);
      await expect(sheet).toBeVisible();
      await expect(visitor.locator("[data-window-group]")).toHaveCount(1);
      await expect(sheet.locator(`#${pc.key}-heading`)).toBeVisible();
      await shot(visitor, `visitor on /${pc.key}`);

      await sheet.getByTestId(`${pc.key}-tab-first-steps`).click();
      await expect(sheet.getByTestId("pc-help").locator("a")).toHaveCount(3);
      await shot(sheet, "first steps end on the PC's help");

      await sheet.getByTestId(`${pc.key}-tab-${pc.category}`).click();
      await expect(
        sheet.getByTestId(`${pc.key}-feature-${pc.category}`),
      ).toBeVisible();
      await shot(sheet, `${pc.category} tab opens on its picture`);

      await sheet
        .getByTestId(`${pc.key}-category-${pc.category}`)
        .locator(`[data-testid^='${pc.key}-card-']`)
        .first()
        .click();
      // The sheet opens at its top, its way back in view, wherever the cards were scrolled to.
      await expect(sheet.getByTestId(`${pc.key}-back`)).toBeInViewport({
        ratio: 1,
      });
      await shot(sheet, "a program's sheet");

      const tabs = visitorCtx.pages().length;
      await sheet.getByTestId(`${pc.key}-open-pc`).first().click();
      await expect(
        visitor.getByTestId("document-window-connect"),
      ).toContainText(pc.named);
      expect(visitorCtx.pages().length).toBe(tabs);
      await shot(visitor, `visitor asked to register for ${pc.named}`);

      await member.page.goto(`/${pc.key}`);
      await connected(member.page);
      const open = member.page
        .getByTestId(`site-window-${pc.key}`)
        .getByTestId(`${pc.key}-open-pc`);
      await expect(open).toHaveAttribute("href", `/play/${pc.key}`);
      await expect(open).toHaveAttribute("target", "_blank");
      await shot(member.page, `member on /${pc.key}`);
    } finally {
      await visitorCtx.close();
      await closeUsers([member]);
    }
  });
}

for (const program of ["paint", "ascii-art", "radio"]) {
  test(`/${program} is the program's sheet in front of the chat (PW46)`, async ({
    page,
  }) => {
    for (const size of [
      { width: 1280, height: 720 },
      { width: 390, height: 844 },
    ]) {
      await page.setViewportSize(size);
      const label = size.width < 600 ? "phone" : "desktop";
      await page.goto(`/${program}`);
      await connected(page);
      await expect(page.locator("[data-window-group]")).toHaveCount(1);
      const sheet = page.getByTestId(`${program}-sheet`);
      await expect(sheet.locator(`#${program}-heading`)).toBeVisible();
      await expect(page.getByTestId(`${program}-open`)).toBeInViewport();
      expect(
        await page.evaluate(
          () => document.documentElement.scrollWidth <= window.innerWidth,
        ),
      ).toBe(true);
      await shot(page, `/${program} ${label}`);
      await sheet.getByTestId(`${program}-tab-help`).click();
      await expect(sheet.getByTestId("pc-help")).toBeVisible();
      await shot(page, `/${program} help ${label}`);
    }
  });
}
