import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

import { chromium } from "playwright";

const here = dirname(fileURLToPath(import.meta.url));
const web = resolve(here, "..");
const projectRoot = resolve(web, "..");

const options = {
  url: process.env.REFL_URL ?? "http://127.0.0.1:5173",
  email: process.env.REFL_EMAIL ?? "test@example.com",
  out: process.env.REFL_VISUAL_OUT ?? resolve(here, "visual-output"),
  beforeCss: "",
  beforeEmptyCardClass: "",
  executable: process.env.REFL_CHROMIUM ?? "",
  headed: false,
};
for (let index = 2; index < process.argv.length; index += 1) {
  const argument = process.argv[index];
  const next = process.argv[index + 1];
  switch (argument) {
    case "--url":
      options.url = next;
      index += 1;
      break;
    case "--email":
      options.email = next;
      index += 1;
      break;
    case "--out":
      options.out = resolve(process.cwd(), next);
      index += 1;
      break;
    case "--before-css":
      options.beforeCss = resolve(process.cwd(), next);
      index += 1;
      break;
    case "--before-empty-card-class":
      options.beforeEmptyCardClass = next;
      index += 1;
      break;
    case "--executable":
      options.executable = next;
      index += 1;
      break;
    case "--headed":
      options.headed = true;
      break;
    default:
      throw new Error(`unknown argument: ${argument}`);
  }
}
options.url = options.url.replace(/\/$/, "");

const VIEWPORTS = [
  { width: 360, height: 800, label: "360x800" },
  { width: 1440, height: 900, label: "1440x900" },
];
const THEMES = [
  { name: "light", label: "Cream Paper" },
  { name: "dark", label: "Deep Umber" },
];
const SCREENS = [
  ["auth", ".auth-screen"],
  ["today", ".today-screen"],
  ["vocabulary", ".vocab-screen"],
  ["library", ".library-screen"],
  ["notes", ".notes-workspace"],
  ["graph", ".graph-screen"],
  ["progress", ".progress-screen"],
  ["profile", ".profile-screen"],
  ["settings", ".settings-screen"],
  ["lesson", ".lesson-screen"],
  ["summary", ".summary-screen"],
];

function readFixture() {
  if (!options.beforeCss) {
    throw new Error("pass --before-css <path> with the reference stylesheet");
  }
  try {
    return readFileSync(options.beforeCss, "utf8");
  } catch (error) {
    throw new Error(
      `cannot read --before-css ${options.beforeCss}: ${error.message}`,
    );
  }
}

async function waitForApp(page) {
  await page.waitForSelector(".auth-screen, .studio-shell", {
    timeout: 60_000,
  });
}

async function login(page) {
  if (await page.locator(".studio-shell").count()) {
    return;
  }
  const email = page.locator('input[type="email"]');
  await email.waitFor({ timeout: 30_000 });
  await email.fill(options.email);
  await page.getByRole("button", { name: "Send code" }).click();
  const devCode = page.locator(".dev-code");
  await devCode.waitFor({ timeout: 30_000 });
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
  await page.waitForSelector(".studio-shell, .access-screen", {
    timeout: 60_000,
  });
  const start = page.getByRole("button", { name: "Start from the beginning" });
  if (await start.count()) {
    await start.click();
  }
  await page.waitForSelector(".today-screen", { timeout: 60_000 });
  await page.waitForTimeout(1_200);
}

async function setTheme(page, theme) {
  const trigger = page.locator(".theme-menu-trigger").first();
  await trigger.click();
  await page
    .locator(`.theme-menu-option[aria-label="${theme}"]`)
    .first()
    .click();
  await page.waitForTimeout(250);
}

async function installBaseline(page, css) {
  await page.evaluate((source) => {
    const style = document.createElement("style");
    style.id = "refl-baseline-app-css";
    style.textContent = source;
    style.disabled = true;
    document.head.append(style);
  }, css);
}

async function useBaseline(page, baseline) {
  await page.evaluate(
    ({ enabled, legacyClass }) => {
      const app = document.querySelector(
        'style[data-vite-dev-id$="/app.css"]',
      );
      const reference = document.getElementById("refl-baseline-app-css");
      if (!app || !reference) {
        throw new Error("cannot find the app.css or baseline style tag");
      }
      app.disabled = enabled;
      reference.disabled = !enabled;
      if (legacyClass) {
        for (const element of document.querySelectorAll(".empty-card")) {
          element.classList.toggle(legacyClass, enabled);
        }
      }
    },
    { enabled: baseline, legacyClass: options.beforeEmptyCardClass },
  );
}

async function compare(page, before, after) {
  return page.evaluate(
    async ({ beforeBase64, afterBase64 }) => {
      const load = (source) =>
        new Promise((resolveImage, rejectImage) => {
          const image = new Image();
          image.onload = () => resolveImage(image);
          image.onerror = () => rejectImage(new Error("image decode failed"));
          image.src = `data:image/png;base64,${source}`;
        });
      const [left, right] = await Promise.all([
        load(beforeBase64),
        load(afterBase64),
      ]);
      if (left.width !== right.width || left.height !== right.height) {
        return {
          diff: -1,
          width: left.width,
          height: left.height,
          message: "image sizes differ",
        };
      }
      const canvas = document.createElement("canvas");
      canvas.width = left.width;
      canvas.height = left.height;
      const context = canvas.getContext("2d", { willReadFrequently: true });
      if (!context) {
        throw new Error("canvas 2d is unavailable");
      }
      context.drawImage(left, 0, 0);
      const leftData = context.getImageData(
        0,
        0,
        left.width,
        left.height,
      ).data;
      context.clearRect(0, 0, left.width, left.height);
      context.drawImage(right, 0, 0);
      const rightData = context.getImageData(
        0,
        0,
        right.width,
        right.height,
      ).data;
      let diff = 0;
      let first = null;
      for (let offset = 0; offset < leftData.length; offset += 4) {
        if (
          leftData[offset] !== rightData[offset] ||
          leftData[offset + 1] !== rightData[offset + 1] ||
          leftData[offset + 2] !== rightData[offset + 2] ||
          leftData[offset + 3] !== rightData[offset + 3]
        ) {
          diff += 1;
          if (!first) {
            const pixel = offset / 4;
            first = {
              x: pixel % left.width,
              y: Math.floor(pixel / left.width),
            };
          }
        }
      }
      return { diff, width: left.width, height: left.height, first };
    },
    {
      beforeBase64: before.toString("base64"),
      afterBase64: after.toString("base64"),
    },
  );
}

async function capturePair(page, screen, viewport, theme, report) {
  await page.setViewportSize({
    width: viewport.width,
    height: viewport.height,
  });
  await setTheme(page, theme.label);
  await page.evaluate(async () => {
    window.scrollTo(0, 0);
    if (document.activeElement instanceof HTMLElement) {
      document.activeElement.blur();
    }
    await document.fonts.ready;
  });
  await page.mouse.move(1, 1);
  await page.waitForTimeout(180);

  const screenshotOptions = { animations: "disabled", caret: "hide" };
  await useBaseline(page, false);
  await page.waitForTimeout(60);
  const after = await page.screenshot(screenshotOptions);
  await useBaseline(page, true);
  await page.waitForTimeout(60);
  const before = await page.screenshot(screenshotOptions);
  await useBaseline(page, false);

  const difference = await compare(page, before, after);
  const stem = `${screen}-${viewport.label}-${theme.name}`;
  const beforeDir = resolve(options.out, "before");
  const afterDir = resolve(options.out, "after");
  mkdirSync(beforeDir, { recursive: true });
  mkdirSync(afterDir, { recursive: true });
  writeFileSync(resolve(beforeDir, `${stem}.png`), before);
  writeFileSync(resolve(afterDir, `${stem}.png`), after);
  report.push({
    screen,
    width: viewport.label,
    theme: theme.name,
    diff: difference.diff,
    first: difference.first ?? null,
  });
  const status = difference.diff === 0 ? "0" : `${difference.diff}`;
  console.log(`${stem}: ${status} differing pixels`);
}

async function captureScreen(page, screen, report) {
  for (const viewport of VIEWPORTS) {
    for (const theme of THEMES) {
      await capturePair(page, screen, viewport, theme, report);
    }
  }
}

async function navigate(page, label, root) {
  const side = page.locator(".side-nav").getByRole("button", { name: label });
  if ((await side.count()) && (await side.first().isVisible())) {
    await side.first().click();
  } else {
    const direct = page
      .locator(".mobile-nav")
      .getByRole("button", { name: label });
    if ((await direct.count()) && (await direct.first().isVisible())) {
      await direct.first().click();
    } else {
      await page
        .locator(".mobile-nav")
        .getByRole("button", { name: "More" })
        .click();
      await page
        .getByRole("navigation", { name: "More sections" })
        .getByRole("button", { name: label })
        .click();
    }
  }
  if (root) {
    await page.waitForSelector(root, { timeout: 30_000 });
  }
  await page.waitForTimeout(700);
}

async function navigateProfile(page) {
  const learner = page.locator(".learner-profile-button");
  if ((await learner.count()) && (await learner.first().isVisible())) {
    await learner.first().click();
  } else {
    await navigate(page, "Profile", ".profile-screen");
    return;
  }
  await page.waitForSelector(".profile-screen", { timeout: 30_000 });
  await page.waitForTimeout(700);
}

async function completeLesson(page) {
  for (let step = 0; step < 80; step += 1) {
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
      const input = page.locator(".item-card .answer-input");
      if (await input.count()) {
        await input.first().fill("a");
      } else {
        const choice = page
          .locator(".item-card .choice-option:not([disabled])")
          .first();
        if (await choice.count()) {
          await choice.click();
        } else {
          const token = page
            .locator(".item-card .sentence-token:not([disabled])")
            .first();
          if (await token.count()) {
            await token.click();
          }
        }
      }
      await page
        .locator(".lesson-screen")
        .getByRole("button", { name: "Check" })
        .click();
      await page.waitForTimeout(450);
      continue;
    }
    await page.waitForTimeout(350);
  }
  throw new Error("lesson did not reach the summary");
}

async function main() {
  const css = readFixture();
  const browser = await chromium.launch({
    headless: !options.headed,
    executablePath: options.executable || undefined,
    args: ["--js-flags=--wasm-compact-imports"],
  });
  const context = await browser.newContext({
    viewport: { width: 360, height: 800 },
    reducedMotion: "reduce",
    locale: "en-US",
  });
  await context.addInitScript(() => {
    localStorage.setItem("refl.locale", "en");
    localStorage.setItem("refl.palette", "cream-paper");
    localStorage.setItem("refl.theme", "cream-paper");
    localStorage.setItem("refl.skin", "living-studio");
    localStorage.setItem(
      "refl.tour",
      JSON.stringify({ completed: true, events: [] }),
    );
    for (const section of ["vocabulary", "library", "graph", "notes"]) {
      localStorage.setItem(`refl.tip.${section}`, "seen");
    }
  });
  // The Telegram widget and its iframe are third-party and arrive after the
  // form; block them so the auth state is deterministic for both captures.
  await context.route(/https:\/\/[^/]*telegram\.org\//, (route) =>
    route.abort(),
  );
  const page = await context.newPage();
  const report = [];

  try {
    await page.goto(options.url, { waitUntil: "domcontentloaded" });
    await waitForApp(page);
    await page.waitForTimeout(600);
    await installBaseline(page, css);

    await captureScreen(page, "auth", report);
    await login(page);

    await page.setViewportSize({ width: 1440, height: 900 });
    for (const [screen, root] of SCREENS.slice(1, 7)) {
      await navigate(page, screen[0].toUpperCase() + screen.slice(1), root);
      await captureScreen(page, screen, report);
      if (screen === "library") {
        if ((await page.locator(".book-card").count()) !== 0) {
          throw new Error("library-empty state expects an empty book shelf");
        }
        if ((await page.locator(".empty-card").count()) === 0) {
          throw new Error("library-empty state has no empty-card");
        }
        await captureScreen(page, "library-empty", report);
      }
      if (screen === "graph") {
        await page.locator(".graph-node").first().click();
        await page.waitForSelector(".graph-drawer", { timeout: 30_000 });
        await page.waitForTimeout(600);
        await captureScreen(page, "graph-selected", report);
        await page.keyboard.press("Escape");
        await page.waitForTimeout(300);
      }
    }

    // Profile, then its embedded Settings panel.
    await navigateProfile(page);
    await captureScreen(page, "profile", report);
    await page.getByRole("button", { name: "Settings" }).first().click();
    await page.waitForSelector(".settings-screen", { timeout: 30_000 });
    await page.waitForTimeout(700);
    await captureScreen(page, "settings", report);

    // Lesson and summary share one live session.
    await navigate(page, "Today", ".today-screen");
    await page.getByRole("button", { name: "10 min" }).click();
    await page.getByRole("button", { name: "Start session" }).click();
    await page.waitForSelector(".lesson-screen", { timeout: 60_000 });
    await page.waitForTimeout(900);
    await captureScreen(page, "lesson", report);
    await completeLesson(page);
    await page.waitForTimeout(700);
    await captureScreen(page, "summary", report);

    const failures = report.filter((row) => row.diff !== 0);
    const table = [
      "| Screen | Width | Theme | Differing pixels |",
      "| --- | --- | --- | --- |",
      ...report.map(
        (row) =>
          `| ${row.screen} | ${row.width} | ${row.theme} | ${row.diff === 0 ? "0" : `${row.diff}${row.first ? ` (${row.first.x},${row.first.y})` : ""}`} |`,
      ),
      "",
      `Total states: ${report.length}. Total differing pixels: ${report.reduce(
        (sum, row) => sum + Math.max(0, row.diff),
        0,
      )}.`,
    ].join("\n");
    writeFileSync(resolve(options.out, "report.md"), `${table}\n`);
    console.log(table);
    if (failures.length > 0) {
      throw new Error(`${failures.length} state(s) differ`);
    }
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});
