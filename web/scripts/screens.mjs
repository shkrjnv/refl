// Screen inventory for the mobile-first pass (M1).
//
// Captures every screen in web/src/screens at the four review widths, in the
// light and dark schemes, and records what is wrong on each capture:
// horizontal page scroll and clickable elements smaller than 44 x 44 px.
//
// Start the app first (`just dev`), then:
//
//   just screens
//
// The script signs in with a fresh account, so the first-entry and placement
// screens can be captured. Closed registration puts a new account in the
// approval queue; pass an invite (`--invite CODE`, or REFL_INVITE) so the
// fresh account becomes active on sign-in. Without an invite, pass an
// already approved account with `--email` (or REFL_EMAIL); the run then skips
// the first-entry screens. Without either it stops at the approval screen
// with a message.
//
// or run the script directly against another URL:
//
//   pnpm --dir web screens --url http://127.0.0.1:5173
//
// Output goes to web/scripts/screens-output (git-ignored). report.json holds
// one row per capture; report.md is the human-readable summary.

import { existsSync, mkdirSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

import { chromium } from "playwright";

const here = dirname(fileURLToPath(import.meta.url));

const options = {
  url: process.env.REFL_URL ?? "http://127.0.0.1:5173",
  out:
    process.env.REFL_SCREENS_OUT ?? resolve(here, "screens-output"),
  executable: process.env.REFL_CHROMIUM ?? "",
  email: process.env.REFL_EMAIL ?? "",
  invite: process.env.REFL_INVITE ?? "",
  headed: false,
};

/** Playwright's downloaded build is dynamically linked; NixOS needs its own. */
function browserOnPath() {
  for (const directory of (process.env.PATH ?? "").split(":")) {
    if (!directory) {
      continue;
    }
    for (const name of ["chromium", "chromium-browser", "google-chrome"]) {
      const candidate = resolve(directory, name);
      if (existsSync(candidate)) {
        return candidate;
      }
    }
  }
  return "";
}
for (let index = 2; index < process.argv.length; index += 1) {
  const argument = process.argv[index];
  const next = process.argv[index + 1];
  switch (argument) {
    case "--url":
      options.url = next;
      index += 1;
      break;
    case "--out":
      options.out = resolve(process.cwd(), next);
      index += 1;
      break;
    case "--email":
      options.email = next;
      index += 1;
      break;
    case "--invite":
      options.invite = next;
      index += 1;
      break;
    case "--executable":
      options.executable = next;
      index += 1;
      break;
    case "--headed":
      options.headed = true;
      break;
    case "--help":
      console.log(
        [
          "Usage: pnpm --dir web screens [--url URL] [--out DIR] [--invite CODE] [--email ADDRESS] [--executable PATH] [--headed]",
          "",
          "Start `just dev` first. The script signs in with a fresh development",
          "account, captures every screen at 360x740, 390x844, 768x1024 and",
          "1440x900 in the light and dark schemes, and writes report.json.",
          "Pass --invite so a fresh account activates through the invite gate.",
        ].join("\n"),
      );
      process.exit(0);
      break;
    default:
      throw new Error(`unknown argument: ${argument}`);
  }
}
options.url = options.url.replace(/\/$/, "");

const VIEWPORTS = [
  { width: 360, height: 740 },
  { width: 390, height: 844 },
  { width: 768, height: 1024 },
  { width: 1440, height: 900 },
];
const THEMES = [
  { name: "light", label: "Cream Paper" },
  { name: "dark", label: "Deep Umber" },
];

const CLICKABLE_SELECTOR = [
  "button",
  "a[href]",
  "input:not([type='hidden'])",
  "select",
  "textarea",
  "summary",
  "[role='button']",
  "[role='link']",
  "[role='checkbox']",
  "[role='radio']",
  "[role='switch']",
  "[role='tab']",
  "[role='option']",
  "[role='menuitem']",
].join(",");

function stem(screen, viewport, theme) {
  return `${screen}-${viewport.width}x${viewport.height}-${theme.name}`;
}

async function waitForApp(page) {
  await page.waitForSelector(".language-gate, .auth-screen, .studio-shell", {
    timeout: 90_000,
  });
}

async function login(page) {
  if (await page.locator(".studio-shell").count()) {
    return;
  }
  const email = page.locator('input[type="email"]');
  await email.waitFor({ timeout: 60_000 });
  // A fresh address puts the account through the first-entry screens.
  await email.fill(options.email || `screens-${Date.now()}@example.com`);
  await page.getByRole("button", { name: "Send code" }).click();
  const devCode = page.locator(".dev-code");
  await devCode.waitFor({ timeout: 60_000 });
  const code = ((await devCode.innerText()).match(/\d{6}/) ?? [])[0];
  if (!code) {
    throw new Error(`no development code in: ${await devCode.innerText()}`);
  }
  const slots = page.locator(".auth-code-slot");
  await slots.first().waitFor();
  for (let index = 0; index < code.length; index += 1) {
    await slots.nth(index).fill(code[index]);
  }
  await page.getByRole("button", { name: "Sign in" }).click();
  await page.waitForSelector(".studio-shell, .access-screen, .intro-pages", {
    timeout: 90_000,
  });
}

const PALETTE_FOR_THEME = {
  light: "cream-paper",
  dark: "deep-umber",
};

async function setTheme(page, theme) {
  const trigger = page.locator(".theme-menu-trigger").first();
  // An open dialog covers the theme menu; set the palette directly then.
  if (
    !(await page.locator(".ui-modal-backdrop").count()) &&
    (await trigger.count()) &&
    (await trigger.isVisible().catch(() => false))
  ) {
    await trigger.click();
    await page
      .locator(`.theme-menu-option[aria-label="${theme.label}"]`)
      .first()
      .click();
    await page.waitForTimeout(250);
    return;
  }
  // Screens outside the shell (language, intro, entry, placement) have no
  // theme control; apply the same appearance the app itself would apply.
  await page.evaluate(
    ({ name, dark }) => {
      localStorage.setItem("refl.palette", name);
      localStorage.setItem("refl.theme", name);
      document.documentElement.dataset["palette"] = name;
      document.documentElement.dataset["theme"] = dark ? "dark" : "light";
      document.documentElement.style.colorScheme = dark ? "dark" : "light";
    },
    { name: PALETTE_FOR_THEME[theme.name], dark: theme.name === "dark" },
  );
  await page.waitForTimeout(150);
}

/** Captures the four intro pages (reduced motion: their final frames). */
async function captureIntro(page, report) {
  if (!(await page.locator(".intro-pages").count())) {
    return;
  }
  for (let index = 1; index <= 4; index += 1) {
    await page.waitForSelector(`.intro-page[data-page="${index}"]`, {
      timeout: 30_000,
    });
    await page.waitForTimeout(500);
    await capture(page, `intro-${index}`, report);
    await page
      .getByRole("button", { name: index === 4 ? "Start" : "Continue" })
      .click();
  }
  await page.waitForSelector(".intro-pages", { state: "detached", timeout: 30_000 });
  await page.waitForTimeout(500);
}

async function setViewport(page, viewport) {
  await page.setViewportSize({
    width: viewport.width,
    height: viewport.height,
  });
}

async function measure(page) {
  return page.evaluate((selector) => {
    const root = document.documentElement;
    const body = document.body;
    const visible = (element) => {
      if (element.getAttribute("aria-hidden") === "true") {
        return false;
      }
      if (typeof element.checkVisibility === "function") {
        if (
          !element.checkVisibility({
            checkOpacity: true,
            checkVisibilityCSS: true,
          })
        ) {
          return false;
        }
      }
      const style = getComputedStyle(element);
      if (
        style.display === "none" ||
        style.visibility === "hidden" ||
        style.pointerEvents === "none" ||
        Number.parseFloat(style.opacity) === 0
      ) {
        return false;
      }
      const rect = element.getBoundingClientRect();
      return rect.width > 0.5 && rect.height > 0.5;
    };
    const targets = [];
    for (const element of document.querySelectorAll(selector)) {
      if (!visible(element)) {
        continue;
      }
      const rect = element.getBoundingClientRect();
      if (rect.width >= 44 && rect.height >= 44) {
        continue;
      }
      const label =
        element.getAttribute("aria-label") ||
        (element.textContent ?? "").trim().replace(/\s+/g, " ").slice(0, 80);
      targets.push({
        tag: element.tagName.toLowerCase(),
        className:
          typeof element.className === "string"
            ? element.className
            : element.getAttribute("class") ?? "",
        label,
        width: Math.round(rect.width * 10) / 10,
        height: Math.round(rect.height * 10) / 10,
      });
    }
    return {
      horizontalScroll: root.scrollWidth > root.clientWidth,
      scrollWidth: root.scrollWidth,
      clientWidth: root.clientWidth,
      bodyScrollWidth: body ? body.scrollWidth : root.scrollWidth,
      smallTargets: targets,
    };
  }, CLICKABLE_SELECTOR);
}

async function capture(page, screen, report) {
  for (const viewport of VIEWPORTS) {
    await setViewport(page, viewport);
    // Some screens swap controls at 640 px (the sign-in theme menu); let them settle.
    await page.waitForTimeout(300);
    for (const theme of THEMES) {
      await setTheme(page, theme);
      await page.evaluate(async () => {
        window.scrollTo(0, 0);
        if (document.activeElement instanceof HTMLElement) {
          document.activeElement.blur();
        }
        await document.fonts.ready;
      });
      await page.mouse.move(1, 1);
      await page.waitForTimeout(450);
      const metrics = await measure(page);
      const name = stem(screen, viewport, theme);
      const dir = resolve(options.out, "screens");
      mkdirSync(dir, { recursive: true });
      await page.screenshot({
        path: resolve(dir, `${name}.png`),
        animations: "disabled",
        caret: "hide",
      });
      report.push({
        screen,
        viewport: `${viewport.width}x${viewport.height}`,
        width: viewport.width,
        height: viewport.height,
        theme: theme.name,
        screenshot: `screens/${name}.png`,
        horizontalScroll: metrics.horizontalScroll,
        scrollWidth: metrics.scrollWidth,
        clientWidth: metrics.clientWidth,
        bodyScrollWidth: metrics.bodyScrollWidth,
        smallTargets: metrics.smallTargets,
      });
      console.log(
        `${name}: ${
          metrics.smallTargets.length
        } small target(s)${metrics.horizontalScroll ? ", horizontal scroll" : ""}`,
      );
    }
  }
}

async function navigateProfile(page) {
  const learner = page.locator(".learner-profile-button");
  if ((await learner.count()) && (await learner.first().isVisible())) {
    await learner.first().click();
  } else {
    await navigate(page, "Profile", ".profile-screen");
    return;
  }
  await page.waitForSelector(".profile-screen", { timeout: 60_000 });
  await page.waitForTimeout(700);
}

async function navigate(page, label, root) {
  const side = page.locator(".side-nav").getByRole("button", { name: label });
  if ((await side.count()) && (await side.first().isVisible())) {
    await side.first().click();
  } else {
    await page
      .locator(".mobile-nav")
      .getByRole("button", { name: label })
      .first()
      .click();
  }
  if (root) {
    await page.waitForSelector(root, { timeout: 60_000 });
  }
  await page.waitForTimeout(700);
}

/** Opens Library, Notes or the map from Resources; false when it is not offered. */
async function openResource(page, resource, root) {
  await navigate(page, "Resources", ".resources-screen");
  const card = page.locator(`.resources-card[data-resource="${resource}"]`);
  if (!(await card.count())) {
    return false;
  }
  await card.first().click();
  await page.waitForSelector(root, { timeout: 60_000 });
  await page.waitForTimeout(700);
  return true;
}

async function answerCurrentItem(page) {
  const card = page.locator(".item-card").first();
  const input = card.locator(".answer-input");
  if (await input.count()) {
    await input.first().fill("a");
    return;
  }
  const choice = card.locator(".choice-option:not([disabled])").first();
  if (await choice.count()) {
    await choice.click();
    return;
  }
  const token = card.locator(".sentence-token:not([disabled])").first();
  if (await token.count()) {
    await token.click();
    return;
  }
  throw new Error("no answer control in the current item");
}

async function openFeedback(page) {
  for (let step = 0; step < 12; step += 1) {
    if (await page.locator(".feedback-card").count()) {
      return;
    }
    if (await page.locator(".explanation-card").count()) {
      await page.getByRole("button", { name: "Got it" }).click();
      await page.waitForTimeout(500);
      continue;
    }
    if (await page.locator(".item-card").count()) {
      await answerCurrentItem(page);
      await page
        .locator(".lesson-screen")
        .getByRole("button", { name: "Check" })
        .click();
      await page.waitForTimeout(600);
      continue;
    }
    await page.waitForTimeout(350);
  }
  throw new Error("the lesson never reached a feedback card");
}

async function completeLesson(page) {
  for (let step = 0; step < 120; step += 1) {
    if (await page.locator(".summary-screen").count()) {
      return;
    }
    if (await page.locator(".feedback-card").count()) {
      await page.getByRole("button", { name: "Next" }).click();
      await page.waitForTimeout(350);
      continue;
    }
    if (await page.locator(".explanation-card").count()) {
      await page.getByRole("button", { name: "Got it" }).click();
      await page.waitForTimeout(350);
      continue;
    }
    if (await page.locator(".item-card").count()) {
      await answerCurrentItem(page);
      await page
        .locator(".lesson-screen")
        .getByRole("button", { name: "Check" })
        .click();
      await page.waitForTimeout(450);
      continue;
    }
    await page.waitForTimeout(350);
  }
  throw new Error("the lesson never reached the summary");
}

const SAMPLE_BOOK = `The North Wind and the Sun

The North Wind and the Sun were arguing about which of them was the stronger. A traveller came along the road, wrapped in a warm cloak. They agreed that the one who could make the traveller take off his cloak would be called the stronger.

The North Wind blew with all his might, but the more he blew, the more closely the traveller wrapped himself. Then the Sun shone gently, and the traveller soon took off his cloak.

Gentle persuasion is stronger than force.`;

async function ensureBook(page) {
  await openResource(page, "library", ".library-screen");
  if (await page.getByRole("button", { name: "Open book" }).count()) {
    return;
  }
  const samplePath = resolve(options.out, "sample-book.txt");
  mkdirSync(options.out, { recursive: true });
  writeFileSync(samplePath, SAMPLE_BOOK);
  await page.getByRole("button", { name: "Upload book" }).click();
  const dialog = page.getByRole("dialog", { name: "Upload a book" });
  await dialog.waitFor({ timeout: 30_000 });
  await dialog.locator('input[type="file"]').first().setInputFiles(samplePath);
  await dialog.getByRole("button", { name: "Add to shelf" }).click();
  await dialog.waitFor({ state: "hidden", timeout: 60_000 });
  await page.getByRole("button", { name: "Open book" }).first().waitFor({
    timeout: 30_000,
  });
  await page.waitForTimeout(600);
}

async function openReader(page) {
  await ensureBook(page);
  const open = page.getByRole("button", { name: "Open book" }).first();
  await open.click();
  await page.waitForSelector(".reader-full", { timeout: 30_000 });
  await page.waitForTimeout(900);
}

async function closeReader(page) {
  await page.locator(".reader-back").first().click();
  await page.waitForSelector(".library-screen", { timeout: 30_000 });
  await page.waitForTimeout(500);
}

async function main() {
  let reachable = false;
  try {
    const probe = await fetch(options.url, { method: "GET" });
    reachable = probe.ok;
  } catch {
    reachable = false;
  }
  if (!reachable) {
    throw new Error(
      `${options.url} is not reachable. Start \`just dev\` first, or pass --url.`,
    );
  }

  const resolved = chromium.executablePath();
  const executablePath =
    options.executable ||
    browserOnPath() ||
    (existsSync(resolved) ? resolved : undefined);
  // A development shell exports LD_LIBRARY_PATH for its own packages; the
  // browser must use its own closure instead.
  const env = { ...process.env };
  delete env.LD_LIBRARY_PATH;
  const browser = await chromium.launch({
    headless: !options.headed,
    executablePath,
    env,
    args: ["--js-flags=--wasm-compact-imports"],
  });
  const context = await browser.newContext({
    viewport: { width: 360, height: 740 },
    reducedMotion: "reduce",
    locale: "en-US",
  });
  // No stored locale: the run starts on the language screen and picks English.
  await context.addInitScript(() => {
    localStorage.setItem("refl.palette", "cream-paper");
    localStorage.setItem("refl.theme", "cream-paper");
    localStorage.setItem("refl.skin", "living-studio");
    for (const section of ["vocabulary", "library", "graph", "notes"]) {
      localStorage.setItem(`refl.tip.${section}`, "seen");
    }
  });
  // The Telegram widget and its iframe are third-party; block them so the
  // auth capture is deterministic.
  await context.route(/https:\/\/[^/]*telegram\.org\//, (route) =>
    route.abort(),
  );
  const page = await context.newPage();
  const report = [];

  try {
    const target = new URL(options.url);
    if (options.invite) {
      target.searchParams.set("invite", options.invite);
    }
    await page.goto(target.toString(), { waitUntil: "domcontentloaded" });
    await waitForApp(page);
    await page.waitForTimeout(800);

    // Language, sign-in, the intro, first entry and placement all happen
    // before the shell.
    if (await page.locator(".language-gate").count()) {
      await capture(page, "language", report);
      await page.getByRole("button", { name: /English/ }).click();
      await page.waitForSelector(".auth-screen", { timeout: 30_000 });
      await page.waitForTimeout(500);
    }
    await capture(page, "sign-in", report);
    await login(page);
    await page.waitForTimeout(500);
    await captureIntro(page, report);
    const beforeShell = await page.locator(".studio-shell").count();
    if (!beforeShell) {
      await page.waitForSelector(".access-screen", { timeout: 90_000 });
      const body = await page.locator("body").innerText();
      if (body.includes("Waiting for approval")) {
        throw new Error(
          "the development account is waiting for approval; pass --invite CODE (or REFL_INVITE) so a fresh account activates on sign-in",
        );
      }
      await page.waitForTimeout(700);
      await capture(page, "entry", report);

      const check = page.getByRole("button", { name: "Check my level" });
      if ((await check.count()) && (await check.isEnabled())) {
        await check.click();
        await page.waitForSelector(".lesson-screen", { timeout: 90_000 });
        await page.waitForTimeout(900);
        await capture(page, "placement", report);
        await page.getByRole("button", { name: "Leave the check" }).click();
        await page.waitForSelector(".access-screen", { timeout: 30_000 });
        await page.waitForTimeout(500);
      }

      await page
        .getByRole("button", { name: "Start from the beginning" })
        .click();
      await page.waitForSelector(".today-screen", { timeout: 90_000 });
      await page.waitForTimeout(900);
    }

    await navigate(page, "Today", ".today-screen");
    await capture(page, "today", report);

    // Lesson task and feedback share one live session. With no live topic
    // (every text waiting for review) there is no session to capture.
    await page.getByRole("button", { name: "10 min" }).click();
    await page.getByRole("button", { name: "Start session" }).click();
    const started = await page
      .waitForSelector(".lesson-screen", { timeout: 15_000 })
      .then(
        () => true,
        () => false,
      );
    if (started) {
      await page.waitForTimeout(900);
      await capture(page, "lesson-task", report);
      await openFeedback(page);
      await page.waitForTimeout(500);
      await capture(page, "lesson-feedback", report);
      await completeLesson(page);
      await page.waitForTimeout(700);
      await capture(page, "summary", report);
      await page.getByRole("button", { name: "Back to today" }).click();
      await page.waitForSelector(".today-screen", { timeout: 30_000 });
      await page.waitForTimeout(700);
    } else {
      console.warn("No session started (no live topic?): lesson, feedback and summary skipped.");
    }

    await navigate(page, "Vocabulary", ".vocab-screen");
    await capture(page, "vocabulary", report);
    await page.locator(".vocab-card-toggle").first().click();
    await page.waitForTimeout(300);
    await capture(page, "vocabulary-card", report);
    await page.getByRole("button", { name: "Import and export" }).click();
    await page.getByRole("dialog", { name: "Import and export" }).waitFor();
    await page.waitForTimeout(300);
    await capture(page, "vocabulary-import", report);
    await page.keyboard.press("Escape");
    await page.waitForTimeout(300);

    await navigate(page, "Resources", ".resources-screen");
    await capture(page, "resources", report);

    await openResource(page, "library", ".library-screen");
    await capture(page, "library", report);

    await openReader(page);
    await capture(page, "reader", report);
    await closeReader(page);

    // The map is offered from level A2; a fresh account usually has no card.
    if (await openResource(page, "graph", ".graph-screen")) {
      await capture(page, "graph", report);
    }

    await openResource(page, "notes", ".notes-workspace");
    await capture(page, "notes", report);

    await navigate(page, "Progress", ".progress-screen");
    await capture(page, "progress", report);

    await navigateProfile(page);
    await capture(page, "profile", report);
    await page.getByRole("button", { name: "Settings" }).first().click();
    await page.waitForSelector(".settings-screen", { timeout: 30_000 });
    await page.waitForTimeout(700);
    await capture(page, "settings", report);

    mkdirSync(options.out, { recursive: true });
    writeFileSync(
      resolve(options.out, "report.json"),
      `${JSON.stringify(report, null, 2)}\n`,
    );
    const phone = report.filter((row) => row.width === 360);
    const lines = [
      "# Screen review",
      "",
      `Captures: ${report.length}. Widths: ${VIEWPORTS.map(
        (viewport) => `${viewport.width}x${viewport.height}`,
      ).join(", ")}. Themes: light, dark.`,
      "",
      "## Problems at 360 px",
      "",
      "| Screen | Theme | Horizontal scroll | Small targets |",
      "| --- | --- | --- | --- |",
      ...phone.map(
        (row) =>
          `| ${row.screen} | ${row.theme} | ${
            row.horizontalScroll ? `yes (${row.scrollWidth} > ${row.clientWidth})` : "no"
          } | ${row.smallTargets.length === 0 ? "—" : row.smallTargets.length} |`,
      ),
      "",
      "## Every capture",
      "",
      "| Screen | Viewport | Theme | Horizontal scroll | Small targets |",
      "| --- | --- | --- | --- | --- |",
      ...report.map(
        (row) =>
          `| ${row.screen} | ${row.viewport} | ${row.theme} | ${
            row.horizontalScroll ? "yes" : "no"
          } | ${row.smallTargets.length} |`,
      ),
    ];
    writeFileSync(resolve(options.out, "report.md"), `${lines.join("\n")}\n`);
    console.log(`\nWrote ${options.out}/report.json`);
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});
