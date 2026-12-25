//! Offline validation of the product planner against independent learners
//! (`tools/sim/bench/validation/README.md`, pre-registered).
//!
//! Four "true learners" with different published functional forms answer
//! the items; three strategies choose them. The core model only ever sees
//! the answer events. Retention is read from the true learner, never from
//! the core.

#![allow(
    clippy::cast_possible_truncation,
    clippy::cast_possible_wrap,
    clippy::cast_precision_loss,
    clippy::cast_sign_loss,
    clippy::too_many_lines
)]

use std::collections::BTreeMap;
use std::fmt::Write as _;

use refl_core::bundle::Bundle;
use refl_core::event::{AnswerContext, AnswerEvent, EventPayload, InputDevice, Response, Verdict};
use refl_core::ids::{ItemRef, KcId, SubjectId};
use refl_core::model::{Applied, Families, FoldCtx, KnowledgeModel, LearnerModel, Profile, State};
use refl_core::plan::{Answered, Params, Planner, ReadingSpeed};
use refl_core::rng::SplitMix64;
use refl_core::value::Timestamp;

use crate::hetero::{
    BOOTSTRAP_RESAMPLES, BootstrapMean, ProductPlanner, SimLearner, SlotSpec, bootstrap_mean,
    learning_kcs, pick, slots, typed_time,
};
use crate::{DAY_MS, T0, event_in, learner_cluster_bootstrap, session};

/// A KC already at this true recall is not a target for the learner.
const TARGET_BELOW: f64 = 0.85;
/// Answers per simulated day.
const PER_DAY: usize = 20;

/// The ground truth that answers the items.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum Truth {
    Hetero,
    Bkt,
    ActR,
    WrongGraph,
}

impl Truth {
    pub const ALL: [Self; 4] = [Self::Hetero, Self::Bkt, Self::ActR, Self::WrongGraph];

    pub fn name(self) -> &'static str {
        match self {
            Self::Hetero => "hetero",
            Self::Bkt => "bkt",
            Self::ActR => "actr",
            Self::WrongGraph => "wrong-graph",
        }
    }
}

/// Who chooses the next item.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum Strategy {
    Textbook,
    /// S0b: an ordinary fixed-pace course: topics in the course order, each
    /// for an equal share of the answers whether or not it was learned, and
    /// a review unit after every [`COURSE_REVIEW_EVERY`] topics.
    Course,
    Leitner,
    Product,
    /// Ablation: when the planner has nothing, review the KC the core model
    /// thinks is weakest (uses only what the product knows).
    ProductFill,
    /// Ablation: a KC the learner had learned (true recall ≥ 0.9) and is now
    /// truly forgetting (< 0.85) is reviewed at once. Uses the truth: it
    /// shows what perfect review timing would be worth.
    ProductOracle,
    /// Ablation: a target KC far behind its fair share of answers (under half
    /// of an even split) gets the next answer (uses only answer counts).
    ProductShare,
    /// All three ablations together.
    ProductAll,
    /// S5a, exploratory hybrid: the textbook's order and its pass rule
    /// (three right in a row, at most 40 tries); after the course, review
    /// the learned KC with the lowest model recall instead of round-robin.
    HybridReview,
    /// S5b: S5a, and during the course every fourth answer reviews the
    /// learned KC with the lowest model recall.
    HybridInterleave,
    /// S5c: S5b, and a KC the model already holds as mastered when the
    /// course reaches it is skipped.
    HybridSkip,
    /// S5d: S5a, but review takes the learned KCs the model holds below the
    /// planner's target recall, the one waiting longest first; with none
    /// below, the one waiting longest (round-robin).
    HybridDue,
}

impl Strategy {
    pub const ALL: [Self; 3] = [Self::Textbook, Self::Leitner, Self::Product];
    /// The extended measurement (`validate extended`): both textbooks.
    pub const EXTENDED: [Self; 4] = [Self::Textbook, Self::Course, Self::Leitner, Self::Product];
    /// Quick exploration of the product against the ideal textbook only.
    pub const QUICK: [Self; 2] = [Self::Textbook, Self::Product];
    /// The exploratory ablations next to their references.
    pub const ABLATIONS: [Self; 7] = [
        Self::Textbook,
        Self::Leitner,
        Self::Product,
        Self::ProductFill,
        Self::ProductOracle,
        Self::ProductShare,
        Self::ProductAll,
    ];

    /// The exploratory hybrids next to the references.
    pub const HYBRIDS: [Self; 6] = [
        Self::Textbook,
        Self::Leitner,
        Self::Product,
        Self::HybridReview,
        Self::HybridInterleave,
        Self::HybridDue,
    ];

    fn is_product(self) -> bool {
        matches!(
            self,
            Self::Product
                | Self::ProductFill
                | Self::ProductOracle
                | Self::ProductShare
                | Self::ProductAll
        )
    }

    fn is_hybrid(self) -> bool {
        matches!(
            self,
            Self::HybridReview | Self::HybridInterleave | Self::HybridSkip | Self::HybridDue
        )
    }

    fn fill(self) -> bool {
        matches!(self, Self::ProductFill | Self::ProductAll)
    }

    fn oracle(self) -> bool {
        matches!(self, Self::ProductOracle | Self::ProductAll)
    }

    fn share(self) -> bool {
        matches!(self, Self::ProductShare | Self::ProductAll)
    }

    pub fn name(self) -> &'static str {
        match self {
            Self::Textbook => "S0 textbook",
            Self::Course => "S0b fixed-pace course",
            Self::Leitner => "S1 Leitner",
            Self::Product => "S4 product",
            Self::ProductFill => "S4 + fill idle",
            Self::ProductOracle => "S4 + oracle review",
            Self::ProductShare => "S4 + fair share",
            Self::ProductAll => "S4 + all three",
            Self::HybridReview => "S5a textbook + model review",
            Self::HybridInterleave => "S5b + review in course",
            Self::HybridSkip => "S5c + skip known",
            Self::HybridDue => "S5d textbook + due review",
        }
    }
}

// ---------------------------------------------------------------------------
// True learners
// ---------------------------------------------------------------------------

/// One ACT-R memory trace: when, with which decay, and how much it counts.
#[derive(Debug, Clone, Copy)]
struct Trace {
    at: Timestamp,
    decay: f64,
    weight: f64,
}

/// BKT and ACT-R learners share the answer and prerequisite plumbing.
#[derive(Debug, Clone)]
pub(crate) struct Synthetic {
    kind: Truth,
    rng: SplitMix64,
    slip: f64,
    prereqs: BTreeMap<KcId, Vec<KcId>>,
    // BKT
    known: BTreeMap<KcId, (bool, Timestamp)>,
    p_learn: BTreeMap<KcId, f64>,
    p_forget: f64,
    // ACT-R
    traces: BTreeMap<KcId, Vec<Trace>>,
    tau: f64,
    noise: f64,
    c: f64,
    alpha: f64,
    h: f64,
}

fn uniform(rng: &mut SplitMix64, low: f64, high: f64) -> f64 {
    low + (high - low) * rng.next_f64()
}

/// The bundle's direct prerequisites, by KC.
fn graph_prereqs(bundle: &Bundle) -> BTreeMap<KcId, Vec<KcId>> {
    bundle
        .content
        .requires_closure
        .iter()
        .map(|(kc, reqs)| {
            let direct = reqs
                .iter()
                .filter(|r| r.distance == 1)
                .map(|r| r.kc.clone())
                .collect();
            (kc.clone(), direct)
        })
        .collect()
}

/// Every edge of the graph re-pointed at a random other KC: the same number
/// of prerequisites per KC, none of them the one the content claims (when
/// another choice exists).
fn wrong_prereqs(
    kcs: &[KcId],
    graph: &BTreeMap<KcId, Vec<KcId>>,
    rng: &mut SplitMix64,
) -> BTreeMap<KcId, Vec<KcId>> {
    let mut out = BTreeMap::new();
    for kc in kcs {
        let claimed = graph.get(kc).cloned().unwrap_or_default();
        let mut chosen = Vec::new();
        for _ in 0..claimed.len().max(usize::from(rng.next_f64() < 0.3)) {
            let options: Vec<&KcId> = kcs
                .iter()
                .filter(|o| *o != kc && !claimed.contains(o) && !chosen.contains(*o))
                .collect();
            if options.is_empty() {
                break;
            }
            chosen.push(options[pick(rng, options.len())].clone());
        }
        out.insert(kc.clone(), chosen);
    }
    out
}

impl Synthetic {
    fn new(kind: Truth, bundle: &Bundle, index: usize, seed: u64) -> Self {
        let mut rng = SplitMix64::new(
            seed ^ 0x5EED_0000_0000_0000 ^ (index as u64).wrapping_mul(0x9E37_79B9_7F4A_7C15),
        );
        let kcs: Vec<KcId> = learning_kcs(bundle)
            .iter()
            .map(|e| e.kc.id.clone())
            .collect();
        let graph = graph_prereqs(bundle);
        let prereqs = if kind == Truth::WrongGraph {
            wrong_prereqs(&kcs, &graph, &mut rng)
        } else {
            graph
        };
        let slip = uniform(&mut rng, 0.03, 0.12);
        let start_known = uniform(&mut rng, 0.0, 0.35);
        let mut known = BTreeMap::new();
        let mut p_learn = BTreeMap::new();
        let mut traces = BTreeMap::new();
        let alpha = uniform(&mut rng, 0.15, 0.22);
        for kc in &kcs {
            known.insert(kc.clone(), (rng.next_f64() < start_known, T0));
            p_learn.insert(kc.clone(), uniform(&mut rng, 0.05, 0.30));
            // ACT-R: some KCs were met before, a few weeks ago.
            let old = if rng.next_f64() < start_known {
                1 + pick(&mut rng, 4)
            } else {
                0
            };
            let mut list = Vec::new();
            for _ in 0..old {
                let days = 10 + pick(&mut rng, 50) as i64;
                list.push(Trace {
                    at: Timestamp(T0.0 - days * DAY_MS),
                    decay: alpha + 0.1,
                    weight: 1.0,
                });
            }
            list.sort_by_key(|t| t.at);
            traces.insert(kc.clone(), list);
        }
        Self {
            kind,
            slip,
            prereqs,
            known,
            p_learn,
            p_forget: uniform(&mut rng, 0.005, 0.04),
            traces,
            tau: uniform(&mut rng, -0.9, -0.5),
            noise: 0.25,
            c: uniform(&mut rng, 0.20, 0.30),
            alpha,
            h: uniform(&mut rng, 0.015, 0.035),
            rng,
        }
    }

    /// Known at [`T0`]: under BKT the KC is known, under ACT-R it was met
    /// twice a week over the last half a year.
    fn already_knows(&mut self, kc: &KcId) {
        self.known.insert(kc.clone(), (true, T0));
        self.traces.insert(kc.clone(), Vec::new());
        for n in (1..=52).rev() {
            self.add_trace(kc, Timestamp(T0.0 - n * 7 * DAY_MS / 2), 1.0);
        }
    }

    fn bkt(&self) -> bool {
        matches!(self.kind, Truth::Bkt | Truth::WrongGraph)
    }

    /// Seconds of psychological age: real time inside the first hour,
    /// compressed by `h` beyond it (between sessions).
    fn age(&self, from: Timestamp, to: Timestamp) -> f64 {
        let seconds = ((to.0 - from.0).max(1_000)) as f64 / 1_000.0;
        if seconds <= 3_600.0 {
            seconds
        } else {
            3_600.0 + self.h * (seconds - 3_600.0)
        }
    }

    fn activation(&self, kc: &KcId, at: Timestamp) -> Option<f64> {
        let traces = self.traces.get(kc)?;
        let sum: f64 = traces
            .iter()
            .filter(|t| t.at.0 < at.0)
            .map(|t| t.weight * libm::pow(self.age(t.at, at), -t.decay))
            .sum();
        (sum > 0.0).then(|| libm::log(sum))
    }

    /// The true probability of using `kc` correctly at `at`, without guessing
    /// or slips. Pure: forgetting is applied as an expectation.
    fn recall(&self, kc: &KcId, at: Timestamp) -> f64 {
        if self.bkt() {
            let Some(&(known, since)) = self.known.get(kc) else {
                return 0.0;
            };
            if !known {
                return 0.0;
            }
            let days = (at.0 - since.0).max(0) as f64 / DAY_MS as f64;
            libm::pow(1.0 - self.p_forget, days)
        } else {
            self.activation(kc, at).map_or(0.0, |m| {
                1.0 / (1.0 + libm::exp((self.tau - m) / self.noise))
            })
        }
    }

    /// BKT: sample the forgetting since the last look, so the state is
    /// current at `at`.
    fn refresh(&mut self, kc: &KcId, at: Timestamp) {
        if !self.bkt() {
            return;
        }
        let keep = self.recall(kc, at);
        if let Some(entry) = self.known.get_mut(kc) {
            if entry.0 && self.rng.next_f64() >= keep {
                entry.0 = false;
            }
            entry.1 = at;
        }
    }

    fn ready(&self, kc: &KcId, at: Timestamp) -> bool {
        self.prereqs
            .get(kc)
            .is_none_or(|reqs| reqs.iter().all(|r| self.recall(r, at) >= 0.5))
    }

    /// The chance of a right answer to `spec` at `at`. Pure: under BKT the
    /// forgetting since the last look is an expectation, exact right after
    /// [`Self::refresh`].
    fn chance(&self, bundle: &Bundle, spec: &SlotSpec, at: Timestamp) -> f64 {
        let g = guessing(bundle, spec);
        let mut x = 1.0;
        for kc in &spec.primary {
            x *= self.recall(kc, at);
        }
        for kc in &spec.secondary {
            let r = self.recall(kc, at);
            x *= if self.bkt() {
                0.5 + 0.5 * r
            } else {
                libm::sqrt(r)
            };
        }
        g + (1.0 - g - self.slip) * x
    }

    fn respond(&mut self, bundle: &Bundle, spec: &SlotSpec, at: Timestamp) -> (AnswerEvent, bool) {
        for kc in spec.primary.iter().chain(&spec.secondary) {
            self.refresh(kc, at);
        }
        let correct = self.rng.next_f64() < self.chance(bundle, spec, at);
        let event = answer_event(spec, correct, &mut self.rng);
        // Feedback follows every answer, so practice teaches either way.
        for kc in &spec.primary {
            let ready = self.ready(kc, at);
            if self.bkt() {
                let gate = if ready { 1.0 } else { 0.15 };
                let rate = self.p_learn.get(kc).copied().unwrap_or(0.1);
                let p_learn = rate * gate * if correct { 1.0 } else { 0.7 };
                if let Some(entry) = self.known.get_mut(kc)
                    && !entry.0
                    && self.rng.next_f64() < p_learn
                {
                    *entry = (true, at);
                }
            } else {
                self.add_trace(kc, at, if ready { 1.0 } else { 0.35 });
            }
        }
        if !self.bkt() {
            for kc in &spec.secondary {
                self.add_trace(kc, at, 0.3);
            }
        }
        (event, correct)
    }

    fn add_trace(&mut self, kc: &KcId, at: Timestamp, weight: f64) {
        let decay = self
            .activation(kc, at)
            .map_or(self.alpha, |m| self.c * libm::exp(m) + self.alpha);
        self.traces
            .entry(kc.clone())
            .or_default()
            .push(Trace { at, decay, weight });
    }
}

/// The item's base guessing for its slot; typed answers cannot be guessed.
fn guessing(bundle: &Bundle, spec: &SlotSpec) -> f64 {
    if spec.typed {
        return 0.0;
    }
    bundle
        .projection(&spec.item)
        .map_or(0.0, |p| p.guessing(spec.slot))
}

/// A genuine (not rapid) answer event for `spec`.
fn answer_event(spec: &SlotSpec, correct: bool, rng: &mut SplitMix64) -> AnswerEvent {
    let (response, verdict, misconception) = if correct {
        if spec.typed {
            (Response::Text(spec.answer.clone()), Verdict::Correct, None)
        } else {
            (Response::Option(0), Verdict::Correct, None)
        }
    } else if !spec.typed && !spec.options.is_empty() {
        let i = pick(rng, spec.options.len());
        (
            Response::Option(u16::try_from(i + 1).unwrap_or(1)),
            Verdict::Wrong,
            spec.options[i].1.clone(),
        )
    } else if spec.typed && !spec.wrong.is_empty() {
        let (pattern, mis) = spec.wrong[pick(rng, spec.wrong.len())].clone();
        (Response::Text(pattern), Verdict::Wrong, Some(mis))
    } else {
        (Response::Text("xx".into()), Verdict::Wrong, None)
    };
    let latency = (spec.expected_time * 1000 * 3 / 5).max(2_600);
    let (latency, first_input, typing) = if spec.typed {
        typed_time(latency, &spec.answer)
    } else {
        (latency, latency, 0)
    };
    AnswerEvent {
        item: spec.item.clone(),
        slot: spec.slot,
        scaffold: 0,
        revealed_deps: false,
        context: AnswerContext::Practice,
        response,
        verdict,
        misconception,
        latency_ms: latency,
        first_input_ms: Some(first_input),
        typing_ms: Some(typing),
        chars_typed: Some(if spec.typed {
            u32::try_from(spec.answer.chars().count()).unwrap_or(0)
        } else {
            0
        }),
        edits: Some(0),
        input_device: Some(InputDevice::Touch),
        hidden_ms: Some(0),
        confidence: None,
        hints: 0,
        attempt: 1,
    }
}

/// One true learner of any kind.
#[derive(Debug, Clone)]
pub(crate) enum Learner {
    Hetero(Box<SimLearner>),
    Synthetic(Box<Synthetic>),
}

impl Learner {
    pub(crate) fn new(
        truth: Truth,
        bundle: &Bundle,
        specs: &[SlotSpec],
        index: usize,
        seed: u64,
    ) -> Self {
        match truth {
            Truth::Hetero => Self::Hetero(Box::new(SimLearner::new(bundle, index, seed, specs))),
            kind => Self::Synthetic(Box::new(Synthetic::new(kind, bundle, index, seed))),
        }
    }

    /// `kc` was learned well long before the study began (`level`).
    pub(crate) fn already_knows(&mut self, kc: &KcId) {
        match self {
            Self::Hetero(l) => l.already_knows(kc),
            Self::Synthetic(l) => l.already_knows(kc),
        }
    }

    pub(crate) fn respond(
        &mut self,
        bundle: &Bundle,
        spec: &SlotSpec,
        at: Timestamp,
    ) -> (AnswerEvent, bool) {
        match self {
            Self::Hetero(l) => {
                let (event, correct, _, _) = l.answer(bundle, spec, at, false, false);
                (event, correct)
            }
            Self::Synthetic(l) => l.respond(bundle, spec, at),
        }
    }

    pub(crate) fn recall(
        &self,
        bundle: &Bundle,
        specs: &[SlotSpec],
        kc: &KcId,
        at: Timestamp,
    ) -> f64 {
        match self {
            Self::Hetero(l) => l.mastery(bundle, specs, kc, at),
            Self::Synthetic(l) => l.recall(kc, at),
        }
    }

    /// Mean chance of a right answer over the tasks where `kc` is primary,
    /// secondary KCs, guessing and slips included.
    fn rate(&self, bundle: &Bundle, tasks: &[&SlotSpec], at: Timestamp) -> f64 {
        let sum: f64 = tasks
            .iter()
            .map(|spec| match self {
                Self::Hetero(l) => l.chance(bundle, spec, at),
                Self::Synthetic(l) => l.chance(bundle, spec, at),
            })
            .sum();
        sum / tasks.len().max(1) as f64
    }

    pub(crate) fn profile(&self) -> Profile {
        Profile {
            start_level: BTreeMap::new(),
            l1: match self {
                Self::Hetero(l) => Some(l.l1.native()),
                Self::Synthetic(_) => None,
            },
        }
    }
}

// ---------------------------------------------------------------------------
// Baseline strategies
// ---------------------------------------------------------------------------

/// KCs in graph order: fewest prerequisites first, then level, then id.
fn curriculum(bundle: &Bundle) -> Vec<KcId> {
    let mut kcs: Vec<(usize, u16, KcId)> = learning_kcs(bundle)
        .into_iter()
        .map(|e| {
            let depth = bundle
                .content
                .requires_closure
                .get(&e.kc.id)
                .map_or(0, Vec::len);
            (depth, e.level_rank, e.kc.id.clone())
        })
        .collect();
    kcs.sort();
    kcs.into_iter().map(|(_, _, kc)| kc).collect()
}

fn slots_by_kc(order: &[KcId], specs: &[SlotSpec]) -> Vec<Vec<usize>> {
    order
        .iter()
        .map(|kc| {
            (0..specs.len())
                .filter(|&i| specs[i].primary.first() == Some(kc))
                .collect()
        })
        .collect()
}

/// S0: one KC at a time until three correct in a row (at most 40 tries),
/// then the next; round-robin review after the last.
struct Textbook {
    by_kc: Vec<Vec<usize>>,
    current: usize,
    streak: u32,
    tries: u32,
    cursor: Vec<usize>,
    review: usize,
}

impl Textbook {
    fn new(order: &[KcId], specs: &[SlotSpec]) -> Self {
        let by_kc: Vec<Vec<usize>> = slots_by_kc(order, specs)
            .into_iter()
            .filter(|s| !s.is_empty())
            .collect();
        let n = by_kc.len();
        Self {
            by_kc,
            current: 0,
            streak: 0,
            tries: 0,
            cursor: vec![0; n],
            review: 0,
        }
    }

    fn choose(&mut self) -> Option<usize> {
        if self.by_kc.is_empty() {
            return None;
        }
        let k = if self.current < self.by_kc.len() {
            self.current
        } else {
            self.review = (self.review + 1) % self.by_kc.len();
            self.review
        };
        let list = &self.by_kc[k];
        let i = list[self.cursor[k] % list.len()];
        self.cursor[k] += 1;
        Some(i)
    }

    fn record(&mut self, correct: bool) {
        if self.current >= self.by_kc.len() {
            return;
        }
        self.tries += 1;
        self.streak = if correct { self.streak + 1 } else { 0 };
        if self.streak >= 3 || self.tries >= 40 {
            self.current += 1;
            self.streak = 0;
            self.tries = 0;
        }
    }
}

/// Topics per unit of the fixed-pace course before a review unit, as in
/// common coursebooks (a "Review" page every few units).
pub const COURSE_REVIEW_EVERY: usize = 4;

/// S0b: the ordinary course. The study's answers are split evenly over the
/// units: every topic in the course order, and after each
/// [`COURSE_REVIEW_EVERY`] topics a review unit that cycles through them.
/// A unit's tasks repeat if it has fewer than its share. No mastery check,
/// no review after the last unit beyond its own review.
struct Course {
    units: Vec<Vec<Vec<usize>>>,
    per_unit: usize,
    cursor: Vec<usize>,
}

impl Course {
    fn new(order: &[KcId], specs: &[SlotSpec], steps: usize) -> Self {
        let topics: Vec<Vec<usize>> = slots_by_kc(order, specs)
            .into_iter()
            .filter(|s| !s.is_empty())
            .collect();
        let mut units = Vec::new();
        for chunk in topics.chunks(COURSE_REVIEW_EVERY) {
            for t in chunk {
                units.push(vec![t.clone()]);
            }
            units.push(chunk.to_vec());
        }
        let per_unit = steps.div_ceil(units.len().max(1)).max(1);
        let n = units.len();
        Self {
            units,
            per_unit,
            cursor: vec![0; n],
        }
    }

    fn choose(&mut self, step: usize) -> Option<usize> {
        if self.units.is_empty() {
            return None;
        }
        let u = (step / self.per_unit).min(self.units.len() - 1);
        let unit = &self.units[u];
        let c = self.cursor[u];
        self.cursor[u] += 1;
        // A review unit takes its topics in turn, each topic's tasks in turn.
        let topic = &unit[c % unit.len()];
        Some(topic[(c / unit.len()) % topic.len()])
    }
}

/// S5 (exploratory): the textbook's course with the core model choosing
/// what to review. Uses only what the product knows: answers and the model.
#[allow(clippy::struct_excessive_bools)] // one flag per hybrid variant
struct Hybrid {
    order: Vec<KcId>,
    current: usize,
    streak: u32,
    tries: u32,
    learned: Vec<KcId>,
    answers: usize,
    interleave: bool,
    skip: bool,
    /// Whether the last chosen slot was learning (not review).
    learning: bool,
    due: bool,
    /// Answer count at each learned KC's last practice.
    last: BTreeMap<KcId, usize>,
}

impl Hybrid {
    fn new(order: &[KcId], by_kc: &BTreeMap<KcId, Vec<usize>>, strategy: Strategy) -> Self {
        Self {
            order: order
                .iter()
                .filter(|kc| by_kc.get(*kc).is_some_and(|l| !l.is_empty()))
                .cloned()
                .collect(),
            current: 0,
            streak: 0,
            tries: 0,
            learned: Vec::new(),
            answers: 0,
            interleave: matches!(strategy, Strategy::HybridInterleave | Strategy::HybridSkip),
            skip: matches!(strategy, Strategy::HybridSkip),
            learning: false,
            due: matches!(strategy, Strategy::HybridDue),
            last: BTreeMap::new(),
        }
    }

    fn advance(&mut self) {
        if let Some(kc) = self.order.get(self.current) {
            self.learned.push(kc.clone());
        }
        self.current += 1;
        self.streak = 0;
        self.tries = 0;
    }

    fn weakest(
        &self,
        model: &KnowledgeModel,
        state: &State,
        bundle: &Bundle,
        at: Timestamp,
    ) -> Option<KcId> {
        if self.due {
            let waited = |kc: &KcId| self.last.get(kc).copied().unwrap_or(0);
            let below: Vec<&KcId> = self
                .learned
                .iter()
                .filter(|kc| {
                    model
                        .belief(state, bundle, kc, at)
                        .is_some_and(|b| b.r < 0.9)
                })
                .collect();
            let pool: Vec<&KcId> = if below.is_empty() {
                self.learned.iter().collect()
            } else {
                below
            };
            return pool
                .into_iter()
                .min_by(|a, b| waited(a).cmp(&waited(b)).then_with(|| a.cmp(b)))
                .cloned();
        }
        self.learned
            .iter()
            .map(|kc| (kc, model.belief(state, bundle, kc, at).map_or(0.0, |b| b.r)))
            .min_by(|a, b| a.1.total_cmp(&b.1).then_with(|| a.0.cmp(b.0)))
            .map(|(kc, _)| kc.clone())
    }

    fn choose(
        &mut self,
        model: &KnowledgeModel,
        state: &State,
        bundle: &Bundle,
        at: Timestamp,
        by_kc: &BTreeMap<KcId, Vec<usize>>,
        cursor: &mut BTreeMap<KcId, usize>,
    ) -> Option<usize> {
        if self.skip {
            while let Some(kc) = self.order.get(self.current) {
                if self.tries == 0 && model.is_mastered(state, bundle, kc, at) {
                    self.advance();
                } else {
                    break;
                }
            }
        }
        self.answers += 1;
        let in_course = self.current < self.order.len();
        let review_now = !in_course
            || (self.interleave && self.answers.is_multiple_of(4) && !self.learned.is_empty());
        let kc = if review_now {
            self.learning = false;
            self.weakest(model, state, bundle, at)?
        } else {
            self.learning = true;
            self.order[self.current].clone()
        };
        self.last.insert(kc.clone(), self.answers);
        next_slot(by_kc, cursor, &kc)
    }

    fn record(&mut self, correct: bool) {
        if !self.learning || self.current >= self.order.len() {
            return;
        }
        self.tries += 1;
        self.streak = if correct { self.streak + 1 } else { 0 };
        if self.streak >= 3 || self.tries >= 40 {
            self.advance();
        }
    }
}

/// S1: classic Leitner by days. Boxes 1–5 with intervals 1, 2, 4, 8, 16
/// days; the most overdue card first, a new card (in curriculum order) when
/// nothing is due, otherwise the card due soonest.
struct Leitner {
    order: Vec<usize>,
    next_new: usize,
    cards: BTreeMap<usize, (u8, Timestamp)>,
}

impl Leitner {
    fn new(order: &[KcId], specs: &[SlotSpec]) -> Self {
        Self {
            order: slots_by_kc(order, specs).into_iter().flatten().collect(),
            next_new: 0,
            cards: BTreeMap::new(),
        }
    }

    fn choose(&mut self, now: Timestamp) -> Option<usize> {
        let due = self
            .cards
            .iter()
            .filter(|(_, (_, at))| at.0 <= now.0)
            .min_by_key(|(i, (_, at))| (at.0, **i))
            .map(|(i, _)| *i);
        if due.is_some() {
            return due;
        }
        if let Some(&i) = self.order.get(self.next_new) {
            self.next_new += 1;
            return Some(i);
        }
        self.cards
            .iter()
            .min_by_key(|(i, (_, at))| (at.0, **i))
            .map(|(i, _)| *i)
    }

    fn record(&mut self, index: usize, correct: bool, now: Timestamp) {
        let current = self.cards.get(&index).map_or(0, |c| c.0);
        let next = if correct { (current + 1).min(5) } else { 1 };
        let days = [0i64, 1, 2, 4, 8, 16][usize::from(next)];
        self.cards
            .insert(index, (next, Timestamp(now.0 + days * DAY_MS)));
    }
}

// ---------------------------------------------------------------------------
// The run
// ---------------------------------------------------------------------------

#[derive(Debug, Clone, Copy)]
pub struct Spec {
    pub learners: usize,
    pub steps: usize,
    pub seed: u64,
    pub strategies: &'static [Strategy],
}

/// One learner under one strategy.
#[derive(Debug, Clone)]
pub struct LearnerRun {
    pub targets: usize,
    pub answered: usize,
    /// Mean true recall over the targets at the end of study, +7 and +30 days.
    pub retention: [f64; 3],
    /// `(core predicted p, naive p, correct)` per genuine answer.
    pub predictions: Vec<(f64, f64, bool)>,
    /// Per prediction: earlier genuine answers of this learner on the KC,
    /// and days since the last one (diagnostic of C4).
    pub prediction_context: Vec<(u32, f64)>,
    /// Answers per study day (diagnostic, not a criterion).
    pub per_day: Vec<u32>,
    /// True recall per target 30 days after the study (diagnostic).
    pub recall30: BTreeMap<KcId, f64>,
    /// Mean true recall over the targets 30 days after each of
    /// [`CHECKPOINTS`] reached in this run, as if study stopped there
    /// (secondary measure, not a criterion).
    pub checkpoints: Vec<f64>,
    /// Mean true recall over the targets 90 and 180 days after the study
    /// (extended measurement).
    pub long: [f64; 2],
    /// Answers given when the mean true recall over the targets, read at the
    /// end of each study day, first reached each of [`LEVELS`]; `None` if
    /// it never did (extended measurement).
    pub to_level: [Option<usize>; 2],
    /// Diagnostic at [`EARLY`] answers: topics started, topics passed by the
    /// course rule (3 right in a row on the topic), answers on topics before
    /// they passed, answers on topics already passed, answers on non-targets.
    pub early: [f64; 5],
    /// Diagnostic: answers on already passed targets in the first [`EARLY`]
    /// answers, by the product planner's phase name.
    pub early_phases: BTreeMap<String, f64>,
    /// Answers on a slot whose first primary KC is a target, by KC, per
    /// study day (diagnostic).
    pub kc_days: BTreeMap<KcId, Vec<u32>>,
    /// Topics this run called mastered, each read at the answer that did it.
    pub mastered: Vec<Verdict7>,
    /// The same for the course rule (three right in a row, or 40 answers).
    pub passed: Vec<Verdict7>,
    /// Topics that ever passed only by the number of answers, and those of
    /// them still hard at the end.
    pub hard: [usize; 2],
    /// Topics never practised.
    pub untouched: usize,
    /// End of each study day, per target KC: (model progress, model R,
    /// model mastery probability, true recall). Diagnostic.
    pub trace: Vec<BTreeMap<KcId, (String, f64, f64, f64)>>,
}

#[derive(Debug, Clone)]
pub struct Cell {
    pub truth: Truth,
    pub strategy: Strategy,
    pub runs: Vec<LearnerRun>,
}

/// A topic at the answer that made the core call it learned.
#[derive(Debug, Clone, Copy)]
pub struct Verdict7 {
    /// Answers on the topic up to then.
    pub answers: usize,
    /// The learner's true share right on the topic's tasks 7 days later,
    /// with no practice in between.
    pub rate: f64,
}

/// Below this share right after 7 days a mastered topic was mastered falsely
/// (docs/03, «Ложное освоение»).
const FALSE_BELOW: f64 = 0.7;

/// Answer counts after which R30 is also measured, as if study stopped
/// there: how fast each strategy gets to lasting recall.
pub const CHECKPOINTS: [usize; 2] = [400, 1000];

/// Levels of mean true recall over the targets for "answers to level".
pub const LEVELS: [f64; 2] = [0.5, 0.7];

/// Answers after which [`LearnerRun::early`] is read.
pub const EARLY: usize = 400;

/// The time of answer `step`: 60–90 s apart, a new day every [`PER_DAY`].
pub(crate) fn schedule(rng: &mut SplitMix64, clock: &mut i64, step: usize) -> Timestamp {
    let mut ms = 60_000 + (rng.next_u64() % 30_000) as i64;
    if step > 0 && step.is_multiple_of(PER_DAY) {
        ms += DAY_MS;
    }
    *clock += ms;
    Timestamp(*clock)
}

pub fn run(bundle: &Bundle, spec: Spec) -> Vec<Cell> {
    let specs = slots(bundle);
    let order = curriculum(bundle);
    let targets_all: Vec<KcId> = learning_kcs(bundle)
        .into_iter()
        .filter(|e| e.kc.domain.as_str() == "grammar")
        .map(|e| e.kc.id.clone())
        .collect();
    let slot_index: BTreeMap<(ItemRef, u16), usize> = specs
        .iter()
        .enumerate()
        .map(|(i, s)| ((s.item.clone(), s.slot), i))
        .collect();
    let mut model = KnowledgeModel::default();
    // Exploratory overrides of the model's mastery rule; defaults otherwise.
    if std::env::var("REFL_VALIDATE_PERSONAL").is_ok_and(|v| v == "0") {
        model.params.personal = false;
    }
    if std::env::var("REFL_VALIDATE_PERSONAL").is_ok_and(|v| v == "1") {
        model.params.personal = true;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_SLIP_N0")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        model.params.slip_n0 = v;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_MASTERY_THETA")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        model.params.mastery_theta = v;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_MASTERY_CONFIDENCE")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        model.params.mastery_confidence = v;
    }
    let model = model;
    let families = Families::of(bundle);
    let ctx = FoldCtx::new(bundle, &families);
    // Exploratory overrides only; the pre-registered run uses the defaults.
    let mut params = Params::default();
    if let Some(v) = std::env::var("REFL_VALIDATE_TARGET_RECALL")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.target_recall = v;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_READY_MIN")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.ready_min = v;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_READY_THETA")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.ready_theta = v;
    }
    if std::env::var("REFL_VALIDATE_SPARE").is_ok_and(|v| v == "1") {
        params.spare_retrieval = true;
    }
    if std::env::var("REFL_VALIDATE_SPARE").is_ok_and(|v| v == "0") {
        params.spare_retrieval = false;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_REVIEW_SHARE")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.review_share = v;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_PACE_RECALL")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.pace_recall = v;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_COURSE_LEARN_MAX")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.course_learn_max = v;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_SPARE_RECALL")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.spare_recall = v;
    }
    if std::env::var("REFL_VALIDATE_PACE_TRUE_RECALL").is_ok_and(|v| v == "0") {
        params.pace_true_recall = false;
    }
    if std::env::var("REFL_VALIDATE_HARD").is_ok_and(|v| v == "0") {
        params.hard_topics = false;
    }
    if std::env::var("REFL_VALIDATE_OPEN_NEXT").is_ok_and(|v| v == "0") {
        params.open_next_first = false;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_LEARN_MAX")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.learn_max = v;
    }
    if let Some(v) = std::env::var("REFL_VALIDATE_MAX_RUN")
        .ok()
        .and_then(|v| v.parse().ok())
    {
        params.max_run = v;
    }
    if std::env::var("REFL_VALIDATE_REVIEW_BY_VALUE").is_ok_and(|v| v == "1") {
        params.review_oldest_first = false;
    }
    let reading_speed = ReadingSpeed::default();
    // Study ends at a fixed calendar time for every strategy, whether or not
    // it used every slot.
    let study_days = spec.steps.div_ceil(PER_DAY) as i64;
    let end = Timestamp(T0.0 + study_days * DAY_MS);

    let by_kc: BTreeMap<KcId, Vec<usize>> = order
        .iter()
        .cloned()
        .zip(slots_by_kc(&order, &specs))
        .collect();
    let mut cells = Vec::new();
    for truth in Truth::ALL {
        for &strategy in spec.strategies {
            let mut runs = Vec::new();
            for index in 0..spec.learners {
                let mut learner = Learner::new(truth, bundle, &specs, index, spec.seed);
                let targets: Vec<KcId> = targets_all
                    .iter()
                    .filter(|kc| learner.recall(bundle, &specs, kc, T0) < TARGET_BELOW)
                    .cloned()
                    .collect();
                let mut state = model.init(&learner.profile());
                let mut textbook = Textbook::new(&order, &specs);
                let mut course = Course::new(&order, &specs, spec.steps);
                let mut to_level: [Option<usize>; 2] = [None, None];
                let mut early = [0.0f64; 5];
                let mut early_phases: BTreeMap<String, f64> = BTreeMap::new();
                let mut streaks: BTreeMap<KcId, (u32, bool)> = BTreeMap::new();
                let mut hybrid = Hybrid::new(&order, &by_kc, strategy);
                let mut leitner = Leitner::new(&order, &specs);
                let mut product = strategy.is_product().then(|| {
                    ProductPlanner::new(
                        Planner::new(&model, bundle, &params, &reading_speed),
                        spec.seed ^ (index as u64).wrapping_mul(0x9E37_79B9_7F4A_7C15),
                    )
                });
                let mut time_rng =
                    SplitMix64::new(spec.seed ^ 0x71E5_0000_0000_0002 ^ index as u64);
                let mut clock = T0.0;
                let mut naive: BTreeMap<KcId, (f64, f64)> = BTreeMap::new();
                let mut predictions = Vec::new();
                let mut prediction_context = Vec::new();
                let mut last_on: BTreeMap<KcId, Timestamp> = BTreeMap::new();
                let mut answered = 0;
                let mut per_day = vec![0u32; study_days as usize];
                let mut kc_days: BTreeMap<KcId, Vec<u32>> = BTreeMap::new();
                let mut counts: BTreeMap<KcId, usize> = BTreeMap::new();
                let mut peak: BTreeMap<KcId, f64> = BTreeMap::new();
                let mut cursor: BTreeMap<KcId, usize> = BTreeMap::new();
                let mut mastered = Vec::new();
                let mut passed = Vec::new();
                let mut ever_hard = 0;
                let mut trace = Vec::new();
                let mut checkpoints = Vec::new();
                for step in 0..spec.steps {
                    let at = schedule(&mut time_rng, &mut clock, step);
                    if at.0 >= end.0 {
                        break;
                    }
                    if CHECKPOINTS.contains(&step) && !targets.is_empty() {
                        let later = Timestamp(at.0 + 30 * DAY_MS);
                        checkpoints.push(
                            targets
                                .iter()
                                .map(|kc| learner.recall(bundle, &specs, kc, later))
                                .sum::<f64>()
                                / targets.len() as f64,
                        );
                    }
                    if step % PER_DAY == PER_DAY - 1 && index < 3 {
                        trace.push(
                            targets
                                .iter()
                                .map(|kc| {
                                    let (r, m) = model
                                        .belief(&state, bundle, kc, at)
                                        .map_or((0.0, 0.0), |b| {
                                            (b.r, model.mastery_probability(b))
                                        });
                                    (
                                        kc.clone(),
                                        (
                                            format!("{:?}", model.progress(&state, bundle, kc, at)),
                                            r,
                                            m,
                                            learner.recall(bundle, &specs, kc, at),
                                        ),
                                    )
                                })
                                .collect(),
                        );
                    }
                    // Ablation overrides, before the planner is asked.
                    let mut forced: Option<&KcId> = None;
                    if strategy.oracle() {
                        forced = targets
                            .iter()
                            .map(|kc| (kc, learner.recall(bundle, &specs, kc, at)))
                            .filter(|(kc, r)| {
                                peak.get(*kc).copied().unwrap_or(0.0) >= 0.9 && *r < 0.85
                            })
                            .min_by(|a, b| a.1.total_cmp(&b.1).then_with(|| a.0.cmp(b.0)))
                            .map(|(kc, _)| kc);
                    }
                    if forced.is_none()
                        && strategy.share()
                        && answered >= PER_DAY
                        && !targets.is_empty()
                    {
                        let fair = answered as f64 / targets.len() as f64;
                        forced = targets
                            .iter()
                            .map(|kc| (kc, counts.get(kc).copied().unwrap_or(0)))
                            .filter(|(_, n)| (*n as f64) < 0.5 * fair)
                            .min_by(|a, b| a.1.cmp(&b.1).then_with(|| a.0.cmp(b.0)))
                            .map(|(kc, _)| kc);
                    }
                    let mut planned = false;
                    let chosen = if let Some(kc) = forced {
                        next_slot(&by_kc, &mut cursor, kc)
                    } else {
                        let pick = match strategy {
                            Strategy::Textbook => textbook.choose(),
                            Strategy::Course => course.choose(step),
                            _ if strategy.is_hybrid() => {
                                hybrid.choose(&model, &state, bundle, at, &by_kc, &mut cursor)
                            }
                            Strategy::Leitner => leitner.choose(at),
                            _ => product.as_mut().and_then(|p| {
                                p.choose(bundle, &mut state, &model, &ctx, &slot_index, at)
                            }),
                        };
                        planned = pick.is_some();
                        if pick.is_none() && strategy.fill() {
                            // The KC the core model thinks is weakest now.
                            targets_all
                                .iter()
                                .filter_map(|kc| {
                                    model
                                        .belief(&state, bundle, kc, at)
                                        .map(|b| (kc, b.r * model.mastery_probability(b)))
                                })
                                .min_by(|a, b| a.1.total_cmp(&b.1).then_with(|| a.0.cmp(b.0)))
                                .and_then(|(kc, _)| next_slot(&by_kc, &mut cursor, kc))
                        } else {
                            pick
                        }
                    };
                    // Nothing to do now: the time passes unused.
                    let Some(i) = chosen else {
                        continue;
                    };
                    let slot = &specs[i];
                    let (answer, correct) = learner.respond(bundle, slot, at);
                    let answer_copy = answer.clone();
                    let event = event_in(
                        Some(session(1)),
                        at,
                        step as u64,
                        EventPayload::Answer(answer),
                    );
                    let before: Vec<(bool, bool, bool)> = slot
                        .primary
                        .iter()
                        .chain(&slot.secondary)
                        .map(|kc| flags(&state, kc))
                        .collect();
                    let applied = model
                        .apply(&mut state, &event, &ctx)
                        .expect("events are folded in order");
                    answered += 1;
                    for (kc, was) in slot.primary.iter().chain(&slot.secondary).zip(before) {
                        let now = flags(&state, kc);
                        ever_hard += usize::from(now.2 && !was.2 && !was.1);
                        let first = (now.0 && !was.0, now.1 && !was.1);
                        if first == (false, false) {
                            continue;
                        }
                        let tasks: Vec<&SlotSpec> =
                            specs.iter().filter(|s| s.primary.contains(kc)).collect();
                        let verdict = Verdict7 {
                            answers: state.kcs.get(kc).map_or(0, |k| k.attempts as usize),
                            rate: learner.rate(bundle, &tasks, Timestamp(at.0 + 7 * DAY_MS)),
                        };
                        if first.0 {
                            mastered.push(verdict);
                        }
                        if first.1 {
                            passed.push(verdict);
                        }
                    }
                    let day = ((at.0 - T0.0) / DAY_MS).clamp(0, study_days - 1) as usize;
                    per_day[day] += 1;
                    if let Some(kc) = slot.primary.first() {
                        kc_days
                            .entry(kc.clone())
                            .or_insert_with(|| vec![0; study_days as usize])[day] += 1;
                    }
                    if let Applied::Answer(outcome) = &applied {
                        if !outcome.rapid
                            && let Some(kc) = slot.primary.first()
                        {
                            let (right, seen) = naive.get(kc).copied().unwrap_or((0.0, 0.0));
                            predictions.push((
                                outcome.predicted,
                                (right + 0.5) / (seen + 1.0),
                                correct,
                            ));
                            let gap = last_on
                                .get(kc)
                                .map_or(-1.0, |t| (at.0 - t.0) as f64 / DAY_MS as f64);
                            prediction_context.push((seen as u32, gap));
                            last_on.insert(kc.clone(), at);
                            naive.insert(
                                kc.clone(),
                                (right + f64::from(u8::from(correct)), seen + 1.0),
                            );
                        }
                        if planned && let Some(p) = product.as_mut() {
                            p.answered(
                                bundle,
                                &state,
                                &event,
                                &Answered::new(&answer_copy, outcome),
                                at,
                            );
                        }
                    }
                    match strategy {
                        Strategy::Textbook => textbook.record(correct),
                        _ if strategy.is_hybrid() => hybrid.record(correct),
                        Strategy::Leitner => leitner.record(i, correct, at),
                        _ => {}
                    }
                    if let Some(kc) = slot.primary.first() {
                        *counts.entry(kc.clone()).or_default() += 1;
                        if answered <= EARLY {
                            if targets.contains(kc) {
                                let e = streaks.entry(kc.clone()).or_insert((0, false));
                                if e.1 {
                                    early[3] += 1.0;
                                    let phase = product
                                        .as_ref()
                                        .and_then(|p| p.last_phase)
                                        .map_or("-".to_owned(), |ph| format!("{ph:?}"));
                                    *early_phases.entry(phase).or_default() += 1.0;
                                } else {
                                    early[2] += 1.0;
                                    e.0 = if correct { e.0 + 1 } else { 0 };
                                    if e.0 >= 3 {
                                        e.1 = true;
                                    }
                                }
                            } else {
                                early[4] += 1.0;
                            }
                            if answered == EARLY {
                                early[0] = streaks.len() as f64;
                                early[1] = streaks.values().filter(|v| v.1).count() as f64;
                            }
                        }
                    }
                    if strategy.oracle() {
                        for kc in &targets {
                            let r = learner.recall(bundle, &specs, kc, at);
                            let p = peak.entry(kc.clone()).or_insert(0.0);
                            *p = p.max(r);
                        }
                    }
                    if step % PER_DAY == PER_DAY - 1
                        && !targets.is_empty()
                        && to_level.iter().any(Option::is_none)
                    {
                        let now = targets
                            .iter()
                            .map(|kc| learner.recall(bundle, &specs, kc, at))
                            .sum::<f64>()
                            / targets.len() as f64;
                        for (k, level) in LEVELS.iter().enumerate() {
                            if to_level[k].is_none() && now >= *level {
                                to_level[k] = Some(answered);
                            }
                        }
                    }
                }
                let retention = [0i64, 7, 30].map(|days| {
                    let at = Timestamp(end.0 + days * DAY_MS);
                    if targets.is_empty() {
                        return f64::NAN;
                    }
                    targets
                        .iter()
                        .map(|kc| learner.recall(bundle, &specs, kc, at))
                        .sum::<f64>()
                        / targets.len() as f64
                });
                let long = [90i64, 180].map(|days| {
                    let at = Timestamp(end.0 + days * DAY_MS);
                    if targets.is_empty() {
                        return f64::NAN;
                    }
                    targets
                        .iter()
                        .map(|kc| learner.recall(bundle, &specs, kc, at))
                        .sum::<f64>()
                        / targets.len() as f64
                });
                let later = Timestamp(end.0 + 30 * DAY_MS);
                let recall30 = targets
                    .iter()
                    .map(|kc| (kc.clone(), learner.recall(bundle, &specs, kc, later)))
                    .collect();
                runs.push(LearnerRun {
                    recall30,
                    targets: targets.len(),
                    answered,
                    retention,
                    predictions,
                    prediction_context,
                    per_day,
                    checkpoints,
                    long,
                    to_level,
                    early,
                    early_phases,
                    hard: [ever_hard, state.kcs.values().filter(|k| k.hard).count()],
                    untouched: targets
                        .iter()
                        .filter(|kc| !counts.contains_key(*kc))
                        .count(),
                    mastered,
                    passed,
                    kc_days,
                    trace,
                });
            }
            cells.push(Cell {
                truth,
                strategy,
                runs,
            });
        }
    }
    let _ = SubjectId::new("en");
    cells
}

/// (mastered, passed, hard) of `kc` in the core's state.
fn flags(state: &State, kc: &KcId) -> (bool, bool, bool) {
    state.kcs.get(kc).map_or((false, false, false), |k| {
        (k.ever_mastered, k.passed, k.hard)
    })
}

// ---------------------------------------------------------------------------
// Report
// ---------------------------------------------------------------------------

fn brier(predictions: &[(f64, bool)]) -> f64 {
    predictions
        .iter()
        .map(|(p, y)| {
            let e = p - f64::from(u8::from(*y));
            e * e
        })
        .sum::<f64>()
        / predictions.len().max(1) as f64
}

/// Area under the ROC curve by ranks (ties count half).
fn auc(predictions: &[(f64, bool)]) -> f64 {
    let mut sorted: Vec<(f64, bool)> = predictions.to_vec();
    sorted.sort_by(|a, b| a.0.total_cmp(&b.0));
    let positives = sorted.iter().filter(|(_, y)| *y).count() as f64;
    let negatives = sorted.len() as f64 - positives;
    if positives == 0.0 || negatives == 0.0 {
        return f64::NAN;
    }
    let mut rank_sum = 0.0;
    let mut i = 0;
    while i < sorted.len() {
        let mut j = i;
        while j < sorted.len() && sorted[j].0.total_cmp(&sorted[i].0).is_eq() {
            j += 1;
        }
        let average_rank = (i + 1 + j) as f64 / 2.0;
        rank_sum += average_rank * sorted[i..j].iter().filter(|(_, y)| *y).count() as f64;
        i = j;
    }
    (rank_sum - positives * (positives + 1.0) / 2.0) / (positives * negatives)
}

fn cell(cells: &[Cell], truth: Truth, strategy: Strategy) -> &Cell {
    cells
        .iter()
        .find(|c| c.truth == truth && c.strategy == strategy)
        .expect("every truth and strategy ran")
}

/// Paired per-learner differences `a − b` of retention `k`, learners with
/// targets only.
fn paired(a: &Cell, b: &Cell, k: usize) -> Vec<f64> {
    a.runs
        .iter()
        .zip(&b.runs)
        .filter(|(x, _)| x.targets > 0)
        .map(|(x, y)| x.retention[k] - y.retention[k])
        .collect()
}

fn mean_of(cell: &Cell, k: usize) -> f64 {
    let v: Vec<f64> = cell
        .runs
        .iter()
        .filter(|r| r.targets > 0)
        .map(|r| r.retention[k])
        .collect();
    v.iter().sum::<f64>() / v.len().max(1) as f64
}

fn interval(b: Option<&BootstrapMean>) -> String {
    match b {
        Some(b) => format!(
            "{:+.3} [{}, {}]",
            b.point,
            b.low95.map_or("—".into(), |v| format!("{v:+.3}")),
            b.high95.map_or("—".into(), |v| format!("{v:+.3}")),
        ),
        None => "—".into(),
    }
}

pub fn report(cells: &[Cell], spec: Spec) -> String {
    let mut out = String::new();
    let _ = writeln!(
        out,
        "Offline validation: {} learners per true learner, {} answers ({} per day), seed {}.\n",
        spec.learners, spec.steps, PER_DAY, spec.seed
    );
    let mut c1 = 0;
    let mut c2 = 0;
    let mut c3 = 0;
    let mut c4 = 0;
    for truth in Truth::ALL {
        let _ = writeln!(out, "## {}\n", truth.name());
        let _ = writeln!(out, "| strategy | answered | R0 | R7 | R30 |");
        let _ = writeln!(out, "|---|--:|--:|--:|--:|");
        for strategy in Strategy::ALL {
            let c = cell(cells, truth, strategy);
            let answered = c.runs.iter().map(|r| r.answered).sum::<usize>() as f64
                / c.runs.len().max(1) as f64;
            let _ = writeln!(
                out,
                "| {} | {:.0} | {:.3} | {:.3} | {:.3} |",
                strategy.name(),
                answered,
                mean_of(c, 0),
                mean_of(c, 1),
                mean_of(c, 2)
            );
        }
        let product = cell(cells, truth, Strategy::Product);
        let leitner = cell(cells, truth, Strategy::Leitner);
        let textbook = cell(cells, truth, Strategy::Textbook);
        let _ = writeln!(out, "\nPaired differences, mean [95% CI]:\n");
        let _ = writeln!(out, "| | R0 | R7 | R30 |");
        let _ = writeln!(out, "|---|--:|--:|--:|");
        let mut vs_leitner_30 = None;
        let mut vs_textbook_30 = None;
        for (label, other) in [("S4 − S1", leitner), ("S4 − S0", textbook)] {
            let mut row = format!("| {label} |");
            for k in 0..3 {
                let b = bootstrap_mean(&paired(product, other, k), spec.seed, BOOTSTRAP_RESAMPLES);
                let _ = write!(row, " {} |", interval(b.as_ref()));
                if k == 2 {
                    if other.strategy == Strategy::Leitner {
                        vs_leitner_30 = b;
                    } else {
                        vs_textbook_30 = b;
                    }
                }
            }
            let _ = writeln!(out, "{row}");
        }
        let low = |b: &Option<BootstrapMean>| {
            b.as_ref()
                .and_then(|b| b.low95)
                .unwrap_or(f64::NEG_INFINITY)
        };
        let pass1 = low(&vs_leitner_30) > -0.03;
        let pass2 = low(&vs_textbook_30) > 0.0;
        let pass3 = low(&vs_leitner_30) > 0.0;
        let core: Vec<(f64, bool)> = product
            .runs
            .iter()
            .flat_map(|r| r.predictions.iter().map(|(p, _, y)| (*p, *y)))
            .collect();
        let naive: Vec<(f64, bool)> = product
            .runs
            .iter()
            .flat_map(|r| r.predictions.iter().map(|(_, p, y)| (*p, *y)))
            .collect();
        let (b_core, b_naive, a_core, a_naive) =
            (brier(&core), brier(&naive), auc(&core), auc(&naive));
        let pass4 = b_core < b_naive && a_core > a_naive;
        let _ = writeln!(
            out,
            "\nCalibration on S4 answers ({}): Brier core {:.4} vs naive {:.4}; AUC core {:.3} vs naive {:.3}.\n",
            core.len(),
            b_core,
            b_naive,
            a_core,
            a_naive
        );
        let mark = |b: bool| if b { "pass" } else { "FAIL" };
        let _ = writeln!(
            out,
            "C1 {} · C2 {} · C3 {} · C4 {}\n",
            mark(pass1),
            mark(pass2),
            mark(pass3),
            mark(pass4)
        );
        c1 += usize::from(pass1);
        c2 += usize::from(pass2);
        c3 += usize::from(pass3);
        c4 += usize::from(pass4);
    }
    let n = Truth::ALL.len();
    let _ = writeln!(out, "## Verdict (criteria in README)\n");
    let _ = writeln!(
        out,
        "- C1 non-inferiority to Leitner, all {n} required: {c1}/{n} → {}",
        if c1 == n { "PASS" } else { "FAIL" }
    );
    let _ = writeln!(
        out,
        "- C2 better than textbook, ≥3 of {n}: {c2}/{n} → {}",
        if c2 >= 3 { "PASS" } else { "FAIL" }
    );
    let _ = writeln!(
        out,
        "- C3 better than Leitner, ≥3 of {n}: {c3}/{n} → {}",
        if c3 >= 3 { "PASS" } else { "FAIL" }
    );
    let _ = writeln!(
        out,
        "- C4 model informative, ≥3 of {n}: {c4}/{n} → {}",
        if c4 >= 3 { "PASS" } else { "FAIL" }
    );
    out.push_str(&learned_report(cells));
    out.push_str(&checkpoint_report(cells, spec));
    out
}

/// How often the core calls a topic learned when it is not: false mastery
/// per answer (docs/03), and the same for the course rule. S4 answers; the
/// interval resamples learners.
fn learned_report(cells: &[Cell]) -> String {
    let mut out = String::from(
        "\n## False mastery on S4 (docs/03: true share right 7 days later below 0.7)\n\n\
         | learner | mastered per learner | answers to mastery, median | false mastery [95% CI] | passed per learner | false pass [95% CI] | hard: ever / at the end | never practised |\n\
         |---|--:|--:|--:|--:|--:|--:|--:|\n",
    );
    for truth in Truth::ALL {
        let s4 = cell(cells, truth, Strategy::Product);
        let n = s4.runs.len().max(1) as f64;
        let share = |of: &dyn Fn(&LearnerRun) -> &Vec<Verdict7>| {
            let rows: Vec<(usize, bool)> = s4
                .runs
                .iter()
                .enumerate()
                .flat_map(|(i, r)| of(r).iter().map(move |v| (i, v.rate < FALSE_BELOW)))
                .collect();
            let bad = rows.iter().filter(|r| r.1).count() as f64;
            let (low, high) = learner_cluster_bootstrap(&rows);
            (
                rows.len() as f64 / n,
                format!(
                    "{:.1}% [{:.1}, {:.1}]",
                    100.0 * bad / rows.len().max(1) as f64,
                    100.0 * low,
                    100.0 * high
                ),
            )
        };
        let mut answers: Vec<usize> = s4
            .runs
            .iter()
            .flat_map(|r| r.mastered.iter().map(|v| v.answers))
            .collect();
        answers.sort_unstable();
        let median = answers
            .get(answers.len() / 2)
            .map_or("—".to_owned(), ToString::to_string);
        let (mastered, false_mastery) = share(&|r| &r.mastered);
        let (passed, false_pass) = share(&|r| &r.passed);
        let mean =
            |f: &dyn Fn(&LearnerRun) -> usize| s4.runs.iter().map(|r| f(r) as f64).sum::<f64>() / n;
        let _ = writeln!(
            out,
            "| {} | {mastered:.1} | {median} | {false_mastery} | {passed:.1} | {false_pass} | {:.2} / {:.2} | {:.2} |",
            truth.name(),
            mean(&|r| r.hard[0]),
            mean(&|r| r.hard[1]),
            mean(&|r| r.untouched),
        );
    }
    out
}

/// Secondary measure: R30 as if study stopped after each checkpoint, and at
/// the end; paired differences of S4 to the baselines. Not a criterion.
fn checkpoint_report(cells: &[Cell], spec: Spec) -> String {
    let mut out = String::new();
    let points: Vec<usize> = CHECKPOINTS
        .iter()
        .copied()
        .filter(|&c| c < spec.steps)
        .collect();
    if points.is_empty() {
        return out;
    }
    let value = |r: &LearnerRun, k: usize| -> Option<f64> {
        if r.targets == 0 {
            None
        } else if k < points.len() {
            r.checkpoints.get(k).copied()
        } else {
            Some(r.retention[2])
        }
    };
    let mut header = String::from("| strategy |");
    let mut rule = String::from("|---|");
    for c in &points {
        let _ = write!(header, " after {c} |");
        rule.push_str("--:|");
    }
    let _ = write!(header, " after {} |", spec.steps);
    rule.push_str("--:|");
    let _ = writeln!(
        out,
        "\n## Secondary: R30 if study stopped after N answers (not a criterion)\n"
    );
    for truth in Truth::ALL {
        let _ = writeln!(out, "### {}\n\n{header}\n{rule}", truth.name());
        for strategy in Strategy::ALL {
            let c = cell(cells, truth, strategy);
            let mut row = format!("| {} |", strategy.name());
            for k in 0..=points.len() {
                let v: Vec<f64> = c.runs.iter().filter_map(|r| value(r, k)).collect();
                let _ = write!(
                    row,
                    " {:.3} |",
                    v.iter().sum::<f64>() / v.len().max(1) as f64
                );
            }
            let _ = writeln!(out, "{row}");
        }
        let product = cell(cells, truth, Strategy::Product);
        for (label, other) in [
            ("S4 − S1", cell(cells, truth, Strategy::Leitner)),
            ("S4 − S0", cell(cells, truth, Strategy::Textbook)),
        ] {
            let mut row = format!("| {label} |");
            for k in 0..=points.len() {
                let d: Vec<f64> = product
                    .runs
                    .iter()
                    .zip(&other.runs)
                    .filter_map(|(a, b)| Some(value(a, k)? - value(b, k)?))
                    .collect();
                let b = bootstrap_mean(&d, spec.seed, BOOTSTRAP_RESAMPLES);
                let _ = write!(row, " {} |", interval(b.as_ref()));
            }
            let _ = writeln!(out, "{row}");
        }
        out.push('\n');
    }
    out
}

/// Sanity of the true learners alone, with no strategy comparison: every
/// slot round-robin for the whole study, then retention. Used to check that
/// a learner kind is neither saturated nor hopeless before the run.
pub fn sanity(bundle: &Bundle, learners: usize, steps: usize, seed: u64) -> String {
    let specs = slots(bundle);
    let kcs: Vec<KcId> = learning_kcs(bundle)
        .iter()
        .map(|e| e.kc.id.clone())
        .collect();
    let study_days = steps.div_ceil(PER_DAY) as i64;
    let end = Timestamp(T0.0 + study_days * DAY_MS);
    let mut out = String::new();
    for truth in Truth::ALL {
        let mut sums = [0.0; 4];
        let mut correct = 0usize;
        let mut total = 0usize;
        for index in 0..learners {
            let mut learner = Learner::new(truth, bundle, &specs, index, seed);
            sums[0] += kcs
                .iter()
                .map(|kc| learner.recall(bundle, &specs, kc, T0))
                .sum::<f64>()
                / kcs.len() as f64;
            let mut rng = SplitMix64::new(seed ^ index as u64);
            let mut clock = T0.0;
            for step in 0..steps {
                let at = schedule(&mut rng, &mut clock, step);
                let (_, ok) = learner.respond(bundle, &specs[step % specs.len()], at);
                correct += usize::from(ok);
                total += 1;
            }
            for (k, days) in [0i64, 7, 30].into_iter().enumerate() {
                let at = Timestamp(end.0 + days * DAY_MS);
                sums[k + 1] += kcs
                    .iter()
                    .map(|kc| learner.recall(bundle, &specs, kc, at))
                    .sum::<f64>()
                    / kcs.len() as f64;
            }
        }
        let n = learners as f64;
        let _ = writeln!(
            out,
            "{:12} start {:.3}  end {:.3}  +7d {:.3}  +30d {:.3}  share correct {:.3}",
            truth.name(),
            sums[0] / n,
            sums[1] / n,
            sums[2] / n,
            sums[3] / n,
            correct as f64 / total as f64
        );
    }
    out
}

/// Exploratory, not part of the pre-registered criteria: where each
/// strategy spends its answers over the study days, and on which KCs.
pub fn explore(cells: &[Cell]) -> String {
    let mut out = String::new();
    for c in cells {
        let n = c.runs.len().max(1) as f64;
        let days = c.runs.first().map_or(0, |r| r.per_day.len());
        let mut per_day = vec![0.0; days];
        let mut kc_total: BTreeMap<&KcId, f64> = BTreeMap::new();
        let mut kc_active_days: BTreeMap<&KcId, f64> = BTreeMap::new();
        let mut kc_last_day: BTreeMap<&KcId, f64> = BTreeMap::new();
        for r in &c.runs {
            for (d, v) in r.per_day.iter().enumerate() {
                per_day[d] += f64::from(*v) / n;
            }
            for (kc, v) in &r.kc_days {
                *kc_total.entry(kc).or_default() += f64::from(v.iter().sum::<u32>()) / n;
                *kc_active_days.entry(kc).or_default() +=
                    v.iter().filter(|x| **x > 0).count() as f64 / n;
                let last = v
                    .iter()
                    .rposition(|x| *x > 0)
                    .map_or(0.0, |d| d as f64 + 1.0);
                *kc_last_day.entry(kc).or_default() += last / n;
            }
        }
        let _ = writeln!(out, "{} / {}", c.truth.name(), c.strategy.name());
        let _ = writeln!(
            out,
            "  answers per day: {}",
            per_day
                .iter()
                .map(|v| format!("{v:.0}"))
                .collect::<Vec<_>>()
                .join(" ")
        );
        for (kc, total) in &kc_total {
            let short = kc.as_str().rsplit('.').next().unwrap_or("");
            let _ = writeln!(
                out,
                "  {short:16} answers {total:6.1}  days practised {:4.1}  last day {:4.1}",
                kc_active_days[kc], kc_last_day[kc]
            );
        }
    }
    out
}

/// The next slot of `kc`, round-robin.
fn next_slot(
    by_kc: &BTreeMap<KcId, Vec<usize>>,
    cursor: &mut BTreeMap<KcId, usize>,
    kc: &KcId,
) -> Option<usize> {
    let list = by_kc.get(kc).filter(|l| !l.is_empty())?;
    let c = cursor.entry(kc.clone()).or_insert(0);
    let i = list[*c % list.len()];
    *c += 1;
    Some(i)
}

/// Exploratory: S4 − S0 and S4 − S1 in R30 under hetero, per archetype
/// (learner `index % 6` in `Archetype::ALL` order).
pub fn archetype_report(cells: &[Cell], spec: Spec) -> String {
    use crate::hetero::Archetype;
    let mut out = String::from(
        "| archetype | n | S0 R30 | S4 R30 | S4 − S0 | S4 − S1 | S4 answered |\n|---|--:|--:|--:|--:|--:|--:|\n",
    );
    let s0 = cell(cells, Truth::Hetero, Strategy::Textbook);
    let s1 = cell(cells, Truth::Hetero, Strategy::Leitner);
    let s4 = cell(cells, Truth::Hetero, Strategy::Product);
    for (a, arch) in Archetype::ALL.iter().enumerate() {
        let idx: Vec<usize> = (0..s4.runs.len())
            .filter(|i| i % Archetype::ALL.len() == a && s4.runs[*i].targets > 0)
            .collect();
        let mean = |c: &Cell| {
            idx.iter().map(|&i| c.runs[i].retention[2]).sum::<f64>() / idx.len().max(1) as f64
        };
        let d = |c: &Cell| -> Vec<f64> {
            idx.iter()
                .map(|&i| s4.runs[i].retention[2] - c.runs[i].retention[2])
                .collect()
        };
        let answered =
            idx.iter().map(|&i| s4.runs[i].answered as f64).sum::<f64>() / idx.len().max(1) as f64;
        let _ = writeln!(
            out,
            "| {arch:?} | {} | {:.3} | {:.3} | {} | {} | {answered:.0} |",
            idx.len(),
            mean(s0),
            mean(s4),
            interval(bootstrap_mean(&d(s0), spec.seed, BOOTSTRAP_RESAMPLES).as_ref()),
            interval(bootstrap_mean(&d(s1), spec.seed, BOOTSTRAP_RESAMPLES).as_ref())
        );
    }
    // Per KC, strong archetypes (Spiky, Guesser, Steady): mean R30 and
    // answers under S0 and S4, the largest S0 − S4 gaps first.
    let strong: Vec<usize> = (0..s4.runs.len())
        .filter(|i| {
            matches!(
                Archetype::ALL[i % Archetype::ALL.len()],
                Archetype::Spiky | Archetype::Guesser | Archetype::Steady
            )
        })
        .collect();
    let mut per: BTreeMap<KcId, [f64; 7]> = BTreeMap::new();
    for &i in &strong {
        for (kc, r4) in &s4.runs[i].recall30 {
            let r0 = s0.runs[i].recall30.get(kc).copied().unwrap_or(0.0);
            let n4 = s4.runs[i]
                .kc_days
                .get(kc)
                .map_or(0, |v| v.iter().sum::<u32>());
            let n0 = s0.runs[i]
                .kc_days
                .get(kc)
                .map_or(0, |v| v.iter().sum::<u32>());
            let e = per.entry(kc.clone()).or_default();
            let last = |v: Option<&Vec<u32>>| {
                v.and_then(|v| v.iter().rposition(|&n| n > 0))
                    .map_or(0.0, |d| d as f64)
            };
            let first = |v: Option<&Vec<u32>>| {
                v.and_then(|v| v.iter().position(|&n| n > 0))
                    .map_or(0.0, |d| d as f64)
            };
            e[0] += r0;
            e[1] += r4;
            e[2] += f64::from(n0);
            e[3] += f64::from(n4);
            e[4] += 1.0;
            e[5] += last(s0.runs[i].kc_days.get(kc)) - first(s0.runs[i].kc_days.get(kc));
            e[6] += last(s4.runs[i].kc_days.get(kc)) - first(s4.runs[i].kc_days.get(kc));
            let _ = (first, last);
        }
    }
    let mut rows: Vec<_> = per.into_iter().collect();
    rows.sort_by(|a, b| ((b.1[0] - b.1[1]) / b.1[4]).total_cmp(&((a.1[0] - a.1[1]) / a.1[4])));
    let _ = writeln!(
        out,
        "\n| KC (strong archetypes) | targets | S0 R30 | S4 R30 | S0 answers | S4 answers | S0 span d | S4 span d |\n|---|--:|--:|--:|--:|--:|--:|--:|"
    );
    for (kc, v) in rows.iter().take(14) {
        let n = v[4];
        let _ = writeln!(
            out,
            "| {} | {n:.0} | {:.2} | {:.2} | {:.0} | {:.0} | {:.0} | {:.0} |",
            kc.as_str().rsplit('.').next().unwrap_or(""),
            v[0] / n,
            v[1] / n,
            v[2] / n,
            v[3] / n,
            v[5] / n,
            v[6] / n
        );
    }
    out
}

/// Exploratory ablation table: retention at +30 days and each strategy's
/// paired difference against S1 Leitner, per true learner.
pub fn ablation_report(cells: &[Cell], spec: Spec) -> String {
    let mut out = String::new();
    let _ = writeln!(
        out,
        "Ablations (exploratory): {} learners, {} answers, seed {}. R30 and the paired difference to S1 Leitner, mean [95% CI].\n",
        spec.learners, spec.steps, spec.seed
    );
    for truth in Truth::ALL {
        let _ = writeln!(out, "## {}\n", truth.name());
        let _ = writeln!(
            out,
            "| strategy | answered | R30 | − S1 Leitner | − S0 textbook |"
        );
        let _ = writeln!(out, "|---|--:|--:|--:|--:|");
        let leitner = cell(cells, truth, Strategy::Leitner);
        let textbook = cell(cells, truth, Strategy::Textbook);
        for &strategy in spec.strategies {
            let c = cell(cells, truth, strategy);
            let answered = c.runs.iter().map(|r| r.answered).sum::<usize>() as f64
                / c.runs.len().max(1) as f64;
            let diff = if strategy == Strategy::Leitner {
                "—".to_owned()
            } else {
                interval(
                    bootstrap_mean(&paired(c, leitner, 2), spec.seed, BOOTSTRAP_RESAMPLES).as_ref(),
                )
            };
            let vs_textbook = if strategy == Strategy::Textbook {
                "—".to_owned()
            } else {
                interval(
                    bootstrap_mean(&paired(c, textbook, 2), spec.seed, BOOTSTRAP_RESAMPLES)
                        .as_ref(),
                )
            };
            let _ = writeln!(
                out,
                "| {} | {:.0} | {:.3} | {} | {} |",
                strategy.name(),
                answered,
                mean_of(c, 2),
                diff,
                vs_textbook
            );
        }
        let _ = writeln!(out);
    }
    out
}

/// Day-by-day view of the first learners under each strategy: answers per
/// KC that day, the core's progress / R / mastery and the true recall.
pub fn trace_report(cells: &[Cell], learners: usize) -> String {
    let mut out = String::new();
    for c in cells {
        for (index, r) in c.runs.iter().take(learners).enumerate() {
            let _ = writeln!(
                out,
                "### {} / {} / learner {index}",
                c.truth.name(),
                c.strategy.name()
            );
            for (day, snapshot) in r.trace.iter().enumerate() {
                let mut line = format!("d{:02}", day + 1);
                for (kc, (progress, rr, m, truth)) in snapshot {
                    let short: String = kc
                        .as_str()
                        .rsplit('.')
                        .next()
                        .unwrap_or("")
                        .chars()
                        .take(8)
                        .collect();
                    let n = r
                        .kc_days
                        .get(kc)
                        .and_then(|v| v.get(day))
                        .copied()
                        .unwrap_or(0);
                    let p: String = progress.chars().take(5).collect();
                    let _ = write!(
                        line,
                        " | {short:8} {n:2} {p:5} R{rr:.2} M{m:.2} T{truth:.2}"
                    );
                }
                let _ = writeln!(out, "{line}");
            }
        }
    }
    out
}

/// Median answers to a level, learners who never reached it counted as
/// "more than the whole study"; `None` when the median itself is not reached.
fn median_to_level(cell: &Cell, k: usize) -> Option<usize> {
    let mut v: Vec<usize> = cell
        .runs
        .iter()
        .filter(|r| r.targets > 0)
        .map(|r| r.to_level[k].unwrap_or(usize::MAX))
        .collect();
    if v.is_empty() {
        return None;
    }
    v.sort_unstable();
    let m = v[(v.len() - 1) / 2];
    (m != usize::MAX).then_some(m)
}

fn share_reached(cell: &Cell, k: usize) -> f64 {
    let with: Vec<&LearnerRun> = cell.runs.iter().filter(|r| r.targets > 0).collect();
    with.iter().filter(|r| r.to_level[k].is_some()).count() as f64 / with.len().max(1) as f64
}

/// Mean of a per-learner value over learners with targets.
fn mean_by(cell: &Cell, f: impl Fn(&LearnerRun) -> f64) -> f64 {
    let v: Vec<f64> = cell.runs.iter().filter(|r| r.targets > 0).map(f).collect();
    v.iter().sum::<f64>() / v.len().max(1) as f64
}

/// Paired per-learner differences of a per-learner value.
fn paired_by(a: &Cell, b: &Cell, f: impl Fn(&LearnerRun) -> f64) -> Vec<f64> {
    a.runs
        .iter()
        .zip(&b.runs)
        .filter(|(x, _)| x.targets > 0)
        .map(|(x, y)| f(x) - f(y))
        .collect()
}

/// Extended measurement (`validate extended`, `tools/sim/bench/extended-v1/`):
/// both textbooks, retention up to 180 days after the study, and answers to
/// a level. Descriptive; the pre-registered criteria stay in [`report`].
pub fn extended_report(cells: &[Cell], spec: Spec) -> String {
    let mut out = String::new();
    let _ = writeln!(
        out,
        "Extended measurement: {} learners per true learner, {} answers ({} per day), seed {}.\n\nR = mean true recall over the learner's target topics, right after the study (R0) and 30 / 90 / 180 days later without study. \"Answers to 50% / 70%\": median answers until that mean, read at the end of each day, first reached; > {} when fewer than half the learners reached it; in brackets the share of learners who reached it.",
        spec.learners, spec.steps, PER_DAY, spec.seed, spec.steps
    );
    let r = |k: usize| move |x: &LearnerRun| x.retention[k];
    let l = |k: usize| move |x: &LearnerRun| x.long[k];
    for truth in Truth::ALL {
        let _ = writeln!(out, "\n## {}\n", truth.name());
        let _ = writeln!(
            out,
            "| strategy | answered | R0 | R30 | R90 | R180 | answers to 50% | answers to 70% |"
        );
        let _ = writeln!(out, "|---|--:|--:|--:|--:|--:|--:|--:|");
        for &strategy in spec.strategies {
            let c = cell(cells, truth, strategy);
            let to = |k: usize| {
                median_to_level(c, k).map_or(format!("> {}", spec.steps), |m| m.to_string())
                    + &format!(" ({:.0}%)", 100.0 * share_reached(c, k))
            };
            let _ = writeln!(
                out,
                "| {} | {:.0} | {:.3} | {:.3} | {:.3} | {:.3} | {} | {} |",
                strategy.name(),
                mean_by(c, |x| x.answered as f64),
                mean_by(c, r(0)),
                mean_by(c, r(2)),
                mean_by(c, l(0)),
                mean_by(c, l(1)),
                to(0),
                to(1),
            );
        }
        let _ = writeln!(
            out,
            "\nAfter {EARLY} answers (diagnostic): | strategy | targets | started | passed | answers before pass | after pass | non-target |"
        );
        for &strategy in spec.strategies {
            let c = cell(cells, truth, strategy);
            let _ = writeln!(
                out,
                "| {} | {:.1} | {:.1} | {:.1} | {:.0} | {:.0} | {:.0} |",
                strategy.name(),
                mean_by(c, |x| x.targets as f64),
                mean_by(c, |x| x.early[0]),
                mean_by(c, |x| x.early[1]),
                mean_by(c, |x| x.early[2]),
                mean_by(c, |x| x.early[3]),
                mean_by(c, |x| x.early[4]),
            );
        }
        let s4 = cell(cells, truth, Strategy::Product);
        let mut phases: BTreeMap<String, f64> = BTreeMap::new();
        let n = s4.runs.iter().filter(|r| r.targets > 0).count().max(1) as f64;
        for r in s4.runs.iter().filter(|r| r.targets > 0) {
            for (k, v) in &r.early_phases {
                *phases.entry(k.clone()).or_default() += v / n;
            }
        }
        let _ = writeln!(
            out,
            "\nS4 answers on passed targets in the first {EARLY}, by phase: {}",
            phases
                .iter()
                .map(|(k, v)| format!("{k} {v:.0}"))
                .collect::<Vec<_>>()
                .join(", ")
        );
        out.push_str(&c4_breakdown(s4));
        let _ = writeln!(out, "\nPaired differences, mean [95% CI]:\n");
        let _ = writeln!(out, "| | R30 | R90 | R180 |");
        let _ = writeln!(out, "|---|--:|--:|--:|");
        for &other in spec.strategies {
            if other == Strategy::Product {
                continue;
            }
            let o = cell(cells, truth, other);
            let ci = |f: &dyn Fn(&LearnerRun) -> f64| {
                interval(
                    bootstrap_mean(&paired_by(s4, o, f), spec.seed, BOOTSTRAP_RESAMPLES).as_ref(),
                )
            };
            let _ = writeln!(
                out,
                "| S4 − {} | {} | {} | {} |",
                other.name(),
                ci(&r(2)),
                ci(&l(0)),
                ci(&l(1)),
            );
        }
    }
    out
}

/// C4 diagnostic: Brier of the core and of the naive predictor on S4
/// answers, by how many answers the learner had on the KC before and by the
/// days since the last one, plus calibration of the core by predicted p.
/// One genuine S4 answer: (core p, naive p, correct) and (earlier answers
/// on the KC, days since the last one).
type C4Row = ((f64, f64, bool), (u32, f64));

fn c4_breakdown(s4: &Cell) -> String {
    let mut out = String::new();
    let rows: Vec<C4Row> = s4
        .runs
        .iter()
        .flat_map(|r| {
            r.predictions
                .iter()
                .copied()
                .zip(r.prediction_context.iter().copied())
        })
        .collect();
    let brier_of = |v: &[&C4Row], core: bool| {
        v.iter()
            .map(|((c, n, y), _)| {
                let p = if core { *c } else { *n };
                let y = f64::from(u8::from(*y));
                (p - y) * (p - y)
            })
            .sum::<f64>()
            / v.len().max(1) as f64
    };
    let core: Vec<(f64, bool)> = rows.iter().map(|((c, _, y), _)| (*c, *y)).collect();
    let naive: Vec<(f64, bool)> = rows.iter().map(|((_, n, y), _)| (*n, *y)).collect();
    let _ = writeln!(
        out,
        "\nC4 overall: Brier core {:.4} vs naive {:.4}; AUC core {:.3} vs naive {:.3}.",
        brier(&core),
        brier(&naive),
        auc(&core),
        auc(&naive)
    );
    let _ = writeln!(
        out,
        "\nC4 by earlier answers on the KC: | earlier | answers | Brier core | Brier naive | mean p core | correct |"
    );
    for (label, lo, hi) in [
        ("0", 0, 0),
        ("1-2", 1, 2),
        ("3-5", 3, 5),
        ("6-10", 6, 10),
        ("11-30", 11, 30),
        ("31+", 31, u32::MAX),
    ] {
        let v: Vec<_> = rows
            .iter()
            .filter(|(_, (n, _))| *n >= lo && *n <= hi)
            .collect();
        if v.is_empty() {
            continue;
        }
        let mp = v.iter().map(|((c, _, _), _)| c).sum::<f64>() / v.len() as f64;
        let acc = v.iter().filter(|((_, _, y), _)| *y).count() as f64 / v.len() as f64;
        let _ = writeln!(
            out,
            "| {label} | {} | {:.4} | {:.4} | {:.3} | {:.3} |",
            v.len(),
            brier_of(&v, true),
            brier_of(&v, false),
            mp,
            acc
        );
    }
    let _ = writeln!(
        out,
        "\nC4 by days since the last answer on the KC: | gap | answers | Brier core | Brier naive | mean p core | correct |"
    );
    for (label, lo, hi) in [
        ("same session (<0.1 d)", 0.0, 0.1),
        ("0.1-1 d", 0.1, 1.0),
        ("1-3 d", 1.0, 3.0),
        ("3-10 d", 3.0, 10.0),
        ("10+ d", 10.0, f64::MAX),
    ] {
        let v: Vec<_> = rows
            .iter()
            .filter(|(_, (_, g))| *g >= lo && *g < hi)
            .collect();
        if v.is_empty() {
            continue;
        }
        let mp = v.iter().map(|((c, _, _), _)| c).sum::<f64>() / v.len() as f64;
        let acc = v.iter().filter(|((_, _, y), _)| *y).count() as f64 / v.len() as f64;
        let _ = writeln!(
            out,
            "| {label} | {} | {:.4} | {:.4} | {:.3} | {:.3} |",
            v.len(),
            brier_of(&v, true),
            brier_of(&v, false),
            mp,
            acc
        );
    }
    let _ = writeln!(
        out,
        "\nCore calibration: | predicted p | answers | mean p | correct |"
    );
    for b in 0..10 {
        let lo = f64::from(b) / 10.0;
        let hi = lo + 0.1;
        let v: Vec<_> = rows
            .iter()
            .filter(|((c, _, _), _)| *c >= lo && (*c < hi || (b == 9 && *c <= 1.0)))
            .collect();
        if v.is_empty() {
            continue;
        }
        let mp = v.iter().map(|((c, _, _), _)| c).sum::<f64>() / v.len() as f64;
        let acc = v.iter().filter(|((_, _, y), _)| *y).count() as f64 / v.len() as f64;
        let _ = writeln!(
            out,
            "| {lo:.1}-{hi:.1} | {} | {mp:.3} | {acc:.3} |",
            v.len()
        );
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn bundle() -> Bundle {
        let path = concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/../../content/bench/v4/bundle.json"
        );
        serde_json::from_str(&std::fs::read_to_string(path).unwrap()).unwrap()
    }

    /// v1–v9 sent typed answers whose time to the first character plus
    /// typing exceeded the whole: the core counted none of them for fluency,
    /// so almost no topic could be mastered.
    #[test]
    fn answer_times_add_up() {
        let bundle = bundle();
        let specs = slots(&bundle);
        for truth in Truth::ALL {
            let mut learner = Learner::new(truth, &bundle, &specs, 0, 1);
            for spec in &specs {
                let (a, _) = learner.respond(&bundle, spec, T0);
                let parts = a.first_input_ms.unwrap() + a.typing_ms.unwrap();
                assert!(parts <= a.latency_ms, "{truth:?} {}: {a:?}", spec.item.id);
            }
        }
    }

    /// The chance that false mastery is judged by is the one answers are
    /// drawn with.
    #[test]
    fn answers_come_at_the_stated_chance() {
        let bundle = bundle();
        let specs = slots(&bundle);
        let spec = &specs[0];
        for truth in Truth::ALL {
            let (mut right, mut expected) = (0.0, 0.0);
            for index in 0..4_000 {
                let mut learner = Learner::new(truth, &bundle, &specs, index, 7);
                expected += learner.rate(&bundle, &[spec], T0);
                right += f64::from(u8::from(learner.respond(&bundle, spec, T0).1));
            }
            let gap = (right - expected) / 4_000.0;
            assert!(gap.abs() < 0.03, "{truth:?}: {gap:+.3}");
        }
    }
}
