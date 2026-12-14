/**
 * @section PW - Public Pages, Landing, And Showcase
 * @flow PW47 [done] /install explains running your own server: one window with a tab per part (why, requirements with the stack diagram, the four steps with their diagram and commands, settings, updates and backups, other ways to run it, troubleshooting), every tab readable on a computer and on a phone with no sideways scroll
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, test } from "@playwright/test";
import { shot } from "../helpers/screenshots";
import { openSiteTab } from "../helpers/siteWindows";

const TABS = [
  "why",
  "requirements",
  "steps",
  "settings",
  "upkeep",
  "other-ways",
  "troubleshooting",
];

for (const [label, size] of [
  ["desktop", { width: 1366, height: 900 }],
  ["phone", { width: 390, height: 844 }],
] as const) {
  test(`/install walks through running your own server on a ${label} (PW47)`, async ({
    page,
  }) => {
    await page.setViewportSize(size);
    await page.goto("/install");

    const pageWindow = page.getByTestId("site-window-page");
    await expect(pageWindow).toBeInViewport();
    await expect(pageWindow.locator("h1")).toHaveText(
      "Run Retro Hex Chat on your own server",
    );
    await shot(page, `install ${label} intro`);

    for (const tab of TABS) {
      const panel = await openSiteTab(page, tab);
      await expect(panel).toBeVisible();
      expect(
        await page.evaluate(
          () => document.documentElement.scrollWidth <= window.innerWidth,
        ),
      ).toBe(true);
      await shot(page, `install ${label} ${tab}`);
    }

    // The diagrams and the picture of the result are drawn, not missing.
    await openSiteTab(page, "requirements");
    await expect(
      page
        .getByTestId("site-tab-panel-requirements")
        .locator("svg[role=img]")
        .first(),
    ).toBeVisible();
    await openSiteTab(page, "steps");
    const steps = page.getByTestId("site-tab-panel-steps");
    await expect(steps.locator("svg[role=img]").first()).toBeVisible();
    await expect(steps.locator("pre")).toHaveCount(4);
    await openSiteTab(page, "why");
    await expect(
      page.getByTestId("site-tab-panel-why").locator("img"),
    ).toHaveJSProperty("complete", true);
  });
}

// The diagrams' words are translated: in the longest languages they must
// still fit the boxes they label.
for (const locale of [
  "pt-BR",
  "pt-PT",
  "es",
  "fr",
  "de",
  "it",
  "nl",
  "pl",
  "ru",
  "id",
  "ja",
  "zh-Hans",
  "zh-Hant",
]) {
  test(`/install's diagrams fit their words in ${locale} (PW47)`, async ({
    page,
  }) => {
    await page.setViewportSize({ width: 1366, height: 900 });
    await page.goto(`/${locale}/install`);

    for (const tab of ["requirements", "steps"]) {
      const panel = await openSiteTab(page, tab);
      const svg = panel.locator("svg[role=img]").first();
      await expect(svg).toBeVisible();

      const overflowing = await svg.evaluate((root) => {
        const width = (root as SVGSVGElement).viewBox.baseVal.width;
        return [...root.querySelectorAll("text")]
          .map((t) => ({ text: t.textContent?.trim(), box: t.getBBox() }))
          .filter(({ box }) => box.x < 0 || box.x + box.width > width)
          .map(({ text }) => text)
          .concat(
            // A label inside a box of its own names the room it has.
            [...root.querySelectorAll("text[data-fits]")]
              .filter(
                (t) =>
                  (t as SVGTextElement).getBBox().width >
                  Number(t.getAttribute("data-fits")),
              )
              .map((t) => t.textContent?.trim()),
          );
      });
      expect(overflowing).toEqual([]);
      await shot(page, `install ${locale} ${tab}`);
    }
  });
}
