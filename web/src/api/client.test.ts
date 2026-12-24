import { describe, expect, it } from "vitest";

import type { AuthSessionRecord } from "../db/storage";
import {
  ApiClient,
  inviteCodeFromUrl,
  type SyncRequest,
} from "./client";

interface FetchCall {
  url: string;
  method: string;
  authorization: string | null;
  body: string | null;
}

function requestUrl(input: RequestInfo | URL): string {
  if (typeof input === "string") {
    return input;
  }
  if (input instanceof URL) {
    return input.toString();
  }
  return input.url;
}

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });
}

describe("API client", () => {
  it("captures an invite from the Telegram return URL", async () => {
    const calls: FetchCall[] = [];
    const auth: { session: AuthSessionRecord | null } = { session: null };
    const client = new ApiClient({
      now: () => 1_000,
      fetchImpl: async (input, init) => {
        const headers = new Headers(init?.headers);
        calls.push({
          url: requestUrl(input),
          method: init?.method ?? "GET",
          authorization: headers.get("authorization"),
          body: typeof init?.body === "string" ? init.body : null,
        });
        return jsonResponse({
          access_token: "access",
          refresh_token: "refresh",
          learner_id: "learner",
          expires_in: 900,
        });
      },
      getSession: async () => auth.session,
      setSession: async (next) => {
        auth.session = next;
      },
    });

    const result = await client.telegramLogin(
      {
        id: 42,
        first_name: "Test",
        auth_date: 1,
        hash: "hash",
      },
      "?invite=invite-123",
    );

    expect("access_token" in result).toBe(true);
    expect(calls).toHaveLength(1);
    const body: unknown = JSON.parse(calls[0]?.body ?? "{}");
    expect(body).toMatchObject({ invite_code: "invite-123" });
    expect(auth.session?.access_token).toBe("access");
    expect(inviteCodeFromUrl("?invite=abc")).toBe("abc");
    expect(inviteCodeFromUrl("?other=1")).toBeNull();
  });

  it("refreshes an expired access token once and retries the request", async () => {
    const calls: FetchCall[] = [];
    let session: AuthSessionRecord | null = {
      learner_id: "learner",
      access_token: "old-access",
      refresh_token: "refresh",
      expires_at: 1_000_000,
    };
    const client = new ApiClient({
      now: () => 1_000,
      fetchImpl: async (input, init) => {
        const headers = new Headers(init?.headers);
        const url = requestUrl(input);
        calls.push({
          url,
          method: init?.method ?? "GET",
          authorization: headers.get("authorization"),
          body: typeof init?.body === "string" ? init.body : null,
        });
        if (url === "/v1/auth/refresh") {
          return jsonResponse({
            access_token: "new-access",
            refresh_token: "new-refresh",
            learner_id: "learner",
            expires_in: 900,
          });
        }
        if (calls.filter((call) => call.url === "/v1/sync").length === 1) {
          return jsonResponse({ error: "unauthorized", message: "expired" }, 401);
        }
        return jsonResponse({
          accepted: [],
          rejected: [],
          events: [],
          cursor: 0,
          more: false,
          server_time: 1_000,
          min_core_version: "0.0.0",
          latest_content_version: null,
        });
      },
      getSession: async () => session,
      setSession: async (next) => {
        session = next;
      },
    });
    const request: SyncRequest = {
      learner_id: "learner",
      core_version: "0.0.0",
      content_version: "content-1",
      cursor: 0,
      events: [],
    };

    await client.sync(request);

    expect(calls.map((call) => call.url)).toEqual([
      "/v1/sync",
      "/v1/auth/refresh",
      "/v1/sync",
    ]);
    expect(calls[0]?.authorization).toBe("Bearer old-access");
    expect(calls[2]?.authorization).toBe("Bearer new-access");
    expect(session?.access_token).toBe("new-access");
  });

  it("keeps the session when a refresh fails transiently", async () => {
    let session: AuthSessionRecord | null = {
      learner_id: "learner",
      access_token: "expired-access",
      refresh_token: "refresh",
      expires_at: 1_000_000,
    };
    const cleared: Array<AuthSessionRecord | null> = [];
    const client = new ApiClient({
      now: () => 2_000_000,
      fetchImpl: async (input) => {
        expect(requestUrl(input)).toBe("/v1/auth/refresh");
        return jsonResponse(
          { error: "service_unavailable", message: "try later" },
          503,
        );
      },
      getSession: async () => session,
      setSession: async (next) => {
        session = next;
        cleared.push(next);
      },
    });
    const request: SyncRequest = {
      learner_id: "learner",
      core_version: "0.0.0",
      content_version: "content-1",
      cursor: 0,
      events: [],
    };

    await expect(client.sync(request)).rejects.toThrow();
    expect(session?.refresh_token).toBe("refresh");
    expect(cleared).toHaveLength(0);
  });

  it("clears the session only when the refresh token is rejected", async () => {
    let session: AuthSessionRecord | null = {
      learner_id: "learner",
      access_token: "expired-access",
      refresh_token: "refresh",
      expires_at: 1_000_000,
    };
    const cleared: Array<AuthSessionRecord | null> = [];
    const client = new ApiClient({
      now: () => 2_000_000,
      fetchImpl: async () =>
        jsonResponse({ error: "unauthorized", message: "rejected" }, 401),
      getSession: async () => session,
      setSession: async (next) => {
        session = next;
        cleared.push(next);
      },
    });
    const request: SyncRequest = {
      learner_id: "learner",
      core_version: "0.0.0",
      content_version: "content-1",
      cursor: 0,
      events: [],
    };

    await expect(client.sync(request)).rejects.toThrow();
    expect(session).toBeNull();
    expect(cleared).toEqual([null]);
  });

  const emptySync: SyncRequest = {
    learner_id: "learner",
    core_version: "0.0.0",
    content_version: "content-1",
    cursor: 0,
    events: [],
  };

  /**
   * A server that, like the real one, spends a refresh token on first use and
   * keeps one valid access token per session.
   */
  function rotatingServer() {
    let generation = 0;
    const refreshes: string[] = [];
    const fetchImpl: typeof fetch = async (input, init) => {
      await new Promise((resolve) => setTimeout(resolve, 1));
      if (requestUrl(input) === "/v1/auth/refresh") {
        const sent = (
          JSON.parse(String(init?.body)) as { refresh_token: string }
        ).refresh_token;
        refreshes.push(sent);
        if (sent !== `refresh-${generation}`) {
          return jsonResponse({ error: "unauthorized", message: "spent" }, 401);
        }
        generation += 1;
        return jsonResponse({
          access_token: `access-${generation}`,
          refresh_token: `refresh-${generation}`,
          learner_id: "learner",
          expires_in: 900,
        });
      }
      const token = new Headers(init?.headers).get("authorization");
      return token === `Bearer access-${generation}`
        ? jsonResponse({})
        : jsonResponse({ error: "unauthorized", message: "expired" }, 401);
    };
    return { fetchImpl, refreshes };
  }

  function sessionOf(generation: number, expiresAt: number): AuthSessionRecord {
    return {
      learner_id: "learner",
      access_token: `access-${generation}`,
      refresh_token: `refresh-${generation}`,
      expires_at: expiresAt,
    };
  }

  it("shares one refresh between parallel requests", async () => {
    const server = rotatingServer();
    let session: AuthSessionRecord | null = sessionOf(0, 0);
    const client = new ApiClient({
      now: () => 1_000_000,
      fetchImpl: server.fetchImpl,
      getSession: async () => session,
      setSession: async (next) => {
        session = next;
      },
    });

    // What the app sends at once after it restores an expired session.
    await Promise.all([
      client.profile(),
      client.pendingRequests(),
      client.sync(emptySync),
    ]);

    expect(server.refreshes).toEqual(["refresh-0"]);
    expect(session?.refresh_token).toBe("refresh-1");
  });

  it("retries with the current token when the one it sent was replaced", async () => {
    let session: AuthSessionRecord | null = sessionOf(0, 9_000_000);
    const seen: Array<string | null> = [];
    const client = new ApiClient({
      now: () => 1_000,
      fetchImpl: async (input, init) => {
        expect(requestUrl(input)).toBe("/v1/profile");
        const token = new Headers(init?.headers).get("authorization");
        seen.push(token);
        if (token === "Bearer access-0") {
          session = sessionOf(1, 9_000_000);
          return jsonResponse({ error: "unauthorized", message: "old" }, 401);
        }
        return jsonResponse({});
      },
      getSession: async () => session,
      setSession: async (next) => {
        session = next;
      },
    });

    await client.profile();
    expect(seen).toEqual(["Bearer access-0", "Bearer access-1"]);
  });

  it("keeps both tabs signed in when each refreshes", async () => {
    const server = rotatingServer();
    let stored: AuthSessionRecord | null = sessionOf(0, 0);
    let clock = 1_000_000;
    const tab = () => {
      let memory: AuthSessionRecord | null = stored;
      const client = new ApiClient({
        now: () => clock,
        fetchImpl: server.fetchImpl,
        getSession: async () => memory,
        setSession: async (next) => {
          memory = next;
          stored = next;
        },
        readStoredSession: async () => stored,
      });
      return { client, session: () => memory };
    };
    const first = tab();
    const second = tab();

    // At the same moment, without Web Locks: the second tab's token is spent.
    await Promise.all([first.client.profile(), second.client.profile()]);
    expect(first.session()).not.toBeNull();
    expect(second.session()).toEqual(first.session());

    // Later, one after the other: the second tab takes the stored session.
    clock += 900_000;
    await first.client.profile();
    const before = server.refreshes.length;
    await second.client.profile();
    expect(server.refreshes).toHaveLength(before);
    expect(second.session()).toEqual(first.session());
  });

  it("does not bring back a session that ended during a refresh", async () => {
    const server = rotatingServer();
    let session: AuthSessionRecord | null = sessionOf(0, 0);
    const client = new ApiClient({
      now: () => 1_000_000,
      fetchImpl: server.fetchImpl,
      getSession: async () => session,
      setSession: async (next) => {
        session = next;
      },
    });
    const pending = client.refreshSession();
    await Promise.resolve();
    await Promise.resolve();
    session = null;
    await expect(pending).rejects.toThrow();
    expect(session).toBeNull();
  });

  it("reads an nginx error page and its Retry-After", async () => {
    const client = new ApiClient({
      fetchImpl: async () =>
        new Response("<html>429</html>", {
          status: 429,
          headers: { "retry-after": "7" },
        }),
    });
    await expect(client.activeContent()).rejects.toMatchObject({
      status: 429,
      retryAfterMs: 7_000,
    });
  });
});
