//! Prometheus metrics and the JSON log switch. The metrics listener has its
//! own address so nginx never proxies it.

use std::net::SocketAddr;
use std::time::Instant;

use axum::Router;
use axum::extract::{MatchedPath, Request};
use axum::http::header::CONTENT_TYPE;
use axum::middleware::Next;
use axum::response::Response;
use axum::routing::get;
use metrics_exporter_prometheus::{PrometheusBuilder, PrometheusHandle};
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
