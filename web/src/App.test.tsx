// @vitest-environment jsdom

import "fake-indexeddb/auto";

import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { App } from "./App";
import { LearnerStorage } from "./db/storage";
import { I18nProvider } from "./i18n";
import { completeTour } from "./prototype/onboarding";
import { testContent } from "./screens/testContent";
import { storeSessionOwner } from "./sync/session";

vi.mock("./worker/client", async (importActual) => {
  const actual = await importActual<typeof import("./worker/client")>();
  return {
    ...actual,
    // jsdom has no Worker. Nothing here folds: the log stays empty, and
    // the sync only asks whether the snapshot is stale.
    CoreWorkerClient: class {
      readonly updates = new actual.SessionUpdateGate();
      coreInfo = async () => ({ core_version: "1.0.0", fold_version: "f" });
      kcMeasures = async () => ({ kcs: {} });
      foldState = async () => ({ stale: false });
      terminate = () => undefined;
    },
  };
});
vi.mock("./prototype/load", async (importActual) => ({
  ...(await importActual<typeof import("./prototype/load")>()),
  loadPrototypeContent: async () => ({
    content: testContent(),
    updateReady: false,
    fromCache: true,
  }),
}));
vi.mock("./prototype/books", async (importActual) => {
  const none: never[] = [];
  return {
    ...(await importActual<typeof import("./prototype/books")>()),
    useBuiltInBooks: () => none,
  };
});

const learnerId = "app-learner";

/** Spends each refresh token on first use, as the real server does. */
class FakeServer {
  readonly calls: string[] = [];
  generation = 0;
  down = false;
  erased = false;

  readonly fetch: typeof fetch = async (input, init) => {
    const path = new URL(String(input), "http://refl.test").pathname;
    this.calls.push(path);
    await new Promise((resolve) => setTimeout(resolve, 1));
    if (this.down) {
      return new Response("<html>502 Bad Gateway</html>", { status: 502 });
    }
    if (path === "/v1/auth/refresh") {
      const { refresh_token } = JSON.parse(String(init?.body)) as {
        refresh_token: string;
      };
      if (refresh_token !== `refresh-${this.generation}`) {
        return this.#json({ error: "unauthorized", message: "spent" }, 401);
      }
      this.generation += 1;
      return this.#json({
        access_token: `access-${this.generation}`,
        refresh_token: `refresh-${this.generation}`,
        learner_id: learnerId,
        expires_in: 900,
      });
    }
    const token = new Headers(init?.headers).get("authorization");
    if (path !== "/v1/content/active" && token !== `Bearer access-${this.generation}`) {
      return this.#json({ error: "unauthorized", message: "expired" }, 401);
    }
    switch (path) {
      case "/v1/sync":
        return this.#json({
          accepted: [],
          rejected: [],
          events: [],
          cursor: 0,
          more: false,
          server_time: Date.now(),
          min_core_version: "0.0.0",
          latest_content_version: null,
        });
      case "/v1/erase":
        this.erased = true;
        return this.#json({ erased: true, status: "erased", erased_at: 1 });
      default:
        return this.#json({ error: "forbidden", message: "no" }, 403);
    }
  };

  count(path: string): number {
    return this.calls.filter((call) => call === path).length;
  }

  #json(body: unknown, status = 200): Response {
    return new Response(JSON.stringify(body), { status });
  }
}

let server: FakeServer;

/** A learner who comes back after the access token has expired. */
async function returningLearner(): Promise<void> {
  const store = await LearnerStorage.open(learnerId);
  await store.setAuthSession({
    learner_id: learnerId,
    access_token: "access-0",
    refresh_token: "refresh-0",
    expires_at: Date.now() - 1_000,
  });
  await store.putSnapshot({
    learner_id: learnerId,
    core_version: "1.0.0",
    fold_version: "f",
    content_version: "test-content",
    last_event_id: "",
    incomplete: false,
    state_hash: "h",
    state_json: JSON.stringify({ profile: { start_level: { en: 0 } } }),
  });
  store.close();
  storeSessionOwner({ learnerId, method: "email" });
  completeTour();
}

function renderApp() {
  return render(
    <I18nProvider initialLocale="en">
      <App initialTheme="deep-umber" initialSkin="living-studio" />
    </I18nProvider>,
  );
}

async function openAccountSettings(): Promise<void> {
  const [profile] = await screen.findAllByRole("button", { name: "Profile" });
  fireEvent.click(profile as HTMLElement);
  fireEvent.click(await screen.findByRole("button", { name: "Settings" }));
}

beforeEach(() => {
  server = new FakeServer();
  vi.stubGlobal("fetch", server.fetch);
});

afterEach(async () => {
  cleanup();
  vi.unstubAllGlobals();
  window.localStorage.clear();
  await (await LearnerStorage.open(learnerId)).wipe();
});

describe("a returning learner", () => {
  it("stays signed in: the start-up requests share one refresh", async () => {
    await returningLearner();
    renderApp();
    await screen.findAllByRole("button", { name: "Profile" });
    await waitFor(() => expect(server.count("/v1/sync")).toBeGreaterThan(0));
    expect(server.count("/v1/auth/refresh")).toBe(1);
    expect(screen.queryByLabelText("Email")).toBeNull();
  });

  it("erases the account and lands on sign-in, not on the language screen", async () => {
    // No stored language: the learner has only ever used the suggested one.
    await returningLearner();
    renderApp();
    await openAccountSettings();
    fireEvent.click(screen.getByRole("button", { name: "Erase account" }));
    expect(server.erased).toBe(false);
    fireEvent.click(screen.getByRole("button", { name: "Confirm erasure" }));

    await waitFor(() => expect(server.count("/v1/erase")).toBe(1));
    expect(await screen.findByLabelText("Email")).toBeTruthy();
    const store = await LearnerStorage.open(learnerId);
    expect(await store.getSnapshot()).toBeNull();
    expect(await store.getAuthSession()).toBeNull();
    store.close();
  });

  it("says so when the account could not be erased, and keeps the data", async () => {
    await returningLearner();
    renderApp();
    await openAccountSettings();
    await waitFor(() => expect(server.count("/v1/sync")).toBeGreaterThan(0));
    server.down = true;
    fireEvent.click(screen.getByRole("button", { name: "Erase account" }));
    fireEvent.click(screen.getByRole("button", { name: "Confirm erasure" }));
    expect((await screen.findByRole("alert")).textContent).toContain(
      "Could not erase the account",
    );
    const store = await LearnerStorage.open(learnerId);
    expect(await store.getSnapshot()).not.toBeNull();
    store.close();
  });

  it("syncs again by itself once the server is back", async () => {
    server.down = true;
    await returningLearner();
    renderApp();
    await screen.findAllByRole("button", { name: "Profile" });
    await waitFor(() =>
      expect(server.count("/v1/auth/refresh")).toBeGreaterThan(0),
    );
    server.down = false;
    await waitFor(() => expect(server.count("/v1/sync")).toBeGreaterThan(0), {
      timeout: 4_000,
    });
    expect(screen.queryByLabelText("Email")).toBeNull();
  });
});
