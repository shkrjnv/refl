import type { AuthSessionRecord, LearnerStorage } from "../db/storage";
import { isJsonObject, type JsonValue } from "../types/json";

export interface RequestCodeResponse {
  sent: boolean;
  expires_in: number;
  code?: string;
  dev_code?: string;
}

export interface AuthTokens {
  access_token: string;
  refresh_token: string;
  learner_id: string;
  expires_in: number;
}

export interface PendingApproval {
  status: "pending_approval";
  learner_id: string;
}

export type VerifyCodeResponse = AuthTokens | PendingApproval;

export interface TelegramLoginPayload {
  id: number;
  first_name: string;
  last_name?: string | null;
  username?: string | null;
  photo_url?: string | null;
  auth_date: number;
  hash: string;
  /** Raw Mini App initData, verified server-side with the WebApp secret. */
  init_data?: string;
  invite_code?: string | null;
}

export interface CreatedInvite {
  id: string;
  invite_code: string;
  max_uses: number;
  expires_at: number | null;
}

export interface LoginMethodView {
  kind: string;
  identifier: string;
  verified_at: number | null;
}

export interface PendingUser {
  user_id: string;
  display_name: string;
  created_at: number;
  login_methods: LoginMethodView[];
}

export interface DecisionResponse {
  user_id: string;
  access_status: string;
}

export interface RejectedEvent {
  event_id: string;
  reason: string;
}

export interface SyncRequest {
  learner_id: string;
  core_version: string;
  content_version: string;
  cursor: number;
  events: JsonValue[];
}

export interface SyncResponse {
  accepted: string[];
  rejected: RejectedEvent[];
  events: JsonValue[];
  cursor: number;
  more: boolean;
  server_time: number;
  min_core_version: string;
  latest_content_version: string | null;
}

export interface ErasedResponse {
  erased: true;
  status: "erased";
}

export interface ProfileResponse {
  learner_id: string;
  public_code: string;
  display_name: string;
  interface_lang: string;
  minor: boolean;
  access_status: string;
  created_at: number;
  privacy: {
    profile_visibility: string;
    friend_requests_from: string;
    updated_at: number;
  };
  chat: {
    personal_messages: boolean;
    team_chat: boolean;
  };
}

export interface EraseResponse {
  erased: true;
  status: "erased";
  erased_at: number | null;
}

export interface ActiveContentResponse {
  content_version: string;
  min_core_version: string;
  /** SHA-256 of `bundle_json`, the exact string the client verifies. */
  digest: string;
  /** Parsed bundle retained for older clients. */
  bundle: JsonValue;
  /** Exact serialized bundle covered by `digest`. */
  bundle_json: string;
}

export interface LexiconResponse {
  version: string;
  sha256: string;
  words: number;
  bytes: number;
  text: string;
  license: string;
}

export type SyncResultResponse = SyncResponse | ErasedResponse;

export class ApiError extends Error {
  readonly status: number;
  readonly code: string;
  readonly minCoreVersion?: string;
  /** How long the server asked to wait (`Retry-After`), if it did. */
  readonly retryAfterMs?: number;

  constructor(
    status: number,
    code: string,
    message: string,
    minCoreVersion?: string,
    retryAfterMs?: number,
  ) {
    super(message);
    this.name = "ApiError";
    this.status = status;
    this.code = code;
    this.minCoreVersion = minCoreVersion;
    this.retryAfterMs = retryAfterMs;
  }
}

export interface ApiClientOptions {
  baseUrl?: string;
  fetchImpl?: typeof globalThis.fetch;
  getSession?: () => Promise<AuthSessionRecord | null>;
  setSession?: (session: AuthSessionRecord | null) => Promise<void>;
  /**
   * The session as last written by any tab. Tabs share one refresh token, so
   * the copy in this tab's memory may already be spent.
   */
  readStoredSession?: () => Promise<AuthSessionRecord | null>;
  now?: () => number;
}

/** A token this close to expiry is refreshed before it is used. */
const EXPIRY_MARGIN_MS = 30_000;
const REFRESH_LOCK = "refl.auth-refresh";

type FetchBody = string | undefined;

function currentSearch(): string {
  return typeof window === "undefined" ? "" : window.location.search;
}

export function inviteCodeFromUrl(search: string = currentSearch()): string | null {
  const code = new URLSearchParams(search).get("invite")?.trim();
  return code ? code : null;
}

export function isAuthTokens(value: VerifyCodeResponse): value is AuthTokens {
  return "access_token" in value;
}

function isErasedResponse(value: unknown): value is ErasedResponse {
  return isJsonObject(value) && value["erased"] === true;
}

function retryAfterMs(headers: Headers, now: number): number | undefined {
  const value = headers.get("retry-after")?.trim();
  if (!value) {
    return undefined;
  }
  const ms = /^\d+$/.test(value)
    ? Number(value) * 1000
    : Date.parse(value) - now;
  return Number.isFinite(ms) ? Math.max(0, ms) : undefined;
}

/** nginx answers 429 and 502 with an HTML page, not with our JSON. */
function parseBody(text: string, ok: boolean): unknown {
  if (text.length === 0) {
    return null;
  }
  try {
    return JSON.parse(text) as unknown;
  } catch (error) {
    if (ok) {
      throw error;
    }
    return null;
  }
}

/** One refresh at a time across tabs, where the browser has Web Locks. */
async function withRefreshLock<T>(run: () => Promise<T>): Promise<T> {
  const locks = typeof navigator === "undefined" ? undefined : navigator.locks;
  return locks ? await locks.request(REFRESH_LOCK, run) : run();
}

function errorFromBody(
  status: number,
  body: unknown,
  retryAfter?: number,
): ApiError {
  if (isJsonObject(body)) {
    const code = body["error"];
    const message = body["message"];
    const min = body["min_core_version"];
    return new ApiError(
      status,
      typeof code === "string" ? code : "http_error",
      typeof message === "string" ? message : `HTTP ${status}`,
      typeof min === "string" ? min : undefined,
      retryAfter,
    );
  }
  return new ApiError(
    status,
    "http_error",
    `HTTP ${status}`,
    undefined,
    retryAfter,
  );
}

export function createStoredApiClient(
  storage: LearnerStorage,
  options: Omit<
    ApiClientOptions,
    "getSession" | "setSession" | "readStoredSession"
  > = {},
): ApiClient {
  return new ApiClient({
    ...options,
    getSession: () => storage.getAuthSession(),
    setSession: (session) => storage.setAuthSession(session),
  });
}

export class ApiClient {
  readonly #baseUrl: string;
  readonly #fetch: typeof globalThis.fetch;
  readonly #getSession: () => Promise<AuthSessionRecord | null>;
  readonly #setSession: (session: AuthSessionRecord | null) => Promise<void>;
  readonly #readStoredSession: () => Promise<AuthSessionRecord | null>;
  readonly #now: () => number;
  #refreshing: Promise<AuthSessionRecord> | null = null;

  constructor(options: ApiClientOptions = {}) {
    this.#baseUrl = (options.baseUrl ?? "").replace(/\/$/, "");
    this.#fetch = options.fetchImpl ?? globalThis.fetch.bind(globalThis);
    this.#getSession = options.getSession ?? (async () => null);
    this.#setSession = options.setSession ?? (async () => undefined);
    this.#readStoredSession = options.readStoredSession ?? this.#getSession;
    this.#now = options.now ?? Date.now;
  }

  async requestCode(email: string): Promise<RequestCodeResponse> {
    return this.#requestJson<RequestCodeResponse>(
      "/v1/auth/request-code",
      { method: "POST", body: JSON.stringify({ email }) },
      false,
    );
  }

  async verifyCode(
    email: string,
    code: string,
    inviteCode: string | null = inviteCodeFromUrl(),
  ): Promise<VerifyCodeResponse> {
    const body: Record<string, string> = { email, code };
    if (inviteCode) {
      body.invite_code = inviteCode;
    }
    const response = await this.#requestJson<VerifyCodeResponse>(
      "/v1/auth/verify-code",
      { method: "POST", body: JSON.stringify(body) },
      false,
    );
    if (isAuthTokens(response)) {
      await this.#adoptTokens(response);
    }
    return response;
  }

  async telegramLogin(
    payload: TelegramLoginPayload,
    search: string = currentSearch(),
  ): Promise<VerifyCodeResponse> {
    const invite = payload.invite_code ?? inviteCodeFromUrl(search);
    const body = invite ? { ...payload, invite_code: invite } : payload;
    const response = await this.#requestJson<VerifyCodeResponse>(
      "/v1/auth/telegram",
      { method: "POST", body: JSON.stringify(body) },
      false,
    );
    if (isAuthTokens(response)) {
      await this.#adoptTokens(response);
    }
    return response;
  }

  /**
   * The server spends a refresh token on first use, so parallel callers share
   * one request; a second one would be answered 401 and look like a sign-out.
   */
  refreshSession(): Promise<AuthSessionRecord> {
    this.#refreshing ??= withRefreshLock(() => this.#refreshOnce()).finally(
      () => {
        this.#refreshing = null;
      },
    );
    return this.#refreshing;
  }

  async #refreshOnce(): Promise<AuthSessionRecord> {
    let session = await this.#getSession();
    if (!session || session.refresh_token.length === 0) {
      throw new ApiError(401, "unauthorized", "no refresh token");
    }
    const newer = await this.#sessionFromAnotherTab(session);
    if (newer) {
      await this.#setSession(newer);
      if (!this.#expiresSoon(newer)) {
        return newer;
      }
      session = newer;
    }
    try {
      const tokens = await this.#requestJson<AuthTokens>(
        "/v1/auth/refresh",
        {
          method: "POST",
          body: JSON.stringify({ refresh_token: session.refresh_token }),
        },
        false,
        false,
      );
      // Signing out or in while the request was on its way wins over it.
      if (!(await this.#isCurrent(session))) {
        throw new ApiError(401, "unauthorized", "the session has changed");
      }
      return await this.#adoptTokens(tokens);
    } catch (error) {
      if (
        error instanceof ApiError &&
        (error.status === 401 || error.status === 403) &&
        (await this.#isCurrent(session))
      ) {
        // Without Web Locks another tab may have refreshed in the meantime:
        // then the spent token was rejected, not this learner's session.
        const current = await this.#sessionFromAnotherTab(session);
        if (current) {
          await this.#setSession(current);
          return current;
        }
        await this.#setSession(null);
      }
      throw error;
    }
  }

  async #sessionFromAnotherTab(
    known: AuthSessionRecord,
  ): Promise<AuthSessionRecord | null> {
    const stored = await this.#readStoredSession().catch(() => null);
    return stored &&
      stored.learner_id === known.learner_id &&
      stored.refresh_token !== known.refresh_token &&
      stored.expires_at > known.expires_at
      ? stored
      : null;
  }

  async #isCurrent(session: AuthSessionRecord): Promise<boolean> {
    return (
      (await this.#getSession())?.refresh_token === session.refresh_token
    );
  }

  #expiresSoon(session: AuthSessionRecord): boolean {
    return session.expires_at - this.#now() <= EXPIRY_MARGIN_MS;
  }

  async logout(): Promise<{ logged_out: boolean }> {
    // A refresh in flight replaces the token this call has to revoke.
    await this.#refreshing?.catch(() => undefined);
    const session = await this.#getSession();
    if (!session) {
      return { logged_out: true };
    }
    const result = await this.#requestJson<{ logged_out: boolean }>(
      "/v1/auth/logout",
      {
        method: "POST",
        body: JSON.stringify({ refresh_token: session.refresh_token }),
      },
      false,
    );
    await this.#setSession(null);
    return result;
  }

  async createInvite(input: {
    note?: string;
    max_uses: number;
    expires_in_hours?: number;
  }): Promise<CreatedInvite> {
    return this.#requestJson<CreatedInvite>(
      "/v1/admin/invites",
      { method: "POST", body: JSON.stringify(input) },
      true,
    );
  }

  async pendingRequests(): Promise<PendingUser[]> {
    return this.#requestJson<PendingUser[]>(
      "/v1/admin/requests",
      { method: "GET" },
      true,
    );
  }

  async approve(userId: string): Promise<DecisionResponse> {
    return this.#requestJson<DecisionResponse>(
      `/v1/admin/requests/${encodeURIComponent(userId)}/approve`,
      { method: "POST" },
      true,
    );
  }

  async reject(userId: string): Promise<DecisionResponse> {
    return this.#requestJson<DecisionResponse>(
      `/v1/admin/requests/${encodeURIComponent(userId)}/reject`,
      { method: "POST" },
      true,
    );
  }

  async activeContent(): Promise<ActiveContentResponse> {
    return this.#requestJson<ActiveContentResponse>(
      "/v1/content/active",
      { method: "GET" },
      false,
    );
  }

  async lexicon(version: string): Promise<LexiconResponse> {
    return this.#requestJson<LexiconResponse>(
      `/v1/content/lexicon/${encodeURIComponent(version)}`,
      { method: "GET" },
      false,
    );
  }

  async sync(request: SyncRequest): Promise<SyncResultResponse> {
    return this.#requestJson<SyncResultResponse>(
      "/v1/sync",
      { method: "POST", body: JSON.stringify(request) },
      true,
    );
  }

  async profile(): Promise<ProfileResponse> {
    return this.#requestJson<ProfileResponse>(
      "/v1/profile",
      { method: "GET" },
      true,
    );
  }

  async exportAccount(): Promise<JsonValue> {
    return this.#requestJson<JsonValue>(
      "/v1/export",
      { method: "GET" },
      true,
    );
  }

  async eraseAccount(): Promise<EraseResponse> {
    return this.#requestJson<EraseResponse>(
      "/v1/erase",
      { method: "POST" },
      true,
    );
  }

  async #adoptTokens(tokens: AuthTokens): Promise<AuthSessionRecord> {
    const session: AuthSessionRecord = {
      learner_id: tokens.learner_id,
      access_token: tokens.access_token,
      refresh_token: tokens.refresh_token,
      expires_at: this.#now() + tokens.expires_in * 1000,
    };
    await this.#setSession(session);
    return session;
  }

  async #requestJson<T>(
    path: string,
    init: { method: string; body?: FetchBody },
    authenticated: boolean,
    allowRefresh = true,
  ): Promise<T> {
    let session = authenticated ? await this.#getSession() : null;
    if (session && allowRefresh && this.#expiresSoon(session)) {
      session = await this.refreshSession();
    }
    const headers = new Headers();
    if (init.body !== undefined) {
      headers.set("content-type", "application/json");
    }
    if (session) {
      headers.set("authorization", `Bearer ${session.access_token}`);
    }
    const response = await this.#fetch(`${this.#baseUrl}${path}`, {
      method: init.method,
      headers,
      body: init.body,
    });
    const text = await response.text();
    const body = parseBody(text, response.ok);
    if (!response.ok) {
      if (response.status === 401 && authenticated && allowRefresh) {
        // The token may have been replaced while this request was on its way;
        // then the current one is enough and nothing has to be refreshed.
        const current = await this.#getSession();
        if (!current || current.access_token === session?.access_token) {
          await this.refreshSession();
        }
        return this.#requestJson<T>(path, init, authenticated, false);
      }
      throw errorFromBody(
        response.status,
        body,
        retryAfterMs(response.headers, this.#now()),
      );
    }
    return body as T;
  }
}

export { isErasedResponse };
