//! The pilot activity aggregates against the same throwaway PostgreSQL
//! cluster pattern as `db.rs`: chosen answer days on the Asia/Tashkent
//! calendar, the wrong-clock filter, one non-learner, and the partial index
//! the periodic query relies on.

use std::path::PathBuf;
use std::process::Command;

use metrics_exporter_prometheus::{PrometheusBuilder, PrometheusHandle};
use refl_server::MIGRATOR;
use refl_server::observability::{ACTIVITY_SQL, Activity, refresh_activity};
use sqlx::postgres::{PgConnectOptions, PgPoolOptions};
use sqlx::{Executor, PgPool};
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
        let dir = std::env::temp_dir().join(format!("refl-pg-activity-{}", std::process::id()));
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

const DAY_MS: i64 = 86_400_000;
/// 2026-01-15 12:00 in Asia/Tashkent (UTC+5).
const NOW_MS: i64 = 1_768_460_400_000;

const LEARNERS: [Uuid; 6] = [
    Uuid::from_u128(0x0193_0000_0000_4000_8000_0000_0000_0001),
    Uuid::from_u128(0x0193_0000_0000_4000_8000_0000_0000_0002),
    Uuid::from_u128(0x0193_0000_0000_4000_8000_0000_0000_0003),
    Uuid::from_u128(0x0193_0000_0000_4000_8000_0000_0000_0004),
    Uuid::from_u128(0x0193_0000_0000_4000_8000_0000_0000_0005),
    Uuid::from_u128(0x0193_0000_0000_4000_8000_0000_0000_0006),
];
const MENTOR: Uuid = Uuid::from_u128(0x0193_0000_0000_4000_8000_0000_0000_0007);

fn event_id(n: u128) -> Uuid {
    Uuid::from_u128(0x0193_0000_0000_7000_8000_0000_0000_0000 | n)
}

/// Milliseconds at noon in Tashkent, `offset` days from today.
fn day(offset: i64) -> i64 {
    NOW_MS + offset * DAY_MS
}

async fn user(db: &PgPool, id: Uuid, code: &str, role: &str) {
    sqlx::query(
        "INSERT INTO users (id, public_code, display_name, interface_lang) \
         VALUES ($1, $2, 'activity-test', 'en')",
    )
    .bind(id)
    .bind(code)
    .execute(db)
    .await
    .unwrap();
    sqlx::query("INSERT INTO user_roles (user_id, role) VALUES ($1, $2)")
        .bind(id)
        .bind(role)
        .execute(db)
        .await
        .unwrap();
}

async fn answer(db: &PgPool, learner: Uuid, id: u128, client_ts: i64, server_ts: i64) {
    sqlx::query(
        "INSERT INTO events (event_id, learner_id, schema_version, client_ts, server_ts, \
         event_type, payload) VALUES ($1, $2, 1, $3, $4, 'answer', \
         '{\"type\":\"answer\"}'::jsonb)",
    )
    .bind(event_id(id))
    .bind(learner)
    .bind(client_ts)
    .bind(server_ts)
    .execute(db)
    .await
    .unwrap();
}

/// The learner answers at noon in Tashkent; the server stores the answer an
/// hour later.
async fn synced_answer(db: &PgPool, learner: Uuid, id: u128, offset: i64) {
    let client_ts = day(offset);
    answer(db, learner, id, client_ts, client_ts + 3_600_000).await;
}

fn gauge(handle: &PrometheusHandle, series: &str) -> f64 {
    let text = handle.render();
    let prefix = format!("{series} ");
    text.lines()
        .find_map(|line| line.strip_prefix(&prefix))
        .unwrap_or_else(|| panic!("missing {series} in:\n{text}"))
        .parse()
        .unwrap()
}

fn assert_gauge(handle: &PrometheusHandle, series: &str, expected: f64) {
    let value = gauge(handle, series);
    assert!(
        (value - expected).abs() < 1e-9,
        "{series}: {value} != {expected}"
    );
}

/// One learner on 3 of the last 7 days, one on 2, one only in the 28-day
/// window, one only older, one non-learner and one wrong device clock.
async fn counts_and_gauges(c: &Cluster) {
    let db = c.fresh_db("activity").await;
    MIGRATOR.run(&db).await.unwrap();
    for (index, id) in LEARNERS.iter().enumerate() {
        user(&db, *id, &format!("ACTV{:04}", index + 1), "learner").await;
    }
    user(&db, MENTOR, "ACTV0007", "mentor").await;

    // L1: days 0, -2, -4 -> regular (3 of the last 7).
    for (n, offset) in [(1, 0), (2, -2), (3, -4)] {
        synced_answer(&db, LEARNERS[0], n, offset).await;
    }
    // L2: days 0, -3 -> active 7d, not regular.
    for (n, offset) in [(4, 0), (5, -3)] {
        synced_answer(&db, LEARNERS[1], n, offset).await;
    }
    // L3: day -10 -> active 28d only.
    synced_answer(&db, LEARNERS[2], 6, -10).await;
    // L4: day -40 -> only "ever".
    synced_answer(&db, LEARNERS[3], 7, -40).await;
    // L5: the device clock is two days fast; the answer must be ignored.
    answer(&db, LEARNERS[4], 8, day(0), NOW_MS - 2 * DAY_MS).await;
    // L6: today.
    synced_answer(&db, LEARNERS[5], 9, 0).await;
    // A mentor's answer is not a learner's activity.
    synced_answer(&db, MENTOR, 10, 0).await;

    let handle = PrometheusBuilder::new().install_recorder().unwrap();
    let activity = refresh_activity(&db, NOW_MS).await.unwrap();
    assert_eq!(
        activity,
        Activity {
            learners: 5,
            active_1d: 3,
            active_7d: 3,
            active_28d: 4,
            regular: 1,
            answers_1d: 3,
            answers_7d: 6,
        }
    );

    assert_gauge(&handle, "refl_learners", 5.0);
    assert_gauge(&handle, r#"refl_learners_active{window="1d"}"#, 3.0);
    assert_gauge(&handle, r#"refl_learners_active{window="7d"}"#, 3.0);
    assert_gauge(&handle, r#"refl_learners_active{window="28d"}"#, 4.0);
    assert_gauge(&handle, "refl_learners_regular", 1.0);
    assert_gauge(&handle, r#"refl_answers{window="1d"}"#, 3.0);
    assert_gauge(&handle, r#"refl_answers{window="7d"}"#, 6.0);
    db.close().await;
}

/// A few thousand rows: the 28-day window is a small part of the log, so the
/// planner must reach for the partial index on `client_ts`.
async fn index_is_used(c: &Cluster) {
    let db = c.fresh_db("activity_index").await;
    MIGRATOR.run(&db).await.unwrap();
    sqlx::query(
        "INSERT INTO users (id, public_code, display_name, interface_lang) \
         SELECT ('01930000-0000-4000-9000-' || lpad(g::text, 12, '0'))::uuid, \
                upper(lpad(to_hex(g), 8, '0')), 'bulk', 'en' \
         FROM generate_series(1, 6) g",
    )
    .execute(&db)
    .await
    .unwrap();
    sqlx::query("INSERT INTO user_roles (user_id, role) SELECT id, 'learner' FROM users")
        .execute(&db)
        .await
        .unwrap();
    sqlx::query(
        "INSERT INTO events (event_id, learner_id, schema_version, client_ts, server_ts, \
         event_type, payload) \
         SELECT ('01930000-0000-7000-8000-' || lpad(to_hex(g), 12, '0'))::uuid, \
                ('01930000-0000-4000-9000-' || lpad((1 + g % 6)::text, 12, '0'))::uuid, \
                1, \
                $1::bigint - (g % 730)::bigint * 86400000, \
                $1::bigint - (g % 730)::bigint * 86400000, \
                CASE WHEN g <= 10000 THEN 'lesson_started' ELSE 'answer' END, \
                CASE WHEN g <= 10000 \
                     THEN '{\"type\":\"lesson_started\",\"lesson\":\"lesson.articles\"}'::jsonb \
                     ELSE '{\"type\":\"answer\"}'::jsonb END \
         FROM generate_series(1, 14000) g",
    )
    .bind(NOW_MS)
    .execute(&db)
    .await
    .unwrap();
    sqlx::query("ANALYZE events").execute(&db).await.unwrap();

    let plan: Vec<String> = sqlx::query_scalar(&format!("EXPLAIN (FORMAT TEXT) {ACTIVITY_SQL}"))
        .bind(NOW_MS)
        .fetch_all(&db)
        .await
        .unwrap();
    let plan = plan.join("\n");
    assert!(
        plan.contains("events_answers_client_ts"),
        "the activity query does not use the partial index:\n{plan}"
    );
    db.close().await;
}

#[test]
fn activity() {
    let cluster = Cluster::start();
    let rt = tokio::runtime::Builder::new_multi_thread()
        .enable_all()
        .build()
        .unwrap();
    rt.block_on(async {
        counts_and_gauges(&cluster).await;
        index_is_used(&cluster).await;
    });
}
