//! Email-code, token lifecycle and erasure tests against a throwaway
//! PostgreSQL cluster.

use std::path::PathBuf;
use std::process::Command;
use std::sync::Arc;

use axum::Router;
use axum::body::{Body, to_bytes};
use axum::http::{Request, StatusCode, header};
use refl_server::MIGRATOR;
use refl_server::access::{MockTelegramGateway, RegistrationMode};
use refl_server::routes::{AppState, Config, router};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};
use sqlx::migrate::Migrator;
use sqlx::postgres::{PgConnectOptions, PgPoolOptions};
use sqlx::{Executor, PgPool};
use tower::ServiceExt;
use uuid::Uuid;

struct Cluster {
    dir: PathBuf,
}

fn run(cmd: &mut Command) {
    let out = cmd.output().unwrap_or_else(|e| panic!("{cmd:?}: {e}"));
    assert!(
        out.status.success(),
        "{cmd:?} failed:\n{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
}

impl Cluster {
    fn start() -> Self {
        let dir = std::env::temp_dir().join(format!("refl-pg-auth-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let data = dir.join("data");
        run(Command::new("initdb")
            .arg("--pgdata")
            .arg(&data)
            .args(["--username", "postgres", "--auth", "trust", "--no-sync"])
            .args(["--encoding", "UTF8", "--locale", "C"]));
        run(Command::new("pg_ctl")
            .arg("--pgdata")
            .arg(&data)
            .arg("--log")
            .arg(dir.join("log"))
            .arg("--options")
            .arg(format!(
                "-k {} -c listen_addresses= -c fsync=off",
                dir.display()
            ))
            .args(["--wait", "start"]));
        Self { dir }
    }

    fn options(&self, db: &str) -> PgConnectOptions {
        PgConnectOptions::new()
            .socket(&self.dir)
            .username("postgres")
            .database(db)
    }

    async fn fresh_db(&self, name: &str) -> PgPool {
        let admin = PgPoolOptions::new()
            .max_connections(1)
            .connect_with(self.options("postgres"))
            .await
            .unwrap();
        admin
            .execute(format!("CREATE DATABASE {name}").as_str())
            .await
            .unwrap();
        admin.close().await;
        PgPoolOptions::new()
            .max_connections(4)
            .connect_with(self.options(name))
            .await
            .unwrap()
    }
}

impl Drop for Cluster {
    fn drop(&mut self) {
        let _ = Command::new("pg_ctl")
            .arg("--pgdata")
            .arg(self.dir.join("data"))
            .args(["--mode", "immediate", "stop"])
            .output();
        let _ = std::fs::remove_dir_all(&self.dir);
    }
}

async fn migrated(c: &Cluster, name: &str) -> PgPool {
    let db = c.fresh_db(name).await;
    MIGRATOR.run(&db).await.unwrap();
    db
}

fn test_app(pool: PgPool, dev_auth: bool) -> Router {
    router(AppState {
        pool,
        config: Config {
            allow_header_learner_id: false,
            dev_auth,
            registration_mode: RegistrationMode::Open,
            telegram_bot_token: None,
            admin_telegram_chat_id: None,
            admin_email: None,
            admin_telegram_id: None,
            min_core_version: "0.0.0".into(),
            smtp: None,
        },
        telegram: Arc::new(MockTelegramGateway::default()),
    })
}

/// A deployment with the Telegram bot configured, for the signature checks.
fn telegram_app(pool: PgPool) -> Router {
    router(AppState {
        pool,
        config: Config {
            allow_header_learner_id: false,
            dev_auth: false,
            registration_mode: RegistrationMode::Open,
            telegram_bot_token: Some("123:test".into()),
            admin_telegram_chat_id: None,
            admin_email: None,
            admin_telegram_id: None,
            min_core_version: "0.0.0".into(),
            smtp: None,
        },
        telegram: Arc::new(MockTelegramGateway::default()),
    })
}

/// The operator command runs against a closed deployment with one bootstrap
/// admin, like the pilot host.
fn operator_app(pool: PgPool) -> Router {
    router(AppState {
        pool,
        config: Config {
            allow_header_learner_id: false,
            dev_auth: false,
            registration_mode: RegistrationMode::Closed,
            telegram_bot_token: None,
            admin_telegram_chat_id: None,
            admin_email: Some("admin@example.com".into()),
            admin_telegram_id: None,
            min_core_version: "0.0.0".into(),
            smtp: None,
        },
        telegram: Arc::new(MockTelegramGateway::default()),
    })
}

fn database_url(c: &Cluster, db: &str) -> String {
    format!(
        "postgres://postgres@localhost/{db}?host={}",
        c.dir.display()
    )
}

fn operator_login_code(c: &Cluster, db: &str, email: &str) -> (String, String) {
    let output = Command::new(env!("CARGO_BIN_EXE_refl-server"))
        .args(["login-code", email])
        .env("DATABASE_URL", database_url(c, db))
        .env_remove("RUST_LOG")
        .output()
        .unwrap();
    assert!(
        output.status.success(),
        "login-code failed:\n{}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
    (
        String::from_utf8(output.stdout).unwrap(),
        String::from_utf8(output.stderr).unwrap(),
    )
}

async fn post(app: Router, uri: &str, body: Value, token: Option<&str>) -> (StatusCode, Value) {
    let mut builder = Request::builder()
        .method("POST")
        .uri(uri)
        .header(header::CONTENT_TYPE, "application/json");
    if let Some(token) = token {
        builder = builder.header(header::AUTHORIZATION, format!("Bearer {token}"));
    }
    let request = builder.body(Body::from(body.to_string())).unwrap();
    let response = app.oneshot(request).await.unwrap();
    let status = response.status();
    let bytes = to_bytes(response.into_body(), usize::MAX).await.unwrap();
    (status, serde_json::from_slice(&bytes).unwrap())
}

async fn get(app: Router, uri: &str, token: Option<&str>) -> (StatusCode, Value) {
    let mut builder = Request::builder().method("GET").uri(uri);
    if let Some(token) = token {
        builder = builder.header(header::AUTHORIZATION, format!("Bearer {token}"));
    }
    let request = builder.body(Body::empty()).unwrap();
    let response = app.oneshot(request).await.unwrap();
    let status = response.status();
    let bytes = to_bytes(response.into_body(), usize::MAX).await.unwrap();
    (status, serde_json::from_slice(&bytes).unwrap())
}

async fn request_code(app: &Router, email: &str) -> (StatusCode, Value) {
    post(
        app.clone(),
        "/v1/auth/request-code",
        json!({ "email": email }),
        None,
    )
    .await
}

async fn verify_code(app: &Router, email: &str, code: &str) -> (StatusCode, Value) {
    post(
        app.clone(),
        "/v1/auth/verify-code",
        json!({ "email": email, "code": code }),
        None,
    )
    .await
}

async fn login(app: &Router, email: &str) -> (Uuid, String, String) {
    let (status, body) = request_code(app, email).await;
    assert_eq!(status, StatusCode::OK);
    let code = body["code"].as_str().unwrap();
    let (status, body) = verify_code(app, email, code).await;
    assert_eq!(status, StatusCode::OK);
    let learner = Uuid::parse_str(body["learner_id"].as_str().unwrap()).unwrap();
    let access = body["access_token"].as_str().unwrap().to_owned();
    let refresh = body["refresh_token"].as_str().unwrap().to_owned();
    (learner, access, refresh)
}

fn sync_body(learner: Uuid) -> Value {
    json!({
        "learner_id": learner,
        "core_version": "0.0.0",
        "content_version": "test",
        "cursor": 0,
        "events": [],
    })
}

fn token_hash(token: &str) -> Vec<u8> {
    Sha256::digest(token.as_bytes()).to_vec()
}

async fn full_flow_and_logout(c: &Cluster) {
    let db = migrated(c, "auth_flow").await;
    let app = test_app(db.clone(), true);
    let (learner, access, refresh) = login(&app, "flow@example.com").await;

    let role: String = sqlx::query_scalar("SELECT role FROM user_roles WHERE user_id = $1")
        .bind(learner)
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(role, "learner");

    sqlx::query(
        "UPDATE auth_sessions SET refresh_expires_at = now() + interval '1 day' \
         WHERE refresh_token_hash = $1",
    )
    .bind(token_hash(&refresh))
    .execute(&db)
    .await
    .unwrap();
    let (status, body) = post(app.clone(), "/v1/sync", sync_body(learner), Some(&access)).await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["accepted"], json!([]));
    let rolling: bool = sqlx::query_scalar(
        "SELECT refresh_expires_at > now() + interval '89 days' \
         FROM auth_sessions WHERE refresh_token_hash = $1",
    )
    .bind(token_hash(&refresh))
    .fetch_one(&db)
    .await
    .unwrap();
    assert!(rolling, "sync did not extend the refresh window");

    let (status, body) = post(
        app.clone(),
        "/v1/auth/logout",
        json!({ "refresh_token": refresh.clone() }),
        None,
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["logged_out"], json!(true));
    let (status, _) = post(
        app,
        "/v1/auth/refresh",
        json!({ "refresh_token": refresh }),
        None,
    )
    .await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    db.close().await;
}

async fn code_rejections(c: &Cluster) {
    let db = migrated(c, "auth_codes").await;
    let app = test_app(db.clone(), true);
    let email = "codes@example.com";

    let (status, body) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::OK);
    let code = body["code"].as_str().unwrap().to_owned();
    assert_eq!(code.len(), 6);
    assert!(code.bytes().all(|byte| byte.is_ascii_digit()));

    let (status, _) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::TOO_MANY_REQUESTS);

    let wrong = if code == "000000" { "999999" } else { "000000" };
    let (status, _) = verify_code(&app, email, wrong).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    let (status, _) = verify_code(&app, email, &code).await;
    assert_eq!(status, StatusCode::OK);
    let (status, _) = verify_code(&app, email, &code).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);

    let expired_email = "expired@example.com";
    let (status, body) = request_code(&app, expired_email).await;
    assert_eq!(status, StatusCode::OK);
    let expired_code = body["code"].as_str().unwrap().to_owned();
    sqlx::query(
        "UPDATE login_tokens SET created_at = now() - interval '20 minutes', \
         expires_at = now() - interval '10 minutes' WHERE email = $1",
    )
    .bind(expired_email)
    .execute(&db)
    .await
    .unwrap();
    let (status, _) = verify_code(&app, expired_email, &expired_code).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    db.close().await;
}

async fn brute_force_is_bounded(c: &Cluster) {
    let db = migrated(c, "auth_brute_force").await;
    let app = test_app(db.clone(), true);
    let email = "brute@example.com";

    let (status, body) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::OK);
    let first = body["code"].as_str().unwrap().to_owned();
    let wrong = if first == "000000" {
        "999999"
    } else {
        "000000"
    };
    for _ in 0..5 {
        let (status, _) = verify_code(&app, email, wrong).await;
        assert_eq!(status, StatusCode::UNAUTHORIZED);
    }
    // The five wrong guesses consumed the code; the cooldown counts it anyway.
    let (status, _) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::TOO_MANY_REQUESTS);

    sqlx::query(
        "UPDATE login_tokens SET created_at = now() - interval '61 seconds' \
         WHERE email = $1",
    )
    .bind(email)
    .execute(&db)
    .await
    .unwrap();
    let (status, body) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::OK);
    let second = body["code"].as_str().unwrap().to_owned();
    let wrong = if second == "000000" {
        "999999"
    } else {
        "000000"
    };
    for _ in 0..5 {
        let (status, _) = verify_code(&app, email, wrong).await;
        assert_eq!(status, StatusCode::UNAUTHORIZED);
    }
    sqlx::query(
        "UPDATE login_tokens SET created_at = now() - interval '61 seconds' \
         WHERE email = $1",
    )
    .bind(email)
    .execute(&db)
    .await
    .unwrap();
    // Ten wrong attempts in the hour: the next code is refused, and so is the
    // right code of the consumed one.
    let (status, _) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::TOO_MANY_REQUESTS);
    let (status, _) = verify_code(&app, email, &second).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    db.close().await;
}

async fn cooldown_counts_consumed_codes(c: &Cluster) {
    let db = migrated(c, "auth_cooldown_consumed").await;
    let app = test_app(db.clone(), true);
    let email = "consumed@example.com";

    let _ = login(&app, email).await;
    let (status, _) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::TOO_MANY_REQUESTS);
    db.close().await;
}

async fn hourly_and_daily_caps(c: &Cluster) {
    let db = migrated(c, "auth_code_caps").await;
    let app = test_app(db.clone(), true);
    let email = "caps@example.com";

    // Five codes inside the hour: the sixth is refused even though the 60 s
    // cooldown has passed every time.
    for _ in 0..5 {
        let (status, _) = request_code(&app, email).await;
        assert_eq!(status, StatusCode::OK);
        sqlx::query(
            "UPDATE login_tokens SET created_at = now() - interval '61 seconds' \
             WHERE email = $1",
        )
        .bind(email)
        .execute(&db)
        .await
        .unwrap();
    }
    let (status, _) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::TOO_MANY_REQUESTS);

    // Move the five codes out of the hourly window; the daily one still holds
    // after five more.
    sqlx::query(
        "UPDATE login_tokens SET created_at = now() - interval '2 hours' \
         WHERE email = $1",
    )
    .bind(email)
    .execute(&db)
    .await
    .unwrap();
    for _ in 0..5 {
        let (status, _) = request_code(&app, email).await;
        assert_eq!(status, StatusCode::OK);
        sqlx::query(
            "UPDATE login_tokens SET created_at = now() - interval '2 hours' \
             WHERE email = $1",
        )
        .bind(email)
        .execute(&db)
        .await
        .unwrap();
    }
    let (status, _) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::TOO_MANY_REQUESTS);
    db.close().await;
}

async fn global_cap(c: &Cluster) {
    let db = migrated(c, "auth_global_cap").await;
    let app = test_app(db.clone(), true);

    sqlx::query(
        "INSERT INTO login_tokens (token_hash, email, expires_at) \
         SELECT decode(md5(g::text), 'hex'), 'other' || g || '@example.com', \
         now() + interval '10 minutes' FROM generate_series(1, 100) AS g",
    )
    .execute(&db)
    .await
    .unwrap();
    let (status, _) = request_code(&app, "global@example.com").await;
    assert_eq!(status, StatusCode::TOO_MANY_REQUESTS);
    db.close().await;
}

async fn new_code_supersedes_old(c: &Cluster) {
    let db = migrated(c, "auth_supersede").await;
    let app = test_app(db.clone(), true);
    let email = "supersede@example.com";

    let (status, body) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::OK);
    let first = body["code"].as_str().unwrap().to_owned();
    sqlx::query(
        "UPDATE login_tokens SET created_at = now() - interval '61 seconds' \
         WHERE email = $1",
    )
    .bind(email)
    .execute(&db)
    .await
    .unwrap();
    let (status, body) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::OK);
    let second = body["code"].as_str().unwrap().to_owned();

    let rows: i64 = sqlx::query_scalar("SELECT count(*) FROM login_tokens WHERE email = $1")
        .bind(email)
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(rows, 2, "the old code row must be kept for the limits");
    let (status, _) = verify_code(&app, email, &first).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    let (status, _) = verify_code(&app, email, &second).await;
    assert_eq!(status, StatusCode::OK);
    db.close().await;
}

async fn old_rows_are_purged(c: &Cluster) {
    let db = migrated(c, "auth_purge").await;
    let app = test_app(db.clone(), true);

    sqlx::query(
        "INSERT INTO login_tokens (token_hash, email, created_at, expires_at) \
         VALUES (decode(md5('old'), 'hex'), 'stale@example.com', \
         now() - interval '25 hours', now() - interval '24 hours')",
    )
    .execute(&db)
    .await
    .unwrap();
    let (status, _) = request_code(&app, "fresh@example.com").await;
    assert_eq!(status, StatusCode::OK);
    let stale: i64 =
        sqlx::query_scalar("SELECT count(*) FROM login_tokens WHERE email = 'stale@example.com'")
            .fetch_one(&db)
            .await
            .unwrap();
    assert_eq!(stale, 0);
    db.close().await;
}

/// `token_hash` is SHA-256(email ":" code); with rows kept for a day, a
/// repeated code for one address must not collide on a row key.
async fn duplicate_code_hash_is_allowed(c: &Cluster) {
    let db = migrated(c, "auth_duplicate_hash").await;
    let app = test_app(db.clone(), true);
    let email = "duplicate@example.com";

    let (status, body) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::OK);
    let code = body["code"].as_str().unwrap().to_owned();
    sqlx::query(
        "INSERT INTO login_tokens (token_hash, email, created_at, expires_at, consumed_at) \
         SELECT token_hash, email, now() - interval '2 hours', \
         now() - interval '2 hours' + interval '10 minutes', \
         now() - interval '2 hours' \
         FROM login_tokens WHERE email = $1",
    )
    .bind(email)
    .execute(&db)
    .await
    .unwrap();
    let (status, _) = verify_code(&app, email, &code).await;
    assert_eq!(status, StatusCode::OK);
    db.close().await;
}

/// The production path: a database at 0020 (applied with the original file,
/// which keyed `login_tokens` by `token_hash`) upgrades to 0021, and an
/// existing code row gets an `id`. The full migrator then also checks that
/// 0001–0020 still have the checksums they were applied with.
async fn upgrade_from_0020_keys_rows_by_id(c: &Cluster) {
    let db = c.fresh_db("auth_upgrade_0021").await;
    let dir = c.dir.join("migrations-to-0020");
    std::fs::create_dir_all(&dir).unwrap();
    let source = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("migrations");
    for entry in std::fs::read_dir(&source).unwrap() {
        let path = entry.unwrap().path();
        let name = path.file_name().unwrap().to_str().unwrap().to_owned();
        let version: u32 = name[..4].parse().unwrap();
        if version <= 20 {
            std::fs::copy(&path, dir.join(&name)).unwrap();
        }
    }
    let to_0020 = Migrator::new(dir.as_path()).await.unwrap();
    to_0020.run(&db).await.unwrap();
    let applied: i64 = sqlx::query_scalar("SELECT max(version) FROM _sqlx_migrations")
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(applied, 20);
    sqlx::query(
        "INSERT INTO login_tokens (token_hash, email, created_at, expires_at) \
         VALUES ('old-hash', 'upgrade@example.com', now(), now() + interval '10 minutes')",
    )
    .execute(&db)
    .await
    .unwrap();

    MIGRATOR.run(&db).await.unwrap();
    let id: Option<i64> =
        sqlx::query_scalar("SELECT id FROM login_tokens WHERE token_hash = 'old-hash'")
            .fetch_one(&db)
            .await
            .unwrap();
    assert!(id.is_some(), "the existing row got an id");
    let asc: Option<String> =
        sqlx::query_scalar("SELECT to_regclass('login_tokens_email_created_asc')::text")
            .fetch_one(&db)
            .await
            .unwrap();
    assert_eq!(asc, None, "0021 drops the ASC email index");
    db.close().await;
}

async fn telegram_bad_hash_is_unauthorized(c: &Cluster) {
    let db = migrated(c, "auth_telegram_hash").await;
    let app = telegram_app(db.clone());

    // A non-hex Login Widget hash and a valid-hex one of the wrong length.
    for hash in ["not-hex", "abcd"] {
        let payload = json!({
            "id": 1,
            "first_name": "T",
            "auth_date": 0,
            "hash": hash,
        });
        let (status, _) = post(app.clone(), "/v1/auth/telegram", payload, None).await;
        assert_eq!(status, StatusCode::UNAUTHORIZED, "hash {hash:?}");
    }

    // The Mini App path decodes the hash from initData the same way.
    let mini_app = json!({
        "id": 1,
        "first_name": "T",
        "auth_date": 0,
        "hash": "abcd",
        "init_data": "auth_date=0&hash=not-hex",
    });
    let (status, _) = post(app, "/v1/auth/telegram", mini_app, None).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    db.close().await;
}

async fn access_expiry_and_refresh(c: &Cluster) {
    let db = migrated(c, "auth_refresh").await;
    let app = test_app(db.clone(), true);
    let (learner, access, refresh) = login(&app, "refresh@example.com").await;

    sqlx::query(
        "UPDATE auth_sessions SET created_at = now() - interval '20 minutes', \
         access_expires_at = now() - interval '1 second', \
         refresh_expires_at = now() + interval '1 day' WHERE access_token_hash = $1",
    )
    .bind(token_hash(&access))
    .execute(&db)
    .await
    .unwrap();
    let (status, _) = post(app.clone(), "/v1/sync", sync_body(learner), Some(&access)).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);

    let (status, body) = post(
        app.clone(),
        "/v1/auth/refresh",
        json!({ "refresh_token": refresh.clone() }),
        None,
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["expires_in"], json!(900));
    let new_access = body["access_token"].as_str().unwrap().to_owned();
    let new_refresh = body["refresh_token"].as_str().unwrap().to_owned();
    let rolling: bool = sqlx::query_scalar(
        "SELECT refresh_expires_at > now() + interval '89 days' \
         FROM auth_sessions WHERE refresh_token_hash = $1",
    )
    .bind(token_hash(&new_refresh))
    .fetch_one(&db)
    .await
    .unwrap();
    assert!(rolling);

    let (status, _) = post(
        app.clone(),
        "/v1/auth/refresh",
        json!({ "refresh_token": refresh }),
        None,
    )
    .await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    let (status, body) = post(app, "/v1/sync", sync_body(learner), Some(&new_access)).await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["accepted"], json!([]));
    db.close().await;
}

async fn non_dev_never_returns_code(c: &Cluster) {
    let db = migrated(c, "auth_non_dev").await;
    let app = test_app(db.clone(), false);
    let (status, body) = request_code(&app, "quiet@example.com").await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["sent"], json!(true));
    assert!(body.get("code").is_none(), "non-dev response leaked a code");
    db.close().await;
}

fn lesson_event(learner: Uuid) -> Value {
    json!({
        "schema_version": 2,
        "event_id": "01930000-0000-7000-8000-000000000001",
        "learner_id": learner,
        "session_id": null,
        "client_ts": 1_700_000_000_000_i64,
        "server_ts": null,
        "payload": { "type": "lesson_started", "lesson": "lesson.articles" },
    })
}

/// One note, one personal word and one book mark: private records that must
/// appear in the export and disappear on erase.
fn private_records(learner: Uuid) -> Vec<Value> {
    let note = "01930000-0000-7000-8000-000000000002";
    let word = "01930000-0000-7000-8000-000000000003";
    vec![
        json!({
            "schema_version": 2,
            "event_id": note,
            "learner_id": learner,
            "session_id": null,
            "client_ts": 1_700_000_001_000_i64,
            "server_ts": null,
            "payload": {
                "type": "note_saved",
                "note_id": note,
                "anchor": { "kind": "standalone" },
                "body": "mira keeps her first book",
            },
        }),
        json!({
            "schema_version": 2,
            "event_id": word,
            "learner_id": learner,
            "session_id": null,
            "client_ts": 1_700_000_002_000_i64,
            "server_ts": null,
            "payload": {
                "type": "custom_lexeme_created",
                "custom_id": word,
                "source": "own",
                "lemma": "mira",
                "definition_en": "a name",
                "gloss_uz": "ism",
                "gloss_ru": "имя",
                "examples": [],
                "collocations": [],
            },
        }),
        json!({
            "schema_version": 2,
            "event_id": "01930000-0000-7000-8000-000000000004",
            "learner_id": learner,
            "session_id": null,
            "client_ts": 1_700_000_003_000_i64,
            "server_ts": null,
            "payload": {
                "type": "book_mark_created",
                "mark_id": "01930000-0000-7000-8000-000000000005",
                "book_id": "book.first-day",
                "book_version": "a".repeat(64),
                "kind": "bookmark",
                "chapter_id": "chapter.first-day.1",
                "paragraph_id": "para.first-day.1.1",
                "sentence_id": "sentence.first-day.1.1.1",
                "start_token": 0,
                "end_token": 2,
                "quote_hash": "b".repeat(64),
            },
        }),
    ]
}

async fn export_and_erase_account(c: &Cluster) {
    let db = migrated(c, "auth_export_erase").await;
    let app = test_app(db.clone(), true);
    let email = "export@example.com";
    let (learner, access, _refresh) = login(&app, email).await;

    let mut sync = sync_body(learner);
    let mut events = vec![lesson_event(learner)];
    events.extend(private_records(learner));
    sync["events"] = json!(events);
    let (status, _) = post(app.clone(), "/v1/sync", sync, Some(&access)).await;
    assert_eq!(status, StatusCode::OK);

    let (status, profile) = get(app.clone(), "/v1/profile", Some(&access)).await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(profile["minor"], json!(false));
    assert_eq!(profile["chat"]["personal_messages"], json!(true));
    assert_eq!(profile["chat"]["team_chat"], json!(true));

    let (status, export) = get(app.clone(), "/v1/export", Some(&access)).await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(export["format"], json!("refl-export-v1"));
    assert_eq!(export["profile"]["learner_id"], json!(learner.to_string()));
    assert_eq!(export["login_methods"][0]["identifier"], json!(email));
    assert_eq!(export["events"].as_array().unwrap().len(), 4);
    let types: Vec<&str> = export["events"]
        .as_array()
        .unwrap()
        .iter()
        .map(|event| event["payload"]["type"].as_str().unwrap())
        .collect();
    assert_eq!(
        types,
        [
            "lesson_started",
            "note_saved",
            "custom_lexeme_created",
            "book_mark_created"
        ]
    );
    assert_eq!(
        export["events"][1]["payload"]["body"],
        json!("mira keeps her first book")
    );
    assert!(export.get("auth_sessions").is_none());

    let (status, erased) = post(app.clone(), "/v1/erase", json!({}), Some(&access)).await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(erased["erased"], json!(true));
    assert_eq!(erased["status"], json!("erased"));
    assert!(erased["erased_at"].as_i64().is_some());

    let users: i64 = sqlx::query_scalar("SELECT count(*) FROM users WHERE id = $1")
        .bind(learner)
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(users, 0);
    let methods: i64 = sqlx::query_scalar("SELECT count(*) FROM login_methods WHERE user_id = $1")
        .bind(learner)
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(methods, 0);
    let events: i64 = sqlx::query_scalar("SELECT count(*) FROM events WHERE learner_id = $1")
        .bind(learner)
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(events, 0);
    let tokens: i64 = sqlx::query_scalar("SELECT count(*) FROM login_tokens WHERE email = $1")
        .bind(email)
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(tokens, 0);
    let audit: Vec<Uuid> = sqlx::query_scalar("SELECT learner_id FROM erasures")
        .fetch_all(&db)
        .await
        .unwrap();
    assert_eq!(audit, [learner]);

    let (status, _) = get(app, "/v1/profile", Some(&access)).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    db.close().await;
}

/// Every column that references `users`, as `table.column`.
async fn user_references(db: &PgPool) -> Vec<(String, String)> {
    sqlx::query_as(
        "SELECT c.conrelid::regclass::text, a.attname::text FROM pg_constraint c \
         JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1] \
         WHERE c.contype = 'f' AND c.confrelid = 'users'::regclass ORDER BY 1, 2",
    )
    .fetch_all(db)
    .await
    .unwrap()
}

async fn rows_naming(db: &PgPool, table: &str, column: &str, user: Uuid) -> i64 {
    sqlx::query_scalar(&format!("SELECT count(*) FROM {table} WHERE {column} = $1"))
        .bind(user)
        .fetch_one(db)
        .await
        .unwrap()
}

/// Erasure must work for an account that has been used for everything, and
/// leave its id in no table. The list of tables comes from the schema: a new
/// reference to `users` fails here until the seed and `erase_account` know it.
async fn erase_leaves_no_reference_to_the_user(c: &Cluster) {
    let db = migrated(c, "auth_erase_everything").await;
    let app = test_app(db.clone(), true);
    let (learner, access, _) = login(&app, "everything@example.com").await;
    let (friend, _, _) = login(&app, "friend@example.com").await;
    let mut sync = sync_body(learner);
    sync["events"] = json!([lesson_event(learner)]);
    let (status, _) = post(app.clone(), "/v1/sync", sync, Some(&access)).await;
    assert_eq!(status, StatusCode::OK);
    db.execute(
        format!(
            "INSERT INTO login_methods (id, user_id, kind, identifier, verified_at) \
               VALUES (gen_random_uuid(), '{learner}', 'telegram', '4242', now()); \
             INSERT INTO invites (id, code_hash, created_by) \
               VALUES (gen_random_uuid(), repeat('a', 64), '{learner}'); \
             INSERT INTO model_snapshots \
               (learner_id, model_version, parameters, parameters_hash, state, last_event_id, fold_version) \
               VALUES ('{learner}', 'test', '{{}}', 'test', 'x', gen_random_uuid(), 'test'); \
             INSERT INTO user_roles VALUES ('{learner}', 'mentor'); \
             INSERT INTO mentor_links (mentor_id, learner_id, status) \
               VALUES ('{learner}', '{friend}', 'pending'), ('{friend}', '{learner}', 'pending'); \
             INSERT INTO teams (id, public_code, name, owner_id) \
               VALUES ('{learner}', '0123ABCD', 'team', '{learner}'); \
             INSERT INTO team_members (team_id, user_id, role) \
               VALUES ('{learner}', '{learner}', 'owner'), ('{learner}', '{friend}', 'member'); \
             INSERT INTO team_invites (token_hash, team_id, created_by) \
               VALUES ('x', '{learner}', '{learner}'); \
             INSERT INTO friend_requests (requester_id, addressee_id, status) \
               VALUES ('{learner}', '{friend}', 'pending'); \
             INSERT INTO blocks (blocker_id, blocked_id) \
               VALUES ('{learner}', '{friend}'), ('{friend}', '{learner}'); \
             INSERT INTO reports (id, reporter_id, reported_id, reason) \
               VALUES (gen_random_uuid(), '{learner}', '{friend}', 'r'), \
                      (gen_random_uuid(), '{friend}', '{learner}', 'r'); \
             INSERT INTO reports (id, reporter_id, reported_id, reason, status, resolved_by, resolved_at) \
               SELECT gen_random_uuid(), '{friend}', id, 'r', 'resolved', '{learner}', now() \
               FROM users WHERE id = '{learner}'; \
             INSERT INTO notification_channels (id, user_id, channel, target) \
               VALUES (gen_random_uuid(), '{learner}', 'push', '{{}}'); \
             INSERT INTO notification_preferences VALUES ('{learner}', 'daily_summary', 'push', true); \
             INSERT INTO notification_outbox (user_id, channel, kind, payload) \
               VALUES ('{learner}', 'push', 'daily_summary', '{{}}');"
        )
        .as_str(),
    )
    .await
    .unwrap();

    let references = user_references(&db).await;
    let mut unseeded = Vec::new();
    for (table, column) in &references {
        if rows_naming(&db, table, column, learner).await == 0 {
            // A friend request exists once per pair: only one side can be set.
            unseeded.push(format!("{table}.{column}"));
        }
    }
    assert_eq!(unseeded, ["friend_requests.addressee_id"]);

    let (status, body) = post(app.clone(), "/v1/erase", json!({}), Some(&access)).await;
    assert_eq!(status, StatusCode::OK, "{body}");
    for (table, column) in &references {
        assert_eq!(
            rows_naming(&db, table, column, learner).await,
            0,
            "{table}.{column}"
        );
    }
    assert_eq!(rows_naming(&db, "users", "id", learner).await, 0);
    assert_eq!(rows_naming(&db, "users", "id", friend).await, 1);
    // The invite itself stays valid; it no longer says who made it.
    let invites: i64 = sqlx::query_scalar("SELECT count(*) FROM invites")
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(invites, 1);
    db.close().await;
}

async fn minor_policy_is_exposed(c: &Cluster) {
    let db = migrated(c, "auth_minor").await;
    let app = test_app(db.clone(), true);
    let (learner, access, _refresh) = login(&app, "minor@example.com").await;
    sqlx::query("UPDATE users SET minor = true WHERE id = $1")
        .bind(learner)
        .execute(&db)
        .await
        .unwrap();
    sqlx::query(
        "UPDATE privacy_settings SET profile_visibility = 'private', \
         friend_requests_from = 'team' WHERE user_id = $1",
    )
    .bind(learner)
    .execute(&db)
    .await
    .unwrap();

    let (status, profile) = get(app, "/v1/profile", Some(&access)).await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(profile["minor"], json!(true));
    assert_eq!(profile["privacy"]["profile_visibility"], json!("private"));
    assert_eq!(profile["privacy"]["friend_requests_from"], json!("team"));
    assert_eq!(profile["chat"]["personal_messages"], json!(false));
    assert_eq!(profile["chat"]["team_chat"], json!(true));
    db.close().await;
}

async fn erased_account(c: &Cluster) {
    let db = migrated(c, "auth_erased").await;
    let app = test_app(db.clone(), true);
    let (learner, access, refresh) = login(&app, "erased@example.com").await;

    sqlx::query("SELECT erase_learner($1)")
        .bind(learner)
        .execute(&db)
        .await
        .unwrap();

    let (status, body) = post(app.clone(), "/v1/sync", sync_body(learner), Some(&access)).await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["erased"], json!(true));
    assert_eq!(body["status"], json!("erased"));

    let (status, body) = post(
        app.clone(),
        "/v1/auth/refresh",
        json!({ "refresh_token": refresh }),
        None,
    )
    .await;
    assert_eq!(status, StatusCode::FORBIDDEN);
    assert_eq!(body["error"], json!("erased"));

    // erase_learner, unlike the HTTP erase path, leaves the address's code
    // history, and the cooldown counts consumed codes now: step out of it.
    sqlx::query(
        "UPDATE login_tokens SET created_at = now() - interval '61 seconds' \
         WHERE email = $1",
    )
    .bind("erased@example.com")
    .execute(&db)
    .await
    .unwrap();
    let (status, body) = request_code(&app, "erased@example.com").await;
    assert_eq!(status, StatusCode::OK);
    let code = body["code"].as_str().unwrap();
    let (status, body) = verify_code(&app, "erased@example.com", code).await;
    assert_eq!(status, StatusCode::FORBIDDEN);
    assert_eq!(body["error"], json!("erased"));
    db.close().await;
}

async fn operator_login_code_signs_in_and_expires(c: &Cluster) {
    let db_name = "auth_operator_code";
    let db = migrated(c, db_name).await;
    let app = operator_app(db.clone());
    let email = "admin@example.com";

    let (stdout, stderr) = operator_login_code(c, db_name, email);
    let lines: Vec<&str> = stdout.lines().collect();
    assert_eq!(
        lines.len(),
        2,
        "stdout must only carry the code and its expiry: {stdout:?}"
    );
    let code = lines[0]
        .strip_prefix("code: ")
        .expect("the first line is the code")
        .to_owned();
    assert_eq!(code.len(), 6);
    assert!(code.bytes().all(|byte| byte.is_ascii_digit()));
    assert!(lines[1].starts_with("expires_at: "));
    assert!(lines[1].len() > "expires_at: ".len());
    assert!(stderr.contains("operator issued a sign-in code"));
    assert!(stderr.contains(email));
    assert!(
        !stderr.contains(&code),
        "the log line must not contain the code: {stderr:?}"
    );

    // Issuing the code must not create an account by itself.
    let users: i64 = sqlx::query_scalar("SELECT count(*) FROM users")
        .fetch_one(&db)
        .await
        .unwrap();
    assert_eq!(users, 0);

    let (status, body) = verify_code(&app, email, &code).await;
    assert_eq!(status, StatusCode::OK);
    assert!(body["access_token"].is_string());
    let admin: bool = sqlx::query_scalar(
        "SELECT EXISTS(SELECT 1 FROM user_roles WHERE role = 'admin' AND user_id = \
         (SELECT user_id FROM login_methods WHERE kind = 'email' AND identifier = $1))",
    )
    .bind(email)
    .fetch_one(&db)
    .await
    .unwrap();
    assert!(admin);

    // The operator code shares the emailed code's ten-minute expiry.
    let expired_email = "expired-admin@example.com";
    let (stdout, _) = operator_login_code(c, db_name, expired_email);
    let expired_code = stdout
        .lines()
        .find_map(|line| line.strip_prefix("code: "))
        .expect("the command prints the expired test code")
        .to_owned();
    sqlx::query(
        "UPDATE login_tokens SET created_at = now() - interval '20 minutes', \
         expires_at = now() - interval '10 minutes' WHERE email = $1",
    )
    .bind(expired_email)
    .execute(&db)
    .await
    .unwrap();
    let (status, _) = verify_code(&app, expired_email, &expired_code).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
    db.close().await;
}

async fn request_code_still_signs_in(c: &Cluster) {
    let db = migrated(c, "auth_request_after_refactor").await;
    let app = test_app(db.clone(), true);
    let email = "request@example.com";

    let (status, body) = request_code(&app, email).await;
    assert_eq!(status, StatusCode::OK);
    let code = body["code"]
        .as_str()
        .expect("dev mode returns the code in the response");
    let (status, body) = verify_code(&app, email, code).await;
    assert_eq!(status, StatusCode::OK);
    assert!(body["access_token"].is_string());
    db.close().await;
}

#[test]
fn auth_api() {
    let cluster = Cluster::start();
    let rt = tokio::runtime::Builder::new_multi_thread()
        .enable_all()
        .build()
        .unwrap();
    rt.block_on(async {
        full_flow_and_logout(&cluster).await;
        code_rejections(&cluster).await;
        brute_force_is_bounded(&cluster).await;
        cooldown_counts_consumed_codes(&cluster).await;
        hourly_and_daily_caps(&cluster).await;
        global_cap(&cluster).await;
        new_code_supersedes_old(&cluster).await;
        old_rows_are_purged(&cluster).await;
        duplicate_code_hash_is_allowed(&cluster).await;
        upgrade_from_0020_keys_rows_by_id(&cluster).await;
        telegram_bad_hash_is_unauthorized(&cluster).await;
        access_expiry_and_refresh(&cluster).await;
        non_dev_never_returns_code(&cluster).await;
        export_and_erase_account(&cluster).await;
        erase_leaves_no_reference_to_the_user(&cluster).await;
        minor_policy_is_exposed(&cluster).await;
        erased_account(&cluster).await;
        operator_login_code_signs_in_and_expires(&cluster).await;
        request_code_still_signs_in(&cluster).await;
    });
}
