//! Offline validation (`tools/sim/bench/validation/README.md`).
//!
//! `validate run [BUNDLE] [LEARNERS] [STEPS] [SEED]` prints the report;
//! `validate sanity [BUNDLE] [LEARNERS] [STEPS] [SEED]` checks the true
//! learners alone, without comparing strategies.

use std::process::ExitCode;

use refl_core::bundle::Bundle;
use refl_sim::validate::{Spec, explore, report, run, sanity};

fn arg<T: std::str::FromStr>(index: usize, default: T) -> T {
    std::env::args()
        .nth(index)
        .and_then(|v| v.parse().ok())
        .unwrap_or(default)
}

fn main() -> ExitCode {
    let mode: String = arg(1, "run".to_owned());
    let path: String = arg(2, "content/bench/v3/bundle.json".to_owned());
    let spec = Spec {
        learners: arg(3, 500),
        steps: arg(4, 400),
        seed: arg(5, 1),
    };
    let bundle: Bundle = match std::fs::read_to_string(&path)
        .map_err(|e| e.to_string())
        .and_then(|t| serde_json::from_str(&t).map_err(|e| e.to_string()))
    {
        Ok(b) => b,
        Err(e) => {
            eprintln!("{path}: {e}");
            return ExitCode::FAILURE;
        }
    };
    match mode.as_str() {
        "sanity" => print!("{}", sanity(&bundle, spec.learners, spec.steps, spec.seed)),
        "run" => print!("{}", report(&run(&bundle, spec), spec)),
        "explore" => print!("{}", explore(&run(&bundle, spec))),
        other => {
            eprintln!("unknown mode `{other}`: run | sanity");
            return ExitCode::FAILURE;
        }
    }
    ExitCode::SUCCESS
}
