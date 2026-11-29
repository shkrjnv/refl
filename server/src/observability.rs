//! Prometheus metrics, the pilot activity gauges and the JSON log switch. The
//! metrics listener has its own address so nginx never proxies it.

use std::net::SocketAddr;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use axum::Router;
use axum::extract::{MatchedPath, Request};
use axum::http::header::CONTENT_TYPE;
use axum::middleware::Next;
use axum::response::Response;
use axum::routing::get;
use metrics_exporter_prometheus::{PrometheusBuilder, PrometheusHandle};
use sqlx::PgPool;
use tokio::net::TcpListener;
use tracing_subscriber::EnvFilter;

/// Installs the global metrics recorder and starts the `/metrics` listener.
///
/// # Errors
/// A recorder is already installed, or the listener cannot be bound.
pub async fn install(addr: SocketAddr) -> Result<(), Box<dyn std::error::Error>> {
    let handle = PrometheusBuilder::new().install_recorder()?;
    metrics::gauge!(
        "refl_build_info",
        "version" => env!("CARGO_PKG_VERSION"),
        "git_rev" => build_rev()
    )
    .set(1.0);

    let listener = TcpListener::bind(addr).await?;
    tokio::spawn(async move {
        let app = Router::new().route(
            "/metrics",
            get(move || {
                let handle: PrometheusHandle = handle.clone();
                async move {
                    (
                        [(CONTENT_TYPE, "text/plain; version=0.0.4")],
                        handle.render(),
                    )
                }
            }),
        );
        if let Err(error) = axum::serve(listener, app).await {
            tracing::error!(%error, "metrics server failed");
        }
    });
    Ok(())
}

/// One pilot-activity snapshot (docs/11, «Критерии успеха — до запуска»).
/// Only aggregate counts: no learner id, name or email leaves the database.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Activity {
    pub learners: i64,
    pub active_1d: i64,
    pub active_7d: i64,
    pub active_28d: i64,
    pub regular: i64,
    pub answers_1d: i64,
    pub answers_7d: i64,
}

/// The activity aggregates. An answer's day is its `client_ts` (when the
/// learner studied, not when the device synced) as a calendar day in
/// Asia/Tashkent; an answer whose `client_ts` is more than one day ahead of
/// its `server_ts` comes from a wrong device clock and is ignored. Days are
/// compared after converting to the local date, while the lower bound is a
/// plain `client_ts` range so the partial index `events_answers_client_ts`
/// applies. `$1` is "now" in milliseconds.
pub const ACTIVITY_SQL: &str = r"
WITH bounds AS (
    SELECT (to_timestamp($1::double precision / 1000.0)
            AT TIME ZONE 'Asia/Tashkent')::date AS today
),
recent AS (
    SELECT
        e.learner_id,
        (to_timestamp(e.client_ts::double precision / 1000.0)
         AT TIME ZONE 'Asia/Tashkent')::date AS day
    FROM events e
    JOIN user_roles r ON r.user_id = e.learner_id AND r.role = 'learner'
    WHERE e.event_type = 'answer'
      AND e.client_ts <= e.server_ts + 86400000
      AND e.client_ts >= (
          SELECT (extract(epoch FROM ((today - 27)::timestamp
                                      AT TIME ZONE 'Asia/Tashkent')) * 1000)::bigint
          FROM bounds)
      AND e.client_ts < (
          SELECT (extract(epoch FROM ((today + 1)::timestamp
                                      AT TIME ZONE 'Asia/Tashkent')) * 1000)::bigint
          FROM bounds)
)
SELECT
    (SELECT count(DISTINCT e.learner_id)
       FROM events e
       JOIN user_roles r ON r.user_id = e.learner_id AND r.role = 'learner'
      WHERE e.event_type = 'answer'
        AND e.client_ts <= e.server_ts + 86400000) AS learners,
    count(DISTINCT r.learner_id) FILTER (WHERE r.day = b.today) AS active_1d,
    count(DISTINCT r.learner_id) FILTER (WHERE r.day >= b.today - 6) AS active_7d,
    count(DISTINCT r.learner_id) AS active_28d,
    (SELECT count(*) FROM (
        SELECT r.learner_id
        FROM recent r CROSS JOIN bounds b
        WHERE r.day >= b.today - 6
        GROUP BY r.learner_id
        HAVING count(DISTINCT r.day) >= 3
    ) regular) AS regular,
    count(*) FILTER (WHERE r.day = b.today) AS answers_1d,
    count(*) FILTER (WHERE r.day >= b.today - 6) AS answers_7d
FROM recent r CROSS JOIN bounds b
";

#[derive(sqlx::FromRow)]
struct ActivityRow {
    learners: i64,
    active_1d: i64,
    active_7d: i64,
    active_28d: i64,
    regular: i64,
    answers_1d: i64,
    answers_7d: i64,
}

impl Activity {
    /// Sets the gauges; the label values are the fixed windows from the
    /// dashboard, never anything per learner.
    fn record(self) {
        fn count(value: i64) -> f64 {
            f64::from(u32::try_from(value).unwrap_or(u32::MAX))
        }
        metrics::gauge!("refl_learners").set(count(self.learners));
        metrics::gauge!("refl_learners_active", "window" => "1d").set(count(self.active_1d));
        metrics::gauge!("refl_learners_active", "window" => "7d").set(count(self.active_7d));
        metrics::gauge!("refl_learners_active", "window" => "28d").set(count(self.active_28d));
        metrics::gauge!("refl_learners_regular").set(count(self.regular));
        metrics::gauge!("refl_answers", "window" => "1d").set(count(self.answers_1d));
        metrics::gauge!("refl_answers", "window" => "7d").set(count(self.answers_7d));
    }
}

/// Runs the activity aggregates for `now_ms` and writes the gauges. `now_ms`
/// is a parameter so tests can pin the Tashkent day boundary.
///
/// # Errors
/// The query fails: no database, or the index migration was not applied.
pub async fn refresh_activity(pool: &PgPool, now_ms: i64) -> Result<Activity, sqlx::Error> {
    let row: ActivityRow = sqlx::query_as(ACTIVITY_SQL)
        .bind(now_ms)
        .fetch_one(pool)
        .await?;
    let activity = Activity {
        learners: row.learners,
        active_1d: row.active_1d,
        active_7d: row.active_7d,
        active_28d: row.active_28d,
        regular: row.regular,
        answers_1d: row.answers_1d,
        answers_7d: row.answers_7d,
    };
    activity.record();
    Ok(activity)
}

/// Refreshes the activity gauges every five minutes, first at startup. The
/// server always runs the metrics listener (`METRICS_ADDR` defaults to
/// `127.0.0.1:9464`), so the gauges are refreshed with it.
pub fn spawn_activity(pool: PgPool) {
    tokio::spawn(async move {
        let mut tick = tokio::time::interval(Duration::from_mins(5));
        tick.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Skip);
        loop {
            tick.tick().await;
            match refresh_activity(&pool, now_ms()).await {
                Ok(activity) => tracing::debug!(?activity, "pilot activity refreshed"),
                Err(error) => tracing::error!(%error, "pilot activity refresh failed"),
            }
        }
    });
}

fn now_ms() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |elapsed| {
            i64::try_from(elapsed.as_millis()).unwrap_or(i64::MAX)
        })
}

fn build_rev() -> &'static str {
    option_env!("REFL_GIT_REV").unwrap_or("unknown")
}

/// Records one observation per matched request, labeled with the route
/// template (`MatchedPath`), never the raw path.
pub async fn track(request: Request, next: Next) -> Response {
    let method = request.method().as_str().to_owned();
    let route = request
        .extensions()
        .get::<MatchedPath>()
        .map_or_else(|| "unmatched".to_owned(), |path| path.as_str().to_owned());
    let start = Instant::now();
    let response = next.run(request).await;
    let status = response.status().as_u16();
    let seconds = start.elapsed().as_secs_f64();

    metrics::counter!(
        "refl_http_requests_total",
        "method" => method.clone(),
        "route" => route.clone(),
        "status" => status.to_string()
    )
    .increment(1);
    if status >= 500 {
        metrics::counter!(
            "refl_http_errors_total",
            "route" => route.clone(),
            "status" => status.to_string()
        )
        .increment(1);
    }
    metrics::histogram!(
        "refl_http_request_duration_seconds",
        "method" => method,
        "route" => route
    )
    .record(seconds);
    response
}

/// Text logs by default; `LOG_FORMAT=json` switches to structured JSON.
pub fn init_logging(json: bool) {
    let filter = EnvFilter::try_from_default_env().unwrap_or_else(|_| EnvFilter::new("info"));
    if json {
        tracing_subscriber::fmt()
            .json()
            .with_env_filter(filter)
            .init();
    } else {
        tracing_subscriber::fmt().with_env_filter(filter).init();
    }
}
