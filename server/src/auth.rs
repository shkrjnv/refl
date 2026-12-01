//! Email-code authentication and opaque bearer sessions (`docs/13`,
//! «Вход и токены»).

use std::fmt;
use std::time::{SystemTime, UNIX_EPOCH};

use axum::Json;
use axum::extract::{FromRequestParts, State};
use axum::http::StatusCode;
use axum::http::header::AUTHORIZATION;
use axum::http::request::Parts;
use axum::response::{IntoResponse, Response};
use lettre::message::Mailbox;
use lettre::message::header::ContentType;
use lettre::transport::smtp::SmtpTransport;
use lettre::{Message, Transport};
use refl_core::ids::LearnerId;
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use sqlx::{PgPool, Postgres, Transaction};
use subtle::ConstantTimeEq;
use uuid::Uuid;

use crate::access::{self, AccessDecision, AccessStatus, RegistrationMode, notify_pending};
use crate::error::AppError;
use crate::routes::AppState;

const CODE_TTL_SECONDS: i64 = 10 * 60;
const ACCESS_TTL_SECONDS: i64 = 15 * 60;
const MAX_CODE_ATTEMPTS: i32 = 5;

// Pilot starting values (docs/13, «Ограничения входа по коду»). Changing
// them is a spec change first.
const CODE_RESEND_COOLDOWN_SECONDS: i64 = 60;
const CODES_PER_EMAIL_PER_HOUR: i64 = 5;
const CODES_PER_EMAIL_PER_DAY: i64 = 10;
const FAILED_ATTEMPTS_PER_EMAIL_PER_HOUR: i64 = 10;
const CODES_PER_SERVER_PER_HOUR: i64 = 100;
const HOUR_SECONDS: i64 = 60 * 60;
const DAY_SECONDS: i64 = 24 * HOUR_SECONDS;

/// Language of the sign-in email; unknown or missing values fall back to
/// English.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum EmailLang {
    Ru,
    Uz,
    En,
}

impl EmailLang {
    fn from_request(value: Option<&str>) -> Self {
        match value
            .and_then(|value| value.split(['-', '_']).next())
            .map(str::to_ascii_lowercase)
            .as_deref()
        {
            Some("ru") => Self::Ru,
            Some("uz") => Self::Uz,
            _ => Self::En,
        }
    }
}

fn login_email(lang: EmailLang, code: &str) -> (String, String) {
    match lang {
        EmailLang::Ru => (
            "Код для входа в refl".to_owned(),
            format!("Ваш код: {code}. Он действует 10 минут."),
        ),
        EmailLang::Uz => (
            "refl tizimiga kirish kodi".to_owned(),
            format!("Kodingiz: {code}. Amal qilish muddati 10 daqiqa."),
        ),
        EmailLang::En => (
            "Your refl sign-in code".to_owned(),
            format!("Your code is {code}. It expires in 10 minutes."),
        ),
    }
}

/// Delivery is deliberately a trait: tests and the development mode replace
/// the SMTP transport without changing the handlers.
pub trait CodeDelivery: Send + Sync {
    fn deliver(&self, email: &str, code: &str, lang: EmailLang);
}

#[derive(Debug, Default)]
pub struct DevLogDelivery;

impl CodeDelivery for DevLogDelivery {
    fn deliver(&self, email: &str, code: &str, _lang: EmailLang) {
        eprintln!("refl dev auth code for {email}: {code}");
    }
}

#[derive(Debug, Default)]
pub struct NoopDelivery;

impl CodeDelivery for NoopDelivery {
    fn deliver(&self, _email: &str, _code: &str, _lang: EmailLang) {}
}

/// SMTP settings from `SMTP_URL` and `SMTP_FROM`. The URL can contain
/// credentials, so its Debug output is redacted.
#[derive(Clone)]
pub struct SmtpConfig {
    pub url: String,
    pub from: String,
}

impl fmt::Debug for SmtpConfig {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.debug_struct("SmtpConfig")
            .field("url", &"<redacted>")
            .field("from", &self.from)
            .finish()
    }
}

impl SmtpConfig {
    /// `None` keeps the development behavior when `SMTP_URL` is unset.
    ///
    /// # Errors
    /// `SMTP_URL` is set without `SMTP_FROM`, or either value is malformed.
    pub fn from_env() -> Result<Option<Self>, Box<dyn std::error::Error>> {
        let Some(url) = std::env::var("SMTP_URL")
            .ok()
            .filter(|value| !value.trim().is_empty())
        else {
            return Ok(None);
        };
        let from = std::env::var("SMTP_FROM").map_err(|_| {
            std::io::Error::new(
                std::io::ErrorKind::InvalidInput,
                "SMTP_URL is set but SMTP_FROM is missing",
            )
        })?;
        let _ = SmtpTransport::from_url(&url)?;
        let _: Mailbox = from.parse()?;
        Ok(Some(Self { url, from }))
    }
}

#[derive(Clone)]
struct SmtpDelivery {
    url: String,
    from: String,
}

impl CodeDelivery for SmtpDelivery {
    fn deliver(&self, email: &str, code: &str, lang: EmailLang) {
        let (subject, body) = login_email(lang, code);
        let send = || -> Result<(), Box<dyn std::error::Error>> {
            let transport = SmtpTransport::from_url(&self.url)?.build();
            let message = Message::builder()
                .from(self.from.parse()?)
                .to(email.parse()?)
                .subject(subject)
                .header(ContentType::TEXT_PLAIN)
                .body(body)?;
            transport.send(&message)?;
            Ok(())
        };
        if let Err(error) = send() {
            tracing::error!(%error, "SMTP delivery failed");
        }
    }
}

fn normalize_email(email: &str) -> Result<String, AppError> {
    let email = email.trim().to_lowercase();
    let (local, domain) = email
        .split_once('@')
        .ok_or_else(|| AppError::BadRequest("invalid email".into()))?;
    if local.is_empty()
        || domain.is_empty()
        || domain.contains('@')
        || !domain.contains('.')
        || email.len() > 254
        || email.chars().any(char::is_whitespace)
    {
        return Err(AppError::BadRequest("invalid email".into()));
    }
    Ok(email)
}

fn valid_code(code: &str) -> bool {
    code.len() == 6 && code.bytes().all(|byte| byte.is_ascii_digit())
}

fn code_hash(email: &str, code: &str) -> Vec<u8> {
    let mut hash = Sha256::new();
    hash.update(email.as_bytes());
    hash.update(b":");
    hash.update(code.as_bytes());
    hash.finalize().to_vec()
}

fn token_hash(token: &str) -> Vec<u8> {
    Sha256::digest(token.as_bytes()).to_vec()
}

fn random_token() -> String {
    format!("{:032x}", Uuid::new_v4().as_u128())
}

fn random_code() -> String {
    format!("{:06}", Uuid::new_v4().as_u128() % 1_000_000)
}

fn new_public_code() -> String {
    let mut code = Uuid::new_v4().simple().to_string().to_uppercase();
    code.truncate(8);
    code
}

#[derive(Debug, Deserialize)]
pub struct RequestCode {
    pub email: String,
    /// Email language (`ru`, `uz`, `en`); unknown values fall back to English.
    #[serde(default, alias = "language")]
    pub lang: Option<String>,
}

#[derive(Debug, Serialize)]
pub struct RequestCodeResponse {
    pub sent: bool,
    pub expires_in: i64,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub code: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct VerifyCode {
    pub email: String,
    pub code: String,
    #[serde(default)]
    pub invite_code: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct TelegramLogin {
    pub id: i64,
    pub first_name: String,
    #[serde(default)]
    pub last_name: Option<String>,
    #[serde(default)]
    pub username: Option<String>,
    #[serde(default)]
    pub photo_url: Option<String>,
    pub auth_date: i64,
    pub hash: String,
    /// Raw Telegram Mini App `initData`; when present, it is verified with the
    /// `WebApp` secret and the client-visible identity fields are ignored.
    #[serde(default)]
    pub init_data: Option<String>,
    #[serde(default)]
    pub invite_code: Option<String>,
}

#[derive(Debug, Serialize)]
pub struct PendingApprovalResponse {
    pub status: &'static str,
    pub learner_id: Uuid,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct AuthTokens {
    pub access_token: String,
    pub refresh_token: String,
    pub learner_id: Uuid,
    pub expires_in: i64,
}

#[derive(Debug, Deserialize)]
pub struct Refresh {
    pub refresh_token: String,
}

#[derive(Debug, Serialize)]
pub struct LogoutResponse {
    pub logged_out: bool,
}

/// A one-time email sign-in code, as printed by the operator command and
/// mailed by the HTTP request path.
#[derive(Debug)]
pub struct IssuedLoginCode {
    pub email: String,
    pub code: String,
    pub expires_at: String,
}

/// Create a one-time email sign-in code.
///
/// The HTTP request path and `refl-server login-code` share this function, so
/// normalization, the per-email cooldown, hashing, the table and the expiry
/// cannot drift apart. The operator command gets the same limits on purpose.
///
/// # Errors
/// `400` for an invalid email; `429` while the per-address cooldown, a
/// per-address or server-wide mail cap, or the failed-attempt cap is active;
/// `500` on database errors.
pub async fn issue_login_code(pool: &PgPool, raw_email: &str) -> Result<IssuedLoginCode, AppError> {
    let email = normalize_email(raw_email)?;
    let mut tx = pool.begin().await?;
    // Rows older than a day are the history the limits are computed from;
    // nothing needs them once they fall out of the daily window.
    sqlx::query("DELETE FROM login_tokens WHERE created_at < now() - $1 * interval '1 second'")
        .bind(DAY_SECONDS)
        .execute(&mut *tx)
        .await?;
    // Two parallel requests for one address must not both pass the checks
    // below. The key is the normalized email, not a row.
    sqlx::query("SELECT pg_advisory_xact_lock(hashtextextended($1, 0))")
        .bind(&email)
        .execute(&mut *tx)
        .await?;
    // The cooldown counts consumed codes too: otherwise five wrong guesses
    // consume a code and a new one can be requested at once, again and again.
    let recent: bool = sqlx::query_scalar(
        "SELECT EXISTS(SELECT 1 FROM login_tokens WHERE email = $1 \
         AND created_at > now() - $2 * interval '1 second')",
    )
    .bind(&email)
    .bind(CODE_RESEND_COOLDOWN_SECONDS)
    .fetch_one(&mut *tx)
    .await?;
    if recent {
        return Err(AppError::TooManyRequests);
    }
    let (hourly, daily): (i64, i64) = sqlx::query_as(
        "SELECT count(*) FILTER (WHERE created_at > now() - $2 * interval '1 second'), \
         count(*) FROM login_tokens \
         WHERE email = $1 AND created_at > now() - $3 * interval '1 second'",
    )
    .bind(&email)
    .bind(HOUR_SECONDS)
    .bind(DAY_SECONDS)
    .fetch_one(&mut *tx)
    .await?;
    if hourly >= CODES_PER_EMAIL_PER_HOUR || daily >= CODES_PER_EMAIL_PER_DAY {
        return Err(AppError::TooManyRequests);
    }
    // Wrong guesses spread over several codes still add up per address.
    let failed: i64 = sqlx::query_scalar(
        "SELECT COALESCE(SUM(attempts), 0) FROM login_tokens \
         WHERE email = $1 AND created_at > now() - $2 * interval '1 second'",
    )
    .bind(&email)
    .bind(HOUR_SECONDS)
    .fetch_one(&mut *tx)
    .await?;
    if failed >= FAILED_ATTEMPTS_PER_EMAIL_PER_HOUR {
        return Err(AppError::TooManyRequests);
    }
    // Closed registration mails unknown addresses on purpose (a new address
    // becomes a pending access request), so the volume cap is server-wide.
    let server_hourly: i64 = sqlx::query_scalar(
        "SELECT count(*) FROM login_tokens WHERE created_at > now() - $1 * interval '1 second'",
    )
    .bind(HOUR_SECONDS)
    .fetch_one(&mut *tx)
    .await?;
    if server_hourly >= CODES_PER_SERVER_PER_HOUR {
        return Err(AppError::TooManyRequests);
    }
    // Consume, do not delete: the history is what the limits count.
    sqlx::query(
        "UPDATE login_tokens SET consumed_at = now() \
         WHERE email = $1 AND consumed_at IS NULL",
    )
    .bind(&email)
    .execute(&mut *tx)
    .await?;
    let code = random_code();
    let expires_at: String = sqlx::query_scalar(
        r#"INSERT INTO login_tokens (token_hash, email, expires_at)
           VALUES ($1, $2, now() + $3 * interval '1 second')
           RETURNING to_char(expires_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')"#,
    )
    .bind(code_hash(&email, &code))
    .bind(&email)
    .bind(CODE_TTL_SECONDS)
    .fetch_one(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(IssuedLoginCode {
        email,
        code,
        expires_at,
    })
}

/// # Errors
/// `400` for an invalid email; `429` while the per-email cooldown is active;
/// `500` on database errors.
pub async fn request_code(
    State(state): State<AppState>,
    Json(payload): Json<RequestCode>,
) -> Result<Json<RequestCodeResponse>, AppError> {
    let issued = issue_login_code(&state.pool, &payload.email).await?;
    let email = issued.email;
    let code = issued.code;

    let lang = EmailLang::from_request(payload.lang.as_deref());
    let delivery: Box<dyn CodeDelivery> = if let Some(smtp) = &state.config.smtp {
        Box::new(SmtpDelivery {
            url: smtp.url.clone(),
            from: smtp.from.clone(),
        })
    } else if state.config.dev_auth {
        Box::new(DevLogDelivery)
    } else {
        Box::new(NoopDelivery)
    };
    let email_for_delivery = email.clone();
    let code_for_delivery = code.clone();
    match tokio::time::timeout(
        std::time::Duration::from_secs(10),
        tokio::task::spawn_blocking(move || {
            delivery.deliver(&email_for_delivery, &code_for_delivery, lang);
        }),
    )
    .await
    {
        Ok(Ok(())) => {}
        Ok(Err(error)) => tracing::warn!(%error, "sign-in code delivery task failed"),
        Err(_) => tracing::warn!("sign-in code delivery timed out"),
    }
    let dev_code = state.config.dev_auth.then_some(code);
    Ok(Json(RequestCodeResponse {
        sent: true,
        expires_in: CODE_TTL_SECONDS,
        code: dev_code,
    }))
}

async fn issue_session(
    tx: &mut Transaction<'_, Postgres>,
    learner_id: Uuid,
) -> Result<AuthTokens, AppError> {
    let access_token = random_token();
    let refresh_token = random_token();
    sqlx::query(
        "INSERT INTO auth_sessions \
         (id, user_id, access_token_hash, refresh_token_hash, access_expires_at, refresh_expires_at) \
         VALUES ($1, $2, $3, $4, now() + interval '15 minutes', now() + interval '90 days')",
    )
    .bind(Uuid::new_v4())
    .bind(learner_id)
    .bind(token_hash(&access_token))
    .bind(token_hash(&refresh_token))
    .execute(&mut **tx)
    .await?;
    Ok(AuthTokens {
        access_token,
        refresh_token,
        learner_id,
        expires_in: ACCESS_TTL_SECONDS,
    })
}

fn display_name(email: &str) -> &str {
    email
        .split_once('@')
        .map_or("Learner", |(local, _domain)| local)
}

fn is_bootstrap_admin(state: &AppState, kind: &str, identifier: &str) -> bool {
    match kind {
        "email" => state
            .config
            .admin_email
            .as_deref()
            .is_some_and(|email| email.trim().eq_ignore_ascii_case(identifier.trim())),
        "telegram" => state
            .config
            .admin_telegram_id
            .is_some_and(|id| id.to_string() == identifier),
        _ => false,
    }
}

#[derive(Debug)]
struct ExistingLogin {
    learner_id: Uuid,
    status: AccessStatus,
    erased: bool,
}

async fn find_login(
    tx: &mut Transaction<'_, Postgres>,
    kind: &str,
    identifier: &str,
) -> Result<Option<ExistingLogin>, AppError> {
    let row: Option<(Uuid, String, bool)> = sqlx::query_as(
        "SELECT u.id, u.access_status, \
         EXISTS(SELECT 1 FROM erasures e WHERE e.learner_id = u.id) \
         FROM login_methods lm JOIN users u ON u.id = lm.user_id \
         WHERE lm.kind = $1 AND lm.identifier = $2",
    )
    .bind(kind)
    .bind(identifier)
    .fetch_optional(&mut **tx)
    .await?;
    let Some((learner_id, status, erased)) = row else {
        return Ok(None);
    };
    let Some(status) = AccessStatus::parse(&status) else {
        return Err(AppError::internal("unknown access_status"));
    };
    Ok(Some(ExistingLogin {
        learner_id,
        status,
        erased,
    }))
}

async fn ensure_login_role(
    tx: &mut Transaction<'_, Postgres>,
    learner_id: Uuid,
    kind: &str,
    identifier: &str,
) -> Result<(), AppError> {
    sqlx::query(
        "INSERT INTO user_roles (user_id, role) VALUES ($1, 'learner') \
         ON CONFLICT DO NOTHING",
    )
    .bind(learner_id)
    .execute(&mut **tx)
    .await?;
    sqlx::query(
        "UPDATE login_methods SET verified_at = now() \
         WHERE kind = $1 AND identifier = $2 AND verified_at IS NULL",
    )
    .bind(kind)
    .bind(identifier)
    .execute(&mut **tx)
    .await?;
    Ok(())
}

async fn create_login_user(
    tx: &mut Transaction<'_, Postgres>,
    kind: &str,
    identifier: &str,
    display_name: &str,
    access_status: AccessStatus,
) -> Result<Uuid, AppError> {
    let learner_id = Uuid::new_v4();
    sqlx::query(
        "INSERT INTO users \
         (id, public_code, display_name, interface_lang, access_status) \
         VALUES ($1, $2, $3, 'en', $4)",
    )
    .bind(learner_id)
    .bind(new_public_code())
    .bind(display_name)
    .bind(access_status.as_str())
    .execute(&mut **tx)
    .await?;
    sqlx::query(
        "INSERT INTO login_methods (id, user_id, kind, identifier, verified_at) \
         VALUES ($1, $2, $3, $4, now())",
    )
    .bind(Uuid::new_v4())
    .bind(learner_id)
    .bind(kind)
    .bind(identifier)
    .execute(&mut **tx)
    .await?;
    sqlx::query("INSERT INTO user_roles (user_id, role) VALUES ($1, 'learner')")
        .bind(learner_id)
        .execute(&mut **tx)
        .await?;
    Ok(learner_id)
}

#[derive(Debug, Clone, Copy)]
enum PreparedUser {
    Active(Uuid),
    Pending(Uuid),
}

struct LoginAttempt<'a> {
    kind: &'a str,
    identifier: &'a str,
    display_name: &'a str,
    admin: bool,
}

async fn prepare_user(
    tx: &mut Transaction<'_, Postgres>,
    mode: RegistrationMode,
    existing: Option<ExistingLogin>,
    invite_code: Option<&str>,
    login: LoginAttempt<'_>,
) -> Result<PreparedUser, AppError> {
    if let Some(existing) = existing {
        if existing.erased {
            return Err(AppError::Erased);
        }
        if login.admin {
            access::ensure_admin_role(tx, existing.learner_id).await?;
            ensure_login_role(tx, existing.learner_id, login.kind, login.identifier).await?;
            return Ok(PreparedUser::Active(existing.learner_id));
        }
        let decision = access::decide_access(
            tx,
            mode,
            Some((existing.learner_id, existing.status)),
            invite_code,
        )
        .await?;
        return match decision {
            AccessDecision::Active => {
                ensure_login_role(tx, existing.learner_id, login.kind, login.identifier).await?;
                Ok(PreparedUser::Active(existing.learner_id))
            }
            AccessDecision::Pending => Err(AppError::PendingApproval),
        };
    }

    if login.admin {
        let learner_id = create_login_user(
            tx,
            login.kind,
            login.identifier,
            login.display_name,
            AccessStatus::Active,
        )
        .await?;
        access::ensure_admin_role(tx, learner_id).await?;
        return Ok(PreparedUser::Active(learner_id));
    }

    let decision = access::decide_access(tx, mode, None, invite_code).await?;
    let status = match decision {
        AccessDecision::Active => AccessStatus::Active,
        AccessDecision::Pending => AccessStatus::Pending,
    };
    let learner_id =
        create_login_user(tx, login.kind, login.identifier, login.display_name, status).await?;
    Ok(match decision {
        AccessDecision::Active => PreparedUser::Active(learner_id),
        AccessDecision::Pending => PreparedUser::Pending(learner_id),
    })
}

/// # Errors
/// `400` for an invalid email; `401` for a missing, expired, or reused code or
/// an exhausted failed-attempt window; `403` for an erased, pending, rejected,
/// or invite-gated account; `500` on database errors. A new user under closed
/// registration receives `202` with no session tokens.
pub async fn verify_code(
    State(state): State<AppState>,
    Json(payload): Json<VerifyCode>,
) -> Result<Response, AppError> {
    let email = normalize_email(&payload.email)?;
    if !valid_code(&payload.code) {
        return Err(AppError::Unauthorized);
    }
    let mut tx = state.pool.begin().await?;
    let row: Option<(Vec<u8>, i32)> = sqlx::query_as(
        "SELECT token_hash, attempts FROM login_tokens \
         WHERE email = $1 AND consumed_at IS NULL AND expires_at > now() \
         ORDER BY created_at DESC LIMIT 1 FOR UPDATE",
    )
    .bind(&email)
    .fetch_optional(&mut *tx)
    .await?;
    let Some((stored_hash, attempts)) = row else {
        return Err(AppError::Unauthorized);
    };
    let failed: i64 = sqlx::query_scalar(
        "SELECT COALESCE(SUM(attempts), 0) FROM login_tokens \
         WHERE email = $1 AND created_at > now() - $2 * interval '1 second'",
    )
    .bind(&email)
    .bind(HOUR_SECONDS)
    .fetch_one(&mut *tx)
    .await?;
    // 401, not 429: a distinct status would tell an attacker the cap was hit.
    if failed >= FAILED_ATTEMPTS_PER_EMAIL_PER_HOUR {
        return Err(AppError::Unauthorized);
    }
    if !bool::from(
        stored_hash
            .as_slice()
            .ct_eq(code_hash(&email, &payload.code).as_slice()),
    ) {
        let next = attempts.saturating_add(1);
        if next >= MAX_CODE_ATTEMPTS {
            sqlx::query(
                "UPDATE login_tokens SET attempts = $2, consumed_at = now() \
                 WHERE token_hash = $1",
            )
            .bind(&stored_hash)
            .bind(next)
            .execute(&mut *tx)
            .await?;
        } else {
            sqlx::query("UPDATE login_tokens SET attempts = $2 WHERE token_hash = $1")
                .bind(&stored_hash)
                .bind(next)
                .execute(&mut *tx)
                .await?;
        }
        tx.commit().await?;
        return Err(AppError::Unauthorized);
    }

    sqlx::query("UPDATE login_tokens SET consumed_at = now() WHERE token_hash = $1")
        .bind(&stored_hash)
        .execute(&mut *tx)
        .await?;

    let existing = find_login(&mut tx, "email", &email).await?;
    let prepared = prepare_user(
        &mut tx,
        state.config.registration_mode,
        existing,
        payload.invite_code.as_deref(),
        LoginAttempt {
            kind: "email",
            identifier: &email,
            display_name: display_name(&email),
            admin: is_bootstrap_admin(&state, "email", &email),
        },
    )
    .await?;
    match prepared {
        PreparedUser::Active(learner_id) => {
            let tokens = issue_session(&mut tx, learner_id).await?;
            tx.commit().await?;
            Ok(Json(tokens).into_response())
        }
        PreparedUser::Pending(learner_id) => {
            tx.commit().await?;
            notify_pending(
                &*state.telegram,
                state.config.admin_telegram_chat_id,
                learner_id,
                &email,
            )
            .await;
            Ok((
                StatusCode::ACCEPTED,
                Json(PendingApprovalResponse {
                    status: "pending_approval",
                    learner_id,
                }),
            )
                .into_response())
        }
    }
}

fn hmac_sha256(key: &[u8], message: &[u8]) -> [u8; 32] {
    let mut key_block = [0u8; 64];
    if key.len() > 64 {
        let digest = Sha256::digest(key);
        key_block[..32].copy_from_slice(&digest);
    } else {
        key_block[..key.len()].copy_from_slice(key);
    }
    let mut inner_pad = [0u8; 64];
    let mut outer_pad = [0u8; 64];
    for ((inner, outer), byte) in inner_pad
        .iter_mut()
        .zip(outer_pad.iter_mut())
        .zip(key_block.iter())
    {
        *inner = byte ^ 0x36;
        *outer = byte ^ 0x5c;
    }
    let mut inner = Sha256::new();
    inner.update(inner_pad);
    inner.update(message);
    let inner_hash = inner.finalize();
    let mut outer = Sha256::new();
    outer.update(outer_pad);
    outer.update(inner_hash);
    outer.finalize().into()
}

fn decode_hex(value: &str) -> Option<Vec<u8>> {
    if !value.len().is_multiple_of(2) {
        return None;
    }
    let mut decoded = Vec::with_capacity(value.len() / 2);
    for chunk in value.as_bytes().as_chunks::<2>().0 {
        decoded.push(u8::from_str_radix(std::str::from_utf8(chunk).ok()?, 16).ok()?);
    }
    Some(decoded)
}

fn telegram_data_check(login: &TelegramLogin) -> String {
    let mut fields: Vec<(&str, String)> = vec![
        ("auth_date", login.auth_date.to_string()),
        ("first_name", login.first_name.clone()),
        ("id", login.id.to_string()),
    ];
    if let Some(last_name) = &login.last_name {
        fields.push(("last_name", last_name.clone()));
    }
    if let Some(photo_url) = &login.photo_url {
        fields.push(("photo_url", photo_url.clone()));
    }
    if let Some(username) = &login.username {
        fields.push(("username", username.clone()));
    }
    fields.sort_by(|left, right| left.0.cmp(right.0));
    fields
        .into_iter()
        .map(|(key, value)| format!("{key}={value}"))
        .collect::<Vec<_>>()
        .join("\n")
}

fn unix_seconds() -> Result<i64, AppError> {
    let elapsed = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_err(AppError::internal)?;
    i64::try_from(elapsed.as_secs()).map_err(AppError::internal)
}

#[derive(Debug, Clone)]
struct TelegramIdentity {
    id: i64,
    first_name: String,
    last_name: Option<String>,
    username: Option<String>,
    auth_date: i64,
}

fn identity_from_login(login: &TelegramLogin) -> TelegramIdentity {
    TelegramIdentity {
        id: login.id,
        first_name: login.first_name.clone(),
        last_name: login.last_name.clone(),
        username: login.username.clone(),
        auth_date: login.auth_date,
    }
}

fn optional_telegram_text(value: Option<&serde_json::Value>) -> Option<String> {
    value
        .and_then(serde_json::Value::as_str)
        .map(str::trim)
        .filter(|text| !text.is_empty())
        .map(str::to_owned)
}

/// Verify a Telegram Mini App `initData` string. The `WebApp` HMAC secret is
/// `HMAC-SHA256("WebAppData", bot_token)`, not the Login Widget's
/// `SHA-256(bot_token)` secret; mixing them rejects every Mini App sign-in.
fn verified_web_app_identity(init_data: &str, token: &str) -> Result<TelegramIdentity, AppError> {
    if init_data.len() > 8_192 {
        return Err(AppError::BadRequest(
            "telegram init data is too large".into(),
        ));
    }
    let pairs: Vec<(String, String)> = form_urlencoded::parse(init_data.as_bytes())
        .map(|(key, value)| (key.into_owned(), value.into_owned()))
        .collect();
    let hash = pairs
        .iter()
        .find(|(key, _)| key == "hash")
        .map(|(_, value)| value.as_str())
        .filter(|value| value.len() == 64 && value.bytes().all(|byte| byte.is_ascii_hexdigit()))
        .ok_or(AppError::Unauthorized)?;
    let mut fields: Vec<&(String, String)> = pairs
        .iter()
        .filter(|(key, _)| key != "hash" && key != "signature")
        .collect();
    fields.sort_by(|left, right| left.0.cmp(&right.0));
    let data_check = fields
        .iter()
        .map(|(key, value)| format!("{key}={value}"))
        .collect::<Vec<_>>()
        .join("\n");
    let secret = hmac_sha256(b"WebAppData", token.as_bytes());
    let expected = hmac_sha256(&secret, data_check.as_bytes());
    let received = decode_hex(hash).ok_or(AppError::Unauthorized)?;
    if !bool::from(expected.as_slice().ct_eq(received.as_slice())) {
        return Err(AppError::Unauthorized);
    }
    let field = |name: &str| {
        pairs
            .iter()
            .find(|(key, _)| key == name)
            .map(|(_, value)| value.as_str())
    };
    let auth_date = field("auth_date")
        .and_then(|value| value.parse::<i64>().ok())
        .ok_or(AppError::Unauthorized)?;
    let user: serde_json::Value =
        serde_json::from_str(field("user").ok_or(AppError::Unauthorized)?)
            .map_err(|_| AppError::Unauthorized)?;
    if !user.is_object() {
        return Err(AppError::Unauthorized);
    }
    let id = user
        .get("id")
        .and_then(serde_json::Value::as_i64)
        .filter(|id| *id > 0)
        .ok_or(AppError::Unauthorized)?;
    let first_name = user
        .get("first_name")
        .and_then(serde_json::Value::as_str)
        .map(str::trim)
        .filter(|name| !name.is_empty())
        .ok_or(AppError::Unauthorized)?
        .to_owned();
    Ok(TelegramIdentity {
        id,
        first_name,
        last_name: optional_telegram_text(user.get("last_name")),
        username: optional_telegram_text(user.get("username")),
        auth_date,
    })
}

fn telegram_name(first_name: &str, last_name: Option<&str>, username: Option<&str>) -> String {
    let mut name = first_name.trim().to_owned();
    if let Some(last_name) = last_name.map(str::trim)
        && !last_name.is_empty()
    {
        if !name.is_empty() {
            name.push(' ');
        }
        name.push_str(last_name);
    }
    if !name.is_empty() {
        return name;
    }
    username
        .map(str::trim)
        .filter(|username| !username.is_empty())
        .map_or_else(|| "Telegram".into(), str::to_owned)
}

fn identity_display_name(identity: &TelegramIdentity) -> String {
    telegram_name(
        &identity.first_name,
        identity.last_name.as_deref(),
        identity.username.as_deref(),
    )
}

/// # Errors
/// `400` for an invalid Telegram identity; `401` for a bad signature or stale
/// `auth_date`; `403` for an erased, pending, rejected, or invite-gated
/// account; `503` when Telegram login is not configured.
pub async fn telegram(
    State(state): State<AppState>,
    Json(payload): Json<TelegramLogin>,
) -> Result<Response, AppError> {
    let token = state
        .config
        .telegram_bot_token
        .as_deref()
        .filter(|token| !token.is_empty())
        .ok_or(AppError::ServiceUnavailable)?;
    let init_data = payload
        .init_data
        .as_deref()
        .map(str::trim)
        .filter(|data| !data.is_empty());
    let identity = if let Some(init_data) = init_data {
        verified_web_app_identity(init_data, token)?
    } else {
        if payload.id <= 0 || payload.first_name.trim().is_empty() {
            return Err(AppError::BadRequest("invalid telegram identity".into()));
        }
        let secret = Sha256::digest(token.as_bytes());
        let expected = hmac_sha256(&secret, telegram_data_check(&payload).as_bytes());
        let received = decode_hex(&payload.hash).ok_or(AppError::Unauthorized)?;
        if !bool::from(expected.as_slice().ct_eq(received.as_slice())) {
            return Err(AppError::Unauthorized);
        }
        identity_from_login(&payload)
    };
    let now = unix_seconds()?;
    // Mini App sessions can stay open for a day; the Login Widget return is
    // short-lived. Telegram's own guidance is a freshness check, not a fixed
    // five-minute window shared by both flows.
    let max_age = if init_data.is_some() { 86_400 } else { 300 };
    if now.saturating_sub(identity.auth_date) > max_age {
        return Err(AppError::Unauthorized);
    }

    let identifier = identity.id.to_string();
    let display_name = identity_display_name(&identity);
    let mut tx = state.pool.begin().await?;
    let existing = find_login(&mut tx, "telegram", &identifier).await?;
    let prepared = prepare_user(
        &mut tx,
        state.config.registration_mode,
        existing,
        payload.invite_code.as_deref(),
        LoginAttempt {
            kind: "telegram",
            identifier: &identifier,
            display_name: &display_name,
            admin: is_bootstrap_admin(&state, "telegram", &identifier),
        },
    )
    .await?;
    match prepared {
        PreparedUser::Active(learner_id) => {
            let tokens = issue_session(&mut tx, learner_id).await?;
            tx.commit().await?;
            Ok(Json(tokens).into_response())
        }
        PreparedUser::Pending(learner_id) => {
            tx.commit().await?;
            notify_pending(
                &*state.telegram,
                state.config.admin_telegram_chat_id,
                learner_id,
                &display_name,
            )
            .await;
            Ok((
                StatusCode::ACCEPTED,
                Json(PendingApprovalResponse {
                    status: "pending_approval",
                    learner_id,
                }),
            )
                .into_response())
        }
    }
}

/// # Errors
/// `401` for an invalid, revoked, or expired refresh token; `403` for an
/// erased or non-active account; `500` on database errors.
pub async fn refresh(
    State(state): State<AppState>,
    Json(payload): Json<Refresh>,
) -> Result<Json<AuthTokens>, AppError> {
    if payload.refresh_token.trim().is_empty() {
        return Err(AppError::Unauthorized);
    }
    let mut tx = state.pool.begin().await?;
    let row: Option<(Uuid, Uuid, String, bool)> = sqlx::query_as(
        "SELECT s.id, s.user_id, u.access_status, \
         EXISTS(SELECT 1 FROM erasures e WHERE e.learner_id = s.user_id) \
         FROM auth_sessions s JOIN users u ON u.id = s.user_id \
         WHERE s.refresh_token_hash = $1 AND s.revoked_at IS NULL \
         AND s.refresh_expires_at > now() FOR UPDATE",
    )
    .bind(token_hash(payload.refresh_token.trim()))
    .fetch_optional(&mut *tx)
    .await?;
    let Some((session_id, learner_id, access_status, erased)) = row else {
        return Err(AppError::Unauthorized);
    };
    if erased {
        sqlx::query("UPDATE auth_sessions SET revoked_at = now() WHERE id = $1")
            .bind(session_id)
            .execute(&mut *tx)
            .await?;
        tx.commit().await?;
        return Err(AppError::Erased);
    }
    match AccessStatus::parse(&access_status) {
        Some(AccessStatus::Active) => {}
        Some(AccessStatus::Pending) => return Err(AppError::PendingApproval),
        Some(AccessStatus::Rejected) => return Err(AppError::AccessRejected),
        None => return Err(AppError::internal("unknown access_status")),
    }

    let access_token = random_token();
    let refresh_token = random_token();
    sqlx::query(
        "UPDATE auth_sessions SET access_token_hash = $2, refresh_token_hash = $3, \
         access_expires_at = now() + interval '15 minutes', \
         refresh_expires_at = now() + interval '90 days', updated_at = now() \
         WHERE id = $1",
    )
    .bind(session_id)
    .bind(token_hash(&access_token))
    .bind(token_hash(&refresh_token))
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(Json(AuthTokens {
        access_token,
        refresh_token,
        learner_id,
        expires_in: ACCESS_TTL_SECONDS,
    }))
}

/// # Errors
/// `400` if the token is empty; `500` on database errors.
pub async fn logout(
    State(state): State<AppState>,
    Json(payload): Json<Refresh>,
) -> Result<Json<LogoutResponse>, AppError> {
    if payload.refresh_token.trim().is_empty() {
        return Err(AppError::BadRequest("refresh_token required".into()));
    }
    sqlx::query(
        "UPDATE auth_sessions SET revoked_at = now(), updated_at = now() \
         WHERE refresh_token_hash = $1 AND revoked_at IS NULL",
    )
    .bind(token_hash(payload.refresh_token.trim()))
    .execute(&state.pool)
    .await?;
    Ok(Json(LogoutResponse { logged_out: true }))
}

/// The authenticated learner. The access token is opaque; only its SHA-256 is
/// stored in `auth_sessions`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct AuthenticatedLearner {
    pub learner_id: LearnerId,
    pub session_id: Option<Uuid>,
    pub erased: bool,
}

fn bearer_token(parts: &Parts) -> Result<&str, AppError> {
    let value = parts
        .headers
        .get(AUTHORIZATION)
        .and_then(|value| value.to_str().ok())
        .ok_or(AppError::Unauthorized)?;
    let (scheme, token) = value.split_once(' ').ok_or(AppError::Unauthorized)?;
    if scheme.eq_ignore_ascii_case("Bearer") && !token.is_empty() {
        Ok(token)
    } else {
        Err(AppError::Unauthorized)
    }
}

impl FromRequestParts<AppState> for AuthenticatedLearner {
    type Rejection = AppError;

    async fn from_request_parts(
        parts: &mut Parts,
        state: &AppState,
    ) -> Result<Self, Self::Rejection> {
        let token = bearer_token(parts)?;
        let session: Option<(Uuid, Uuid, String, bool)> = sqlx::query_as(
            "SELECT s.id, s.user_id, u.access_status, \
             EXISTS(SELECT 1 FROM erasures e WHERE e.learner_id = s.user_id) \
             FROM auth_sessions s JOIN users u ON u.id = s.user_id \
             WHERE s.access_token_hash = $1 AND s.revoked_at IS NULL \
             AND s.access_expires_at > now()",
        )
        .bind(token_hash(token))
        .fetch_optional(&state.pool)
        .await?;
        if let Some((session_id, learner_id, access_status, erased)) = session {
            if erased {
                return Ok(Self {
                    learner_id: LearnerId(learner_id),
                    session_id: Some(session_id),
                    erased: true,
                });
            }
            match AccessStatus::parse(&access_status) {
                Some(AccessStatus::Active) => {
                    return Ok(Self {
                        learner_id: LearnerId(learner_id),
                        session_id: Some(session_id),
                        erased: false,
                    });
                }
                Some(AccessStatus::Pending) => return Err(AppError::PendingApproval),
                Some(AccessStatus::Rejected) => return Err(AppError::AccessRejected),
                None => return Err(AppError::internal("unknown access_status")),
            }
        }

        if state.config.allow_header_learner_id
            && let Ok(learner_id) = Uuid::parse_str(token)
        {
            let (exists, erased, access_status): (bool, bool, Option<String>) = sqlx::query_as(
                "SELECT EXISTS(SELECT 1 FROM users WHERE id = $1), \
                 EXISTS(SELECT 1 FROM erasures WHERE learner_id = $1), \
                 (SELECT access_status FROM users WHERE id = $1)",
            )
            .bind(learner_id)
            .fetch_one(&state.pool)
            .await?;
            if exists {
                if erased {
                    return Ok(Self {
                        learner_id: LearnerId(learner_id),
                        session_id: None,
                        erased: true,
                    });
                }
                return match access_status.as_deref().and_then(AccessStatus::parse) {
                    Some(AccessStatus::Active) => Ok(Self {
                        learner_id: LearnerId(learner_id),
                        session_id: None,
                        erased: false,
                    }),
                    Some(AccessStatus::Pending) => Err(AppError::PendingApproval),
                    Some(AccessStatus::Rejected) => Err(AppError::AccessRejected),
                    None => Err(AppError::internal("unknown access_status")),
                };
            }
        }
        Err(AppError::Unauthorized)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sign_in_email_is_localized() {
        let (subject, body) = login_email(EmailLang::En, "123456");
        assert!(subject.contains("refl"));
        assert!(body.contains("123456"));
        assert!(body.contains("10 minutes"));

        let (subject, body) = login_email(EmailLang::Ru, "654321");
        assert!(subject.contains("refl"));
        assert!(body.contains("654321"));
        assert!(body.contains("10 минут"));

        let (subject, body) = login_email(EmailLang::Uz, "000111");
        assert!(subject.contains("refl"));
        assert!(body.contains("000111"));
        assert!(body.contains("10 daqiqa"));
    }

    #[test]
    fn request_language_falls_back_to_english() {
        assert_eq!(EmailLang::from_request(Some("ru-RU")), EmailLang::Ru);
        assert_eq!(EmailLang::from_request(Some("uz_UZ")), EmailLang::Uz);
        assert_eq!(EmailLang::from_request(Some("de")), EmailLang::En);
        assert_eq!(EmailLang::from_request(None), EmailLang::En);
    }
}
