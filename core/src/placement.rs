//! The short adaptive placement check (`docs/04-placement-planner.md`,
//! «Placement: требования и этапы», stage 3 without the propagation term).
//!
//! It picks live items from the bundle by expected information gain per second
//! from the [`KnowledgeModel`], and the caller folds every answer as an
//! ordinary `answer` event with `context: placement`. The result is one
//! overall level (stage 1): ten answers over thirty topics say little about
//! each topic and a lot about the learner, so the level is read from all of
//! them at once, not added up from the topics. A `placement_completed` event
//! records it, so every device folds the same profile.

use alloc::collections::{BTreeMap, BTreeSet};
use alloc::vec::Vec;
use serde::{Deserialize, Serialize};

use crate::bundle::{Bundle, KcEntry, KcStatus};
use crate::event::PlacementSource;
use crate::ids::{DomainId, FamilyId, ItemRef, SubjectId};
use crate::item::{ItemKindTag, KcRole};
use crate::model::derived::Level;
use crate::model::{KnowledgeModel, State, math};
use crate::value::Timestamp;

/// Hard cap on checked items; the check usually stops earlier.
pub const MAX_ITEMS: usize = 10;
/// Do not apply the variance stop before this many answers.
pub const MIN_ITEMS: usize = 4;
/// Stop once every live, teachable KC has σ below this value.
pub const STOP_SIGMA: f64 = 0.8;
/// A learner with this many answers and few correct ones exits early.
pub const BEGINNER_ITEMS: usize = 3;
pub const BEGINNER_MAX_CORRECT: u16 = 1;
pub const BEGINNER_LEVEL: f64 = 0.6;

/// Belief about the overall level before the first answer: mean and
/// deviation (there is no self-assessment screen yet).
pub const LEVEL_MEAN: f64 = 1.5;
pub const LEVEL_SIGMA: f64 = 1.5;
/// `a_L`: how sharply the chance of a right answer grows with the level.
pub const LEVEL_SLOPE: f64 = 1.7;
/// Steps of the level grid per level of the scale.
const LEVEL_GRID: u32 = 40;

/// One item and the slot that was shown. One item can have several slots.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
pub struct PlacementItem {
    pub item: ItemRef,
    pub slot: u16,
    #[serde(default)]
    pub correct: bool,
}

/// Device-local progress of one check; it is not a log event. The confirmed
/// result is `placement_completed`, and the answers are ordinary `answer`
/// events.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Placement {
    pub subject: SubjectId,
    #[serde(default)]
    pub asked: Vec<PlacementItem>,
    #[serde(default)]
    pub correct: u16,
}

/// The end of a check: the overall level, or a start from 0 for a beginner.
#[derive(Debug, Clone, PartialEq)]
pub struct PlacementResult {
    pub level: Option<Level>,
    pub start_level: f64,
    pub answered: u16,
    pub source: PlacementSource,
}

/// What the caller should show next.
#[derive(Debug, Clone, PartialEq)]
pub enum PlacementNext {
    Item {
        item: ItemRef,
        slot: u16,
    },
    Done(PlacementResult),
    /// The live bank has no automatically checked item for this subject.
    Unavailable,
}

#[derive(Debug)]
struct Candidate {
    item: ItemRef,
    slot: u16,
    score: f64,
    typed: bool,
}

/// Picks the next item, or finishes. Deterministic for the same bundle,
/// state and placement progress: ties break by item id and slot.
pub fn next(
    model: &KnowledgeModel,
    bundle: &Bundle,
    state: &State,
    placement: &Placement,
    now: Timestamp,
) -> PlacementNext {
    let live = live_kcs(bundle, &placement.subject);
    if live.is_empty() {
        return PlacementNext::Unavailable;
    }
    if let Some(level) = beginner_exit(model, bundle, placement) {
        return PlacementNext::Done(PlacementResult {
            level: Some(level),
            start_level: 0.0,
            answered: answered(placement),
            source: PlacementSource::StartFromZero,
        });
    }
    if placement.asked.len() >= MAX_ITEMS {
        return done(model, bundle, placement);
    }
    if placement.asked.len() >= MIN_ITEMS && measured(&live, state) {
        return done(model, bundle, placement);
    }

    let asked_items: BTreeSet<&ItemRef> = placement.asked.iter().map(|a| &a.item).collect();
    let mut used_families: BTreeSet<&FamilyId> = BTreeSet::new();
    let mut asked_pairs: BTreeSet<(&ItemRef, u16)> = BTreeSet::new();
    for a in &placement.asked {
        asked_pairs.insert((&a.item, a.slot));
        if let Some(p) = bundle.projection(&a.item) {
            used_families.insert(&p.family);
        }
    }
    let mut candidates: Vec<Candidate> = Vec::new();
    let mut seen_pairs: BTreeSet<(ItemRef, u16)> = BTreeSet::new();
    for entry in &live {
        let Some(items) = bundle.content.items_by_kc.get(&entry.kc.id) else {
            continue;
        };
        for item in &items.primary {
            if asked_items.contains(item) {
                continue;
            }
            let Some(projection) = bundle.projection(item) else {
                continue;
            };
            if used_families.contains(&projection.family)
                || recently_seen(state, item, model.params.unseen_days, now)
                || !auto_checked(projection.kind)
            {
                continue;
            }
            for (index, slot) in projection.slots.iter().enumerate() {
                let Ok(slot_index) = u16::try_from(index) else {
                    continue;
                };
                if !slot
                    .kcs
                    .iter()
                    .any(|k| k.kc == entry.kc.id && k.role == KcRole::Primary)
                    || asked_pairs.contains(&(item, slot_index))
                {
                    continue;
                }
                let pair = (item.clone(), slot_index);
                if !seen_pairs.insert(pair) {
                    continue;
                }
                let score = score_slot(
                    model,
                    bundle,
                    state,
                    item,
                    slot_index,
                    projection.expected_time,
                    now,
                );
                if score <= 0.0 {
                    continue;
                }
                candidates.push(Candidate {
                    item: item.clone(),
                    slot: slot_index,
                    score,
                    typed: projection.typed_input(),
                });
            }
        }
    }
    candidates.sort_by(|a, b| {
        b.score
            .total_cmp(&a.score)
            .then_with(|| b.typed.cmp(&a.typed))
            .then_with(|| a.item.cmp(&b.item))
            .then_with(|| a.slot.cmp(&b.slot))
    });
    match candidates.first() {
        Some(best) => PlacementNext::Item {
            item: best.item.clone(),
            slot: best.slot,
        },
        None if placement.asked.is_empty() => PlacementNext::Unavailable,
        None => done(model, bundle, placement),
    }
}

/// Records a checked answer. Returns `false` if the item was already asked,
/// does not belong to the subject, or is not an eligible checked item.
pub fn record(
    bundle: &Bundle,
    placement: &mut Placement,
    item: ItemRef,
    slot: u16,
    correct: bool,
) -> bool {
    if placement.asked.iter().any(|a| a.item == item) {
        return false;
    }
    let Some(projection) = bundle.projection(&item) else {
        return false;
    };
    if projection.subject != placement.subject
        || !bundle
            .content
            .items_by_kc
            .values()
            .any(|items| items.primary.contains(&item))
    {
        return false;
    }
    let Some(row) = projection.slots.get(usize::from(slot)) else {
        return false;
    };
    if !row.kcs.iter().any(|k| k.role == KcRole::Primary) {
        return false;
    }
    placement.asked.push(PlacementItem {
        item,
        slot,
        correct,
    });
    if correct {
        placement.correct = placement.correct.saturating_add(1);
    }
    true
}

fn done(model: &KnowledgeModel, bundle: &Bundle, placement: &Placement) -> PlacementNext {
    let level = overall_level(model, bundle, placement);
    PlacementNext::Done(PlacementResult {
        level,
        start_level: level.map_or(0.0, |l| l.point),
        answered: answered(placement),
        source: PlacementSource::Diagnostic,
    })
}

/// The level of a learner who should start from the basics, else `None`.
fn beginner_exit(model: &KnowledgeModel, bundle: &Bundle, placement: &Placement) -> Option<Level> {
    if placement.asked.len() < BEGINNER_ITEMS || placement.correct > BEGINNER_MAX_CORRECT {
        return None;
    }
    overall_level(model, bundle, placement).filter(|l| l.point < BEGINNER_LEVEL)
}

fn measured(live: &[&KcEntry], state: &State) -> bool {
    live.iter().all(|e| {
        state
            .kcs
            .get(&e.kc.id)
            .is_some_and(|k| libm::sqrt(k.var) < STOP_SIGMA)
    })
}

fn score_slot(
    model: &KnowledgeModel,
    bundle: &Bundle,
    state: &State,
    item: &ItemRef,
    slot: u16,
    expected_time: u32,
    now: Timestamp,
) -> f64 {
    let Some(projection) = bundle.projection(item) else {
        return 0.0;
    };
    let Some(row) = projection.slots.get(usize::from(slot)) else {
        return 0.0;
    };
    let mut score = 0.0;
    for k in &row.kcs {
        let Some(entry) = bundle.content.kcs.iter().find(|e| e.kc.id == k.kc) else {
            continue;
        };
        let Some(info) = model.information(state, bundle, item, slot, &k.kc, now) else {
            continue;
        };
        let Some(belief) = model.belief(state, bundle, &k.kc, now) else {
            continue;
        };
        let v = belief.var + model.params.process_noise;
        let reduced = v - 1.0 / (1.0 / v + info);
        score += entry.kc.importance.get() * reduced;
    }
    score / f64::from(expected_time.max(1))
}

/// The overall level after the answers so far (docs/04, «Этап 1: общий
/// уровень»): the posterior mean and 80% interval of
/// `p = g + (1 − g − s)·σ(a_L·(L − l + ½))` over a grid, where `l` is the
/// level of the item's topic. Never above the highest live topic: easy items
/// cannot show more.
pub fn overall_level(
    model: &KnowledgeModel,
    bundle: &Bundle,
    placement: &Placement,
) -> Option<Level> {
    let domain = domain_for(bundle, &placement.subject)?;
    let ceiling = ceiling_rank(bundle, &placement.subject, &domain)?;
    let slip = model.params.slip;
    let answers: Vec<(f64, f64, bool)> = placement
        .asked
        .iter()
        .filter_map(|a| {
            let projection = bundle.projection(&a.item)?;
            let slot = projection.slots.get(usize::from(a.slot))?;
            let rank = slot
                .kcs
                .iter()
                .filter(|k| k.role == KcRole::Primary)
                .filter_map(|k| bundle.content.kcs.iter().find(|e| e.kc.id == k.kc))
                .map(|e| e.level_rank)
                .max()?;
            Some((f64::from(rank), projection.guessing(a.slot), a.correct))
        })
        .collect();
    let top = bundle
        .content
        .subjects
        .iter()
        .find(|s| s.id == placement.subject)
        .map_or(0, |s| s.scale.levels.len().saturating_sub(1));
    let steps = u32::try_from(top).unwrap_or(0) * LEVEL_GRID;
    let grid: Vec<(f64, f64)> = (0..=steps)
        .map(|i| {
            let level = f64::from(i) / f64::from(LEVEL_GRID);
            let z = (level - LEVEL_MEAN) / LEVEL_SIGMA;
            let weight = answers
                .iter()
                .map(|&(rank, g, correct)| {
                    let known = math::sigmoid(LEVEL_SLOPE * (level - rank + 0.5));
                    let p = g + (1.0 - g - slip).max(0.0) * known;
                    if correct { p } else { 1.0 - p }
                })
                .fold(libm::exp(-0.5 * z * z), |w, p| w * p);
            (level, weight)
        })
        .collect();
    let total: f64 = grid.iter().map(|g| g.1).sum();
    if total <= 0.0 {
        return None;
    }
    let point = grid.iter().map(|g| g.0 * g.1).sum::<f64>() / total;
    let quantile = |q: f64| {
        let mut sum = 0.0;
        grid.iter()
            .find(|g| {
                sum += g.1;
                sum >= q * total
            })
            .map_or(point, |g| g.0)
            .min(ceiling)
    };
    Some(Level {
        point: point.min(ceiling),
        low: quantile(0.1),
        high: quantile(0.9),
    })
}

fn ceiling_rank(bundle: &Bundle, subject: &SubjectId, domain: &DomainId) -> Option<f64> {
    bundle
        .content
        .kcs
        .iter()
        .filter(|e| {
            e.status == KcStatus::Live && &e.kc.subject == subject && &e.kc.domain == domain
        })
        .map(|e| f64::from(e.level_rank))
        .max_by(f64::total_cmp)
}

fn domain_for(bundle: &Bundle, subject: &SubjectId) -> Option<DomainId> {
    let mut counts: BTreeMap<&DomainId, usize> = BTreeMap::new();
    for e in &bundle.content.kcs {
        if e.status == KcStatus::Live && &e.kc.subject == subject {
            *counts.entry(&e.kc.domain).or_default() += 1;
        }
    }
    counts
        .into_iter()
        .max_by(|a, b| a.1.cmp(&b.1).then_with(|| b.0.cmp(a.0)))
        .map(|(domain, _)| domain.clone())
}

fn live_kcs<'a>(bundle: &'a Bundle, subject: &SubjectId) -> Vec<&'a KcEntry> {
    bundle
        .content
        .kcs
        .iter()
        .filter(|e| e.status == KcStatus::Live && &e.kc.subject == subject)
        .filter(|e| {
            bundle
                .content
                .items_by_kc
                .get(&e.kc.id)
                .is_some_and(|items| !items.primary.is_empty())
        })
        .collect()
}

fn auto_checked(kind: ItemKindTag) -> bool {
    !matches!(
        kind,
        ItemKindTag::Writing | ItemKindTag::OwnSentence | ItemKindTag::Shadowing
    )
}

#[allow(clippy::cast_precision_loss)] // timestamps are within 2^53
fn recently_seen(state: &State, item: &ItemRef, unseen_days: f64, now: Timestamp) -> bool {
    state.seen.get(&item.id).is_some_and(|at| {
        let days = (now.0 - at.0).max(0) as f64 / 86_400_000.0;
        days < unseen_days
    })
}

fn answered(placement: &Placement) -> u16 {
    u16::try_from(placement.asked.len()).unwrap_or(u16::MAX)
}
