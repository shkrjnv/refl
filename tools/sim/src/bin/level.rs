//! `level [BUNDLE] [LEARNERS] [STEPS] [SEED]`: learners who come with
//! knowledge (`tools/sim/bench/level-checks/README.md`).

use std::process::ExitCode;

use refl_core::bundle::Bundle;
use refl_sim::level::{Spec, report};

fn arg<T: std::str::FromStr>(index: usize, default: T) -> T {
    std::env::args()
        .nth(index)
        .and_then(|v| v.parse().ok())
        .unwrap_or(default)
}

fn main() -> ExitCode {
    let path: String = arg(1, "content/bench/v4/bundle.json".to_owned());
    let spec = Spec {
        learners: arg(2, 200),
        steps: arg(3, 400),
        seed: arg(4, 1),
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
    print!("{}", report(&bundle, spec));
    ExitCode::SUCCESS
}
