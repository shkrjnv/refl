//! Learners who come with knowledge: what the placement says about them and
//! what the planner then does with topics below their level
//! (docs/04, «Тема ниже уровня»; `tools/sim/bench/level-checks/README.md`).
//!
//! The four true learners of [`crate::validate`], each with a share of the
//! topics learned long ago, take the placement and then study with the real
//! planner. The core sees only the answers.

#![allow(
    clippy::cast_possible_truncation,
    clippy::cast_precision_loss,
    clippy::cast_sign_loss,
    clippy::too_many_lines
)]

use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Write as _;

use refl_core::bundle::Bundle;
use refl_core::event::{AnswerContext, EventPayload, PlacementCompletedEvent};
use refl_core::ids::{ItemRef, KcId, SubjectId};
use refl_core::model::{Applied, Families, FoldCtx, KnowledgeModel, LearnerModel};
use refl_core::placement::{self, Placement, PlacementNext};
use refl_core::plan::{Answered, Params, Planner, ReadingSpeed};
use refl_core::rng::SplitMix64;
use refl_core::value::{Finite, Timestamp};

use crate::hetero::{ProductPlanner, learning_kcs, slots};
use crate::validate::{Learner, Truth, schedule};
use crate::{DAY_MS, SUBJECT, T0, event_in, session};

/// A topic at this true recall before the first answer is known.
const KNOWN: f64 = 0.8;
/// Answers after which the early numbers are read.
pub const EARLY: usize = 100;

/// Shares of the topics learned before the start.
pub const SHARES: [f64; 4] = [0.1, 0.5, 0.8, 1.0];

#[derive(Debug, Clone, Copy)]
pub struct Spec {
    pub learners: usize,
    pub steps: usize,
    pub seed: u64,
}

#[derive(Debug, Clone, Default)]
pub struct LevelRun {
    /// Share of the topics truly known at the start.
    pub known: f64,
    pub start_level: f64,
    pub placement_answers: usize,
    /// Of the first [`EARLY`] answers, the share on known topics.
    pub early_known: f64,
    /// Unknown topics met in the first [`EARLY`] answers.
    pub early_unknown: usize,
    /// Lessons shown on known topics.
    pub lessons_known: usize,
    /// Mean true recall 30 days after the study: all topics, unknown ones.
    pub r30: f64,
    pub r30_unknown: Option<f64>,
    pub answered: usize,
}

fn mean(values: impl Iterator<Item = f64>) -> Option<f64> {
    let (sum, n) = values.fold((0.0, 0usize), |(s, n), v| (s + v, n + 1));
    (n > 0).then(|| sum / n as f64)
}

/// One learner; the same learner and placement for any `params`.
fn one(
    bundle: &Bundle,
    truth: Truth,
    share: f64,
    index: usize,
    spec: Spec,
    params: &Params,
) -> LevelRun {
    let specs = slots(bundle);
    let slot_index: BTreeMap<(ItemRef, u16), usize> = specs
        .iter()
        .enumerate()
        .map(|(i, s)| ((s.item.clone(), s.slot), i))
        .collect();
    let kcs: Vec<KcId> = learning_kcs(bundle)
        .into_iter()
        .filter(|e| e.kc.domain.as_str() == "grammar")
        .map(|e| e.kc.id.clone())
        .collect();
    let model = KnowledgeModel::default();
    let families = Families::of(bundle);
    let ctx = FoldCtx::new(bundle, &families);
    let subject = SubjectId::new(SUBJECT).expect("valid subject");

    let mut learner = Learner::new(truth, bundle, &specs, index, spec.seed);
    let mut rng = SplitMix64::new(spec.seed ^ 0x1E7E_1000 ^ ((index as u64) << 20));
    for kc in &kcs {
        if rng.next_f64() < share {
            learner.already_knows(kc);
        }
    }
    let known: BTreeSet<&KcId> = kcs
        .iter()
        .filter(|kc| learner.recall(bundle, &specs, kc, T0) >= KNOWN)
        .collect();
    let mut out = LevelRun {
        known: known.len() as f64 / kcs.len() as f64,
        ..LevelRun::default()
    };

    let mut state = model.init(&learner.profile());
    let mut placement = Placement {
        subject: subject.clone(),
        asked: Vec::new(),
        correct: 0,
    };
    let mut tail = 0u64;
    let mut clock = T0.0;
    let reading_speed = ReadingSpeed::default();
    let mut product = ProductPlanner::new(
        Planner::new(&model, bundle, params, &reading_speed),
        spec.seed ^ (index as u64).wrapping_mul(0x9E37_79B9_7F4A_7C15),
    );
    loop {
        match placement::next(&model, bundle, &state, &placement, Timestamp(clock)) {
            PlacementNext::Item { item, slot } => {
                let at = Timestamp(clock);
                let i = slot_index[&(item.clone(), slot)];
                let (mut answer, correct) = learner.respond(bundle, &specs[i], at);
                answer.context = AnswerContext::Placement;
                let event = event_in(Some(session(1)), at, tail, EventPayload::Answer(answer));
                model
                    .apply(&mut state, &event, &ctx)
                    .expect("events are folded in order");
                assert!(placement::record(
                    bundle,
                    &mut placement,
                    item,
                    slot,
                    correct
                ));
                tail += 1;
                clock += 60_000;
            }
            PlacementNext::Done(result) => {
                out.start_level = result.start_level;
                out.placement_answers = placement.asked.len();
                let event = event_in(
                    Some(session(1)),
                    Timestamp(clock),
                    tail,
                    EventPayload::PlacementCompleted(PlacementCompletedEvent {
                        start_level: BTreeMap::from([(
                            subject.clone(),
                            Finite::new(result.start_level).expect("finite"),
                        )]),
                        answered: result.answered,
                        source: result.source,
                    }),
                );
                model
                    .apply(&mut state, &event, &ctx)
                    .expect("events are folded in order");
                tail += 1;
                clock += 60_000;
                break;
            }
            PlacementNext::Unavailable => break,
        }
    }

    let mut time_rng = SplitMix64::new(spec.seed ^ 0x71E5_0000_0000_0003 ^ index as u64);
    let mut early_known = 0usize;
    let mut met: BTreeSet<KcId> = BTreeSet::new();
    let mut at = Timestamp(clock);
    for step in 0..spec.steps {
        at = schedule(&mut time_rng, &mut clock, step);
        let Some(i) = product.choose(bundle, &mut state, &model, &ctx, &slot_index, at) else {
            continue;
        };
        let slot = &specs[i];
        let (answer, _) = learner.respond(bundle, slot, at);
        let copy = answer.clone();
        let event = event_in(
            Some(session(1)),
            at,
            tail + step as u64,
            EventPayload::Answer(answer),
        );
        let applied = model
            .apply(&mut state, &event, &ctx)
            .expect("events are folded in order");
        out.answered += 1;
        if out.answered <= EARLY
            && let Some(kc) = slot.primary.first()
        {
            if known.contains(kc) {
                early_known += 1;
            } else {
                met.insert(kc.clone());
            }
        }
        if let Applied::Answer(outcome) = &applied {
            product.answered(bundle, &state, &event, &Answered::new(&copy, outcome), at);
        }
    }
    out.early_known = early_known as f64 / out.answered.clamp(1, EARLY) as f64;
    out.early_unknown = met.len();
    out.lessons_known = known
        .iter()
        .filter(|kc| state.explained.contains(**kc))
        .count();
    let later = Timestamp(at.0 + 30 * DAY_MS);
    let recall = |kc: &KcId| learner.recall(bundle, &specs, kc, later);
    out.r30 = mean(kcs.iter().map(recall)).unwrap_or(0.0);
    out.r30_unknown = mean(kcs.iter().filter(|kc| !known.contains(kc)).map(recall));
    out
}

/// Bands of truly known topics the results are read by.
const BANDS: [(f64, f64, &str); 3] = [
    (0.0, 0.4, "under 40%"),
    (0.4, 0.7, "40–70%"),
    (0.7, 1.01, "over 70%"),
];

/// Every learner with and without the level checks, by what they truly knew.
pub fn report(bundle: &Bundle, spec: Spec) -> String {
    let params = |level_checks| Params {
        level_checks,
        ..Params::default()
    };
    let (off, on) = (params(false), params(true));
    let study = |truth: Truth| -> Vec<(LevelRun, LevelRun)> {
        SHARES
            .iter()
            .flat_map(|&share| (0..spec.learners).map(move |i| (share, i)))
            .map(|(share, i)| {
                (
                    one(bundle, truth, share, i, spec, &off),
                    one(bundle, truth, share, i, spec, &on),
                )
            })
            .collect()
    };
    // Two halves of the true learners at a time; the order of the report
    // does not depend on it.
    let results: Vec<Vec<(LevelRun, LevelRun)>> = std::thread::scope(|scope| {
        let threads: Vec<_> = Truth::ALL
            .into_iter()
            .map(|truth| scope.spawn(move || study(truth)))
            .collect();
        threads
            .into_iter()
            .map(|t| t.join().expect("a study does not panic"))
            .collect()
    });
    let mut out = format!(
        "{} learners per share, {} answers after the placement, seed {}\n\n\
         | learner | truly known | learners | start level (10% / median / 90%) | at least 1.5 | on known topics, first {EARLY} | unknown topics met | lessons on known | R30 all | R30 unknown |\n\
         |---|---|--:|--:|--:|--:|--:|--:|--:|--:|\n",
        spec.learners, spec.steps, spec.seed
    );
    for (truth, runs) in Truth::ALL.into_iter().zip(&results) {
        for (low, high, band) in BANDS {
            let runs: Vec<&(LevelRun, LevelRun)> = runs
                .iter()
                .filter(|r| (low..high).contains(&r.0.known))
                .collect();
            if runs.is_empty() {
                continue;
            }
            let mut levels: Vec<f64> = runs.iter().map(|r| r.0.start_level).collect();
            levels.sort_by(f64::total_cmp);
            let q = |p: f64| levels[((levels.len() - 1) as f64 * p) as usize];
            let high_start = runs.iter().filter(|r| r.0.start_level >= 1.5).count();
            let pair = |f: &dyn Fn(&LevelRun) -> Option<f64>, digits: usize| {
                let value = |v: Option<f64>| v.map_or("–".into(), |v| format!("{v:.digits$}"));
                format!(
                    "{} → {}",
                    value(mean(runs.iter().filter_map(|r| f(&r.0)))),
                    value(mean(runs.iter().filter_map(|r| f(&r.1))))
                )
            };
            let _ = writeln!(
                out,
                "| {} | {band} | {} | {:.2} / {:.2} / {:.2} | {:.0}% | {} | {} | {} | {} | {} |",
                truth.name(),
                runs.len(),
                q(0.1),
                q(0.5),
                q(0.9),
                100.0 * high_start as f64 / runs.len() as f64,
                pair(&|r| Some(r.early_known), 2),
                pair(&|r| Some(r.early_unknown as f64), 1),
                pair(&|r| Some(r.lessons_known as f64), 1),
                pair(&|r| Some(r.r30), 3),
                pair(&|r| r.r30_unknown, 3),
            );
        }
    }
    out
}
