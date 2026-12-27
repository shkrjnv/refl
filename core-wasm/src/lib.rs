//! Browser bridge for `refl-core`.
//!
//! Every export speaks JSON strings. This keeps the wire format identical to
//! the `ts-rs` types used by the web client and avoids `serde-wasm-bindgen`'s
//! map and bigint conversion rules.

use refl_core::book::{Book, coverage};
use refl_core::bundle::{BUNDLE_FORMAT_VERSION, Bundle};
use refl_core::event::{CURRENT_SCHEMA_VERSION, Decoded, EventPayload, Response, decode_event};
use refl_core::ids::{ExplanationId, ItemRef, KcId, SubjectId};
use refl_core::kind::{CheckCtx, CheckOutcome, Compiled, ItemKind};
use refl_core::lexicon::Lexicon;
use refl_core::model::fold_version::{FOLD_INPUTS_FORMAT, fold_version};
use refl_core::model::{
    Applied, Families, FoldCtx, KnowledgeModel, LearnerModel, Profile, State, event_id, replay,
};
use refl_core::placement::{self, Placement, PlacementNext};
use refl_core::plan::{
    Answered, Budget, History, Next, Outcome, Params, Plan, Planner, ReadingSpeed,
};
use refl_core::value::{Lang, Seed, Timestamp};
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};
use wasm_bindgen::JsValue;
use wasm_bindgen::prelude::wasm_bindgen;

const CORE_VERSION: &str = env!("CARGO_PKG_VERSION");

#[derive(Debug)]
struct BridgeError {
    code: &'static str,
    message: String,
}

impl BridgeError {
    fn new(code: &'static str, message: impl Into<String>) -> Self {
        Self {
            code,
            message: message.into(),
        }
    }

    fn json(error: &serde_json::Error, code: &'static str) -> Self {
        Self::new(code, error.to_string())
    }
}

fn error_value(error: &BridgeError) -> Value {
    json!({ "error": { "code": error.code, "message": error.message } })
}

fn export(result: Result<Value, BridgeError>) -> String {
    match result {
        Ok(value) => value.to_string(),
        Err(error) => error_value(&error).to_string(),
    }
}

fn decode_export(result: Result<Value, BridgeError>) -> String {
    match result {
        Ok(value) => value.to_string(),
        Err(error) => json!({
            "kind": "error",
            "error": { "code": error.code, "message": error.message },
        })
        .to_string(),
    }
}

fn to_value<T: Serialize>(value: &T) -> Result<Value, BridgeError> {
    serde_json::to_value(value).map_err(|error| BridgeError::json(&error, "serialize"))
}

fn parse_json(json: &str, code: &'static str) -> Result<Value, BridgeError> {
    serde_json::from_str(json).map_err(|error| BridgeError::json(&error, code))
}

fn parse_bundle(json: &str) -> Result<Bundle, BridgeError> {
    serde_json::from_str(json).map_err(|error| BridgeError::json(&error, "invalid_bundle"))
}

fn parse_state(json: &str) -> Result<State, BridgeError> {
    let value = parse_json(json, "invalid_state")?;
    let state_value = value
        .get("state")
        .or_else(|| value.get("snapshot"))
        .cloned()
        .unwrap_or(value);
    serde_json::from_value(state_value).map_err(|error| BridgeError::json(&error, "invalid_state"))
}

/// What a snapshot was folded with: the model with its parameters and
/// everything the fold reads from the bundle. Another key means the state
/// has to be folded again from the whole log (docs/13, «Обновление
/// приложения»).
fn fold_key(bundle: &Bundle) -> String {
    format!(
        "{}|{}",
        KnowledgeModel::default().version(),
        fold_version(bundle)
    )
}

/// What travels in the snapshot JSON beside the state: the planner reads
/// both sessions and events that the device no longer keeps in its log.
#[derive(Debug, Clone, Default, Serialize, Deserialize)]
#[serde(default)]
struct Carried {
    /// The key of the full fold this snapshot started from; events added on
    /// top keep it.
    fold_key: Option<String>,
    planner_history: History,
    /// Seconds spent on each explanation, for the learner's reading speed.
    explanation_views: Vec<(ExplanationId, u32)>,
}

impl Carried {
    fn record(&mut self, bundle: &Bundle, event: &Decoded) {
        self.planner_history.record(bundle, event);
        if let Decoded::Known(known) = event
            && let EventPayload::ExplanationViewed {
                explanation,
                seconds,
                ..
            } = &known.payload
        {
            self.explanation_views.push((explanation.clone(), *seconds));
        }
    }

    fn reading_speed(&self, bundle: &Bundle, params: &Params) -> ReadingSpeed {
        let views = self.explanation_views.iter();
        ReadingSpeed::from_views(bundle, params, views.map(|(id, seconds)| (id, *seconds)))
    }
}

fn parse_carried(json: &str) -> Result<Carried, BridgeError> {
    let value = parse_json(json, "invalid_state")?;
    let value = value
        .get("state")
        .or_else(|| value.get("snapshot"))
        .cloned()
        .unwrap_or(value);
    serde_json::from_value(value).map_err(|error| BridgeError::json(&error, "invalid_state"))
}

/// The snapshot JSON: the state with the carried fields beside its own.
fn snapshot_value(state: &State, carried: &Carried) -> Result<Value, BridgeError> {
    let mut snapshot = to_value(state)?;
    if let (Value::Object(into), Value::Object(from)) = (&mut snapshot, to_value(carried)?) {
        into.extend(from);
    }
    Ok(snapshot)
}

fn parse_snapshot(json: Option<&str>) -> Result<Option<State>, BridgeError> {
    let Some(json) = json else {
        return Ok(None);
    };
    if json.trim().is_empty() || json.trim() == "null" {
        return Ok(None);
    }
    parse_state(json).map(Some)
}

fn parse_plan(json: &str) -> Result<Plan, BridgeError> {
    serde_json::from_str(json).map_err(|error| BridgeError::json(&error, "invalid_plan"))
}

fn parse_response(json: &str) -> Result<Response, BridgeError> {
    serde_json::from_str(json).map_err(|error| BridgeError::json(&error, "invalid_response"))
}

fn parse_lexicon(json: &str) -> Result<Lexicon, BridgeError> {
    let text = match serde_json::from_str::<Value>(json) {
        Ok(Value::String(text)) => text,
        Ok(Value::Object(object)) => object
            .get("text")
            .and_then(Value::as_str)
            .map_or_else(|| json.to_owned(), ToOwned::to_owned),
        _ => json.to_owned(),
    };
    Lexicon::parse(text).map_err(|error| BridgeError::new("invalid_lexicon", error.to_string()))
}

fn parse_events(json: &str) -> Result<Vec<Decoded>, BridgeError> {
    if json.trim().is_empty() {
        return Ok(Vec::new());
    }
    let value = parse_json(json, "invalid_events")?;
    let events = value
        .as_array()
        .ok_or_else(|| BridgeError::new("invalid_events", "events must be a JSON array"))?;
    let mut out = Vec::with_capacity(events.len());
    for (index, event) in events.iter().enumerate() {
        let raw = match event {
            Value::String(raw) => raw.clone(),
            other => serde_json::to_string(other)
                .map_err(|error| BridgeError::json(&error, "invalid_events"))?,
        };
        let decoded = decode_event(&raw)
            .map_err(|error| BridgeError::new("decode_error", format!("event {index}: {error}")))?;
        out.push(decoded);
    }
    Ok(out)
}

fn timestamp(ms: f64) -> Result<Timestamp, BridgeError> {
    let millis: i64 = format!("{ms}")
        .parse()
        .map_err(|error| BridgeError::new("invalid_time", format!("{error}")))?;
    Timestamp::try_from(millis).map_err(|error| BridgeError::new("invalid_time", error.to_string()))
}

fn budget(ms: f64) -> Result<Budget, BridgeError> {
    if !ms.is_finite() || ms <= 0.0 {
        return Err(BridgeError::new(
            "invalid_budget",
            "budget_ms must be positive",
        ));
    }
    if ms <= 750_000.0 {
        Ok(Budget::Ten)
    } else if ms <= 1_200_000.0 {
        Ok(Budget::Fifteen)
    } else {
        Ok(Budget::TwentyFive)
    }
}

fn version_parts(version: &str) -> Option<Vec<u64>> {
    version
        .split('.')
        .map(|part| part.parse::<u64>().ok())
        .collect()
}

fn version_older(a: &str, b: &str) -> bool {
    match (version_parts(a), version_parts(b)) {
        (Some(mut a), Some(mut b)) => {
            let width = a.len().max(b.len());
            a.resize(width, 0);
            b.resize(width, 0);
            a < b
        }
        _ => a < b,
    }
}

#[wasm_bindgen]
pub fn core_info() -> String {
    json!({
        "core_version": CORE_VERSION,
        "schema_version": CURRENT_SCHEMA_VERSION,
        "fold_version": format!("fold-inputs-{FOLD_INPUTS_FORMAT}"),
        "max_bundle_format": BUNDLE_FORMAT_VERSION,
    })
    .to_string()
}

fn compatibility(bundle_json: &str) -> Result<Value, BridgeError> {
    let raw = parse_json(bundle_json, "invalid_bundle")?;
    let format_version = raw
        .get("format_version")
        .and_then(Value::as_u64)
        .and_then(|value| u32::try_from(value).ok());
    let min_core_version = raw
        .get("min_core_version")
        .and_then(Value::as_str)
        .map(ToOwned::to_owned);
    let mut reason = None;
    match format_version {
        None => reason = Some("missing_format_version".to_owned()),
        Some(0) => reason = Some("invalid_format_version".to_owned()),
        Some(version) if version > BUNDLE_FORMAT_VERSION => {
            reason = Some("bundle_format_too_new".to_owned());
        }
        Some(_) => {}
    }
    if reason.is_none()
        && let Some(min) = &min_core_version
    {
        if version_parts(min).is_none() {
            reason = Some("invalid_min_core_version".to_owned());
        } else if version_older(CORE_VERSION, min) {
            reason = Some("core_too_old".to_owned());
        }
    }
    if reason.is_none() && serde_json::from_str::<Bundle>(bundle_json).is_err() {
        reason = Some("invalid_bundle".to_owned());
    }
    let compatible = reason.is_none();
    Ok(json!({
        "compatible": compatible,
        "reason": reason,
        "format_version": format_version,
        "min_core_version": min_core_version,
        "core_version": CORE_VERSION,
        "max_bundle_format": BUNDLE_FORMAT_VERSION,
    }))
}

#[wasm_bindgen]
pub fn check_bundle_compatibility(bundle_json: &str) -> String {
    export(compatibility(bundle_json))
}

fn decode(event_json: &str) -> Result<Value, BridgeError> {
    match decode_event(event_json) {
        Ok(Decoded::Known(event)) => Ok(json!({
            "kind": "event",
            "event": to_value(&event)?,
        })),
        Ok(Decoded::Unknown(event)) => {
            let raw = serde_json::from_str::<Value>(&event.raw)
                .unwrap_or_else(|_| Value::String(event.raw.clone()));
            Ok(json!({
                "kind": "unknown",
                "event": raw,
                "raw": event.raw,
                "schema_version": event.schema_version,
                "event_id": event.event_id,
                "learner_id": event.learner_id,
            }))
        }
        Err(error) => Err(BridgeError::new("decode_error", error.to_string())),
    }
}

#[wasm_bindgen]
pub fn decode_event_json(event_json: &str) -> String {
    decode_export(decode(event_json))
}

fn fold(
    bundle_json: &str,
    snapshot_json_opt: Option<&str>,
    events_json: &str,
) -> Result<Value, BridgeError> {
    let bundle = parse_bundle(bundle_json)?;
    let families = Families::of(&bundle);
    let key = fold_key(&bundle);
    fold_with(&bundle, &families, &key, snapshot_json_opt, events_json)
}

fn fold_with(
    bundle: &Bundle,
    families: &Families,
    key: &str,
    snapshot_json_opt: Option<&str>,
    events_json: &str,
) -> Result<Value, BridgeError> {
    let snapshot = parse_snapshot(snapshot_json_opt)?;
    let mut carried = match (&snapshot, snapshot_json_opt) {
        (Some(_), Some(json)) => parse_carried(json)?,
        _ => Carried {
            fold_key: Some(key.to_owned()),
            ..Carried::default()
        },
    };
    let mut events = parse_events(events_json)?;
    let model = KnowledgeModel::default();
    // What the fold made of the last answer: the planner adapts to it.
    let mut answer = None;
    let state = match snapshot {
        None => replay(&model, &Profile::default(), bundle, &events),
        Some(mut state) => {
            events.sort_by(|a, b| event_id(a).cmp(event_id(b)));
            let context = FoldCtx::new(bundle, families);
            for event in &events {
                let applied = model
                    .apply(&mut state, event, &context)
                    .map_err(|reason| BridgeError::new("needs_replay", format!("{reason:?}")))?;
                if let Applied::Answer(outcome) = applied {
                    answer = Some(json!({ "correct": outcome.correct, "rapid": outcome.rapid }));
                }
            }
            state
        }
    };
    for event in &events {
        carried.record(bundle, event);
    }
    Ok(json!({
        "snapshot": snapshot_value(&state, &carried)?,
        "stale": carried.fold_key.as_deref() != Some(key),
        "state_hash": state.hash(),
        "incomplete": state.incomplete,
        "last_event_id": to_value(&state.position)?,
        "answer": answer,
    }))
}

#[wasm_bindgen]
pub fn fold_state(
    bundle_json: &str,
    _lexicon_json: &str,
    snapshot_json_opt: Option<String>,
    events_json: &str,
) -> String {
    let result = match snapshot_json_opt {
        Some(snapshot) => fold(bundle_json, Some(&snapshot), events_json),
        None => fold(bundle_json, None, events_json),
    };
    export(result)
}

fn parse_one_event(json: &str) -> Result<Decoded, BridgeError> {
    let value = parse_json(json, "invalid_event")?;
    let raw = match value {
        Value::String(raw) => raw,
        other => serde_json::to_string(&other)
            .map_err(|error| BridgeError::json(&error, "invalid_event"))?,
    };
    decode_event(&raw).map_err(|error| BridgeError::new("decode_error", error.to_string()))
}

/// A stateful browser handle: the parsed bundle, learner state and the
/// events folded in this session stay in WASM linear memory, so incremental
/// calls do not reparse the bundle or the whole snapshot.
#[derive(Debug)]
#[wasm_bindgen]
pub struct WasmSession {
    bundle: Bundle,
    families: Families,
    model: KnowledgeModel,
    profile: Profile,
    state: State,
    log: Vec<Decoded>,
    from_snapshot: bool,
    carried: Carried,
}

impl WasmSession {
    fn replay_log(&mut self) {
        self.state = replay(&self.model, &self.profile, &self.bundle, &self.log);
    }

    fn apply_one(&mut self, event: Decoded) -> Result<(), BridgeError> {
        let older = self
            .state
            .position
            .as_ref()
            .is_some_and(|position| event_id(&event) <= position);
        if older && self.from_snapshot {
            if Some(event_id(&event)) == self.state.position.as_ref() {
                // A re-delivered event already covered by the snapshot.
                return Ok(());
            }
            return Err(BridgeError::new(
                "needs_replay",
                "event precedes the loaded snapshot; replay the full log",
            ));
        }
        self.carried.record(&self.bundle, &event);
        self.log.push(event);
        if older {
            self.replay_log();
            return Ok(());
        }
        let context = FoldCtx::new(&self.bundle, &self.families);
        let event = self.log.last().expect("just pushed");
        if self.model.apply(&mut self.state, event, &context).is_err() {
            self.replay_log();
        }
        Ok(())
    }

    fn result(&self) -> Value {
        json!({
            "state_hash": self.state.hash(),
            "incomplete": self.state.incomplete,
            "last_event_id": to_value(&self.state.position).unwrap_or(Value::Null),
        })
    }
}

#[wasm_bindgen]
impl WasmSession {
    /// Create a stateful session from a bundle and an optional snapshot.
    ///
    /// # Errors
    /// Returns the bridge error as a JavaScript string when the bundle or
    /// snapshot JSON is invalid.
    #[allow(clippy::needless_pass_by_value)] // wasm-bindgen owns the JS string
    #[wasm_bindgen(constructor)]
    pub fn new(bundle_json: &str, snapshot_json: Option<String>) -> Result<WasmSession, JsValue> {
        let bundle = parse_bundle(bundle_json).map_err(|error| js_error(&error))?;
        let model = KnowledgeModel::default();
        let snapshot =
            parse_snapshot(snapshot_json.as_deref()).map_err(|error| js_error(&error))?;
        let from_snapshot = snapshot.is_some();
        let carried = match (&snapshot, snapshot_json.as_deref()) {
            (Some(_), Some(json)) => parse_carried(json).map_err(|error| js_error(&error))?,
            _ => Carried {
                fold_key: Some(fold_key(&bundle)),
                ..Carried::default()
            },
        };
        let state = snapshot.unwrap_or_else(|| model.init(&Profile::default()));
        let profile = state.profile.clone();
        let families = Families::of(&bundle);
        Ok(Self {
            bundle,
            families,
            model,
            profile,
            state,
            log: Vec::new(),
            from_snapshot,
            carried,
        })
    }

    /// Fold one event object (or a JSON-encoded event string).
    pub fn fold_event(&mut self, event_json: &str) -> String {
        let result = parse_one_event(event_json).and_then(|event| {
            self.apply_one(event)?;
            Ok(self.result())
        });
        export(result)
    }

    /// Fold a batch of events; the batch is sorted by `event_id` first.
    pub fn fold_events(&mut self, events_json: &str) -> String {
        let result = parse_events(events_json).and_then(|mut events| {
            events.sort_by(|a, b| event_id(a).cmp(event_id(b)));
            for event in events {
                self.apply_one(event)?;
            }
            Ok(self.result())
        });
        export(result)
    }

    pub fn plan_next(&self, plan_json: &str, now_ms: f64, seed: f64) -> String {
        let result = (|| {
            let plan = parse_plan(plan_json)?;
            let now = timestamp(now_ms)?;
            next_value(
                &self.bundle,
                &self.state,
                &self.carried,
                &plan,
                now,
                parse_seed(seed)?,
            )
        })();
        export(result)
    }

    pub fn placement_next(&self, placement_json: &str, now_ms: f64) -> String {
        let result = (|| {
            let placement = parse_placement(placement_json)?;
            let now = timestamp(now_ms)?;
            placement_value(&self.bundle, &self.state, &placement, now)
        })();
        export(result)
    }

    /// Serialize the current `State` as JSON.
    ///
    /// # Panics
    /// Never for a state produced by the core; the state holds finite values
    /// and serializable maps.
    pub fn snapshot_json(&self) -> String {
        snapshot_value(&self.state, &self.carried)
            .expect("learner state serializes")
            .to_string()
    }

    pub fn state_hash(&self) -> String {
        self.state.hash()
    }

    pub fn is_incomplete(&self) -> bool {
        self.state.incomplete
    }
}

fn js_error(error: &BridgeError) -> JsValue {
    JsValue::from_str(&format!("{}: {}", error.code, error.message))
}

/// A seed drawn by the client: the core has no source of randomness.
#[allow(clippy::cast_possible_truncation, clippy::cast_sign_loss)] // checked below
fn parse_seed(seed: f64) -> Result<Seed, BridgeError> {
    let whole = seed.is_finite() && seed >= 0.0 && seed.fract() == 0.0;
    whole
        .then_some(seed as u64)
        .and_then(Seed::new)
        .ok_or_else(|| BridgeError::new("invalid_seed", "the seed is not a safe integer"))
}

fn parse_lang(lang: &str) -> Result<Lang, BridgeError> {
    serde_json::from_value(Value::String(lang.to_owned()))
        .map_err(|error| BridgeError::json(&error, "invalid_lang"))
}

fn plan(
    bundle_json: &str,
    snapshot_json: &str,
    now_ms: f64,
    budget_ms: f64,
    lang: &str,
    seed: f64,
    topic: Option<&str>,
) -> Result<Value, BridgeError> {
    let bundle = parse_bundle(bundle_json)?;
    plan_with(&bundle, snapshot_json, now_ms, budget_ms, lang, seed, topic)
}

fn plan_with(
    bundle: &Bundle,
    snapshot_json: &str,
    now_ms: f64,
    budget_ms: f64,
    lang: &str,
    seed: f64,
    topic: Option<&str>,
) -> Result<Value, BridgeError> {
    let state = parse_state(snapshot_json)?;
    let now = timestamp(now_ms)?;
    let budget = budget(budget_ms)?;
    let model = KnowledgeModel::default();
    let params = Params::default();
    let carried = parse_carried(snapshot_json)?;
    let reading_speed = carried.reading_speed(bundle, &params);
    let planner = Planner::new(&model, bundle, &params, &reading_speed);
    let (lang, seed) = (parse_lang(lang)?, parse_seed(seed)?);
    let history = &carried.planner_history;
    let session = match topic {
        None => planner.build_session(&state, history, now, budget, lang, seed),
        Some(topic) => KcId::new(topic)
            .and_then(|kc| {
                planner.build_topic_session(&state, history, now, budget, lang, seed, &kc)
            })
            .ok_or_else(|| BridgeError::new("invalid_topic", "the topic is not open"))?,
    };
    Ok(json!({
        "plan": to_value(&session.plan)?,
        "issued": session.issued.map(EventPayload::PlanIssued),
    }))
}

/// `lang` is the interface language; `seed` decides between equally good
/// topics and is written into the issued decision (docs/11). `topic` is the
/// topic the learner chose to practise; without it the planner chooses.
#[wasm_bindgen]
#[allow(clippy::needless_pass_by_value)] // wasm-bindgen passes an owned string
pub fn plan_session(
    bundle_json: &str,
    snapshot_json: &str,
    now_ms: f64,
    budget_ms: f64,
    lang: &str,
    seed: f64,
    topic: Option<String>,
) -> String {
    export(plan(
        bundle_json,
        snapshot_json,
        now_ms,
        budget_ms,
        lang,
        seed,
        topic.as_deref(),
    ))
}

fn parse_placement(json: &str) -> Result<Placement, BridgeError> {
    serde_json::from_str(json).map_err(|error| BridgeError::json(&error, "invalid_placement"))
}

fn placement_value(
    bundle: &Bundle,
    state: &State,
    placement: &Placement,
    now: Timestamp,
) -> Result<Value, BridgeError> {
    let model = KnowledgeModel::default();
    match placement::next(&model, bundle, state, placement, now) {
        PlacementNext::Item { item, slot } => Ok(json!({
            "kind": "item",
            "item": to_value(&item)?,
            "slot": slot,
            "placement": to_value(placement)?,
        })),
        PlacementNext::Done(result) => Ok(json!({
            "kind": "done",
            "placement": to_value(placement)?,
            "level": to_value(&result.level)?,
            "start_level": result.start_level,
            "answered": result.answered,
            "source": to_value(&result.source)?,
        })),
        PlacementNext::Unavailable => Ok(json!({
            "kind": "unavailable",
            "placement": to_value(placement)?,
        })),
    }
}

fn placement_start_inner(
    bundle_json: &str,
    snapshot_json: &str,
    subject: &str,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let bundle = parse_bundle(bundle_json)?;
    placement_start_with(&bundle, snapshot_json, subject, now_ms)
}

fn placement_start_with(
    bundle: &Bundle,
    snapshot_json: &str,
    subject: &str,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let state = parse_state(snapshot_json)?;
    let now = timestamp(now_ms)?;
    let subject = SubjectId::new(subject)
        .ok_or_else(|| BridgeError::new("invalid_subject", "subject is not a valid id"))?;
    let placement = Placement {
        subject,
        asked: Vec::new(),
        correct: 0,
    };
    placement_value(bundle, &state, &placement, now)
}

#[wasm_bindgen]
pub fn placement_start(
    bundle_json: &str,
    snapshot_json: &str,
    subject: &str,
    now_ms: f64,
) -> String {
    export(placement_start_inner(
        bundle_json,
        snapshot_json,
        subject,
        now_ms,
    ))
}

fn placement_next_inner(
    bundle_json: &str,
    snapshot_json: &str,
    placement_json: &str,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let bundle = parse_bundle(bundle_json)?;
    placement_next_with(&bundle, snapshot_json, placement_json, now_ms)
}

fn placement_next_with(
    bundle: &Bundle,
    snapshot_json: &str,
    placement_json: &str,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let state = parse_state(snapshot_json)?;
    let now = timestamp(now_ms)?;
    let placement = parse_placement(placement_json)?;
    placement_value(bundle, &state, &placement, now)
}

#[wasm_bindgen]
pub fn placement_next(
    bundle_json: &str,
    snapshot_json: &str,
    placement_json: &str,
    now_ms: f64,
) -> String {
    export(placement_next_inner(
        bundle_json,
        snapshot_json,
        placement_json,
        now_ms,
    ))
}

fn placement_answer_inner(
    bundle_json: &str,
    snapshot_json: &str,
    placement_json: &str,
    item_ref_json: &str,
    slot: u16,
    correct: bool,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let bundle = parse_bundle(bundle_json)?;
    placement_answer_with(
        &bundle,
        snapshot_json,
        placement_json,
        item_ref_json,
        slot,
        correct,
        now_ms,
    )
}

fn placement_answer_with(
    bundle: &Bundle,
    snapshot_json: &str,
    placement_json: &str,
    item_ref_json: &str,
    slot: u16,
    correct: bool,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let state = parse_state(snapshot_json)?;
    let now = timestamp(now_ms)?;
    let mut placement = parse_placement(placement_json)?;
    let item: ItemRef = serde_json::from_str(item_ref_json)
        .map_err(|error| BridgeError::json(&error, "invalid_item"))?;
    if !placement::record(bundle, &mut placement, item, slot, correct) {
        return Err(BridgeError::new(
            "invalid_placement_answer",
            "item was already asked or is not an eligible checked item",
        ));
    }
    placement_value(bundle, &state, &placement, now)
}

#[wasm_bindgen]
pub fn placement_answer(
    bundle_json: &str,
    snapshot_json: &str,
    placement_json: &str,
    item_ref_json: &str,
    slot: u16,
    correct: bool,
    now_ms: f64,
) -> String {
    export(placement_answer_inner(
        bundle_json,
        snapshot_json,
        placement_json,
        item_ref_json,
        slot,
        correct,
        now_ms,
    ))
}

fn book_coverage_inner(
    book_json: &str,
    snapshot_json: &str,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let book: Book = serde_json::from_str(book_json)
        .map_err(|error| BridgeError::json(&error, "invalid_book"))?;
    let state = parse_state(snapshot_json)?;
    let now = timestamp(now_ms)?;
    let model = KnowledgeModel::default();
    let coverage = coverage(&book, &state, &model, now);
    Ok(json!({
        "book": book.id,
        "version": book.version,
        "coverage": to_value(&coverage)?,
    }))
}

fn kc_measures_with(
    bundle: &Bundle,
    snapshot_json: &str,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let state = parse_state(snapshot_json)?;
    let now = timestamp(now_ms)?;
    let model = KnowledgeModel::default();
    let mut measures = serde_json::Map::new();
    // Only topics with an answer: before one, M is a guess from the prior.
    for (kc, _) in state.kcs.iter().filter(|(_, k)| k.observations > 0) {
        if let Some(belief) = model.belief(&state, bundle, kc, now) {
            measures.insert(
                kc.as_str().to_owned(),
                json!({ "mastery": model.mastery_probability(belief), "recall": belief.r }),
            );
        }
    }
    Ok(json!({ "kcs": measures }))
}

/// What the model believes about every answered topic now: `mastery` is M,
/// `recall` is R (docs/03). The client shows these numbers and computes none.
#[wasm_bindgen]
pub fn kc_measures(bundle_json: &str, snapshot_json: &str, now_ms: f64) -> String {
    export(
        parse_bundle(bundle_json)
            .and_then(|bundle| kc_measures_with(&bundle, snapshot_json, now_ms)),
    )
}

/// Personalized lexical coverage of a compiled book
/// (`docs/16-vocabulary-library-notes-graph.md`, §2). The book is the
/// `book-build` asset; the snapshot is a folded learner state.
#[wasm_bindgen]
pub fn book_coverage(book_json: &str, snapshot_json: &str, now_ms: f64) -> String {
    export(book_coverage_inner(book_json, snapshot_json, now_ms))
}

fn next_value(
    bundle: &Bundle,
    state: &State,
    carried: &Carried,
    plan: &Plan,
    now: Timestamp,
    seed: Seed,
) -> Result<Value, BridgeError> {
    let model = KnowledgeModel::default();
    let params = Params::default();
    let reading_speed = carried.reading_speed(bundle, &params);
    let planner = Planner::new(&model, bundle, &params, &reading_speed);
    match planner.next_item(state, plan, &carried.planner_history, now, seed) {
        Next::Lesson { kc, explanation } => Ok(json!({
            "kind": "lesson",
            "kc": kc,
            "explanation": explanation,
        })),
        Next::Item(choice) => Ok(json!({
            "kind": "item",
            "item": to_value(&choice.item)?,
            "slot": choice.slot,
            "issued": EventPayload::PlanIssued(choice.issued),
            "context": to_value(&choice.context)?,
        })),
        Next::Finished { end } => Ok(json!({
            "kind": "finished",
            "end": to_value(&end)?,
        })),
    }
}

fn next(
    bundle_json: &str,
    snapshot_json: &str,
    plan_json: &str,
    now_ms: f64,
    seed: f64,
) -> Result<Value, BridgeError> {
    let bundle = parse_bundle(bundle_json)?;
    next_with(&bundle, snapshot_json, plan_json, now_ms, seed)
}

fn next_with(
    bundle: &Bundle,
    snapshot_json: &str,
    plan_json: &str,
    now_ms: f64,
    seed: f64,
) -> Result<Value, BridgeError> {
    let state = parse_state(snapshot_json)?;
    let carried = parse_carried(snapshot_json)?;
    let plan = parse_plan(plan_json)?;
    let now = timestamp(now_ms)?;
    next_value(bundle, &state, &carried, &plan, now, parse_seed(seed)?)
}

/// `seed` decides between equally good items and is written into the issued
/// decision (docs/11).
#[wasm_bindgen]
pub fn next_item(
    bundle_json: &str,
    snapshot_json: &str,
    plan_json: &str,
    now_ms: f64,
    seed: f64,
) -> String {
    export(next(bundle_json, snapshot_json, plan_json, now_ms, seed))
}

#[derive(Debug, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
enum OutcomeInput {
    Lesson,
    Answer {
        item: ItemRef,
        slot: u16,
        correct: bool,
        rapid: bool,
        sure: bool,
    },
}

impl From<OutcomeInput> for Outcome {
    fn from(value: OutcomeInput) -> Self {
        match value {
            OutcomeInput::Lesson => Self::Lesson,
            OutcomeInput::Answer {
                item,
                slot,
                correct,
                rapid,
                sure,
            } => Self::Answer(Answered {
                item,
                slot,
                correct,
                rapid,
                sure,
            }),
        }
    }
}

fn replan(
    bundle_json: &str,
    snapshot_json: &str,
    plan_json: &str,
    outcome_json: &str,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let bundle = parse_bundle(bundle_json)?;
    replan_with(&bundle, snapshot_json, plan_json, outcome_json, now_ms)
}

fn replan_with(
    bundle: &Bundle,
    snapshot_json: &str,
    plan_json: &str,
    outcome_json: &str,
    now_ms: f64,
) -> Result<Value, BridgeError> {
    let state = parse_state(snapshot_json)?;
    let plan = parse_plan(plan_json)?;
    let outcome: OutcomeInput = serde_json::from_str(outcome_json)
        .map_err(|error| BridgeError::json(&error, "invalid_outcome"))?;
    let now = timestamp(now_ms)?;
    let model = KnowledgeModel::default();
    let params = Params::default();
    let reading_speed = parse_carried(snapshot_json)?.reading_speed(bundle, &params);
    let planner = Planner::new(&model, bundle, &params, &reading_speed);
    let adapted = planner.adapt(&state, &plan, &outcome.into(), now);
    let decisions: Vec<EventPayload> = adapted
        .issued
        .into_iter()
        .map(EventPayload::PlanIssued)
        .collect();
    Ok(json!({
        "plan": to_value(&adapted.plan)?,
        "rule": to_value(&adapted.rule)?,
        "issued": decisions,
    }))
}

#[wasm_bindgen]
pub fn replan_session(
    bundle_json: &str,
    snapshot_json: &str,
    plan_json: &str,
    outcome_json: &str,
    now_ms: f64,
) -> String {
    export(replan(
        bundle_json,
        snapshot_json,
        plan_json,
        outcome_json,
        now_ms,
    ))
}

#[derive(Debug, Deserialize)]
struct CheckTarget {
    #[serde(flatten)]
    item: ItemRef,
    #[serde(default)]
    slot: u16,
}

fn answer(
    bundle_json: &str,
    lexicon_json: &str,
    item_ref_json: &str,
    response_json: &str,
    elapsed_ms: f64,
) -> Result<Value, BridgeError> {
    if !elapsed_ms.is_finite() || elapsed_ms < 0.0 {
        return Err(BridgeError::new(
            "invalid_elapsed",
            "elapsed_ms must be finite and non-negative",
        ));
    }
    let bundle = parse_bundle(bundle_json)?;
    let lexicon = parse_lexicon(lexicon_json)?;
    answer_with(&bundle, &lexicon, item_ref_json, response_json, elapsed_ms)
}

fn answer_with(
    bundle: &Bundle,
    lexicon: &Lexicon,
    item_ref_json: &str,
    response_json: &str,
    elapsed_ms: f64,
) -> Result<Value, BridgeError> {
    if !elapsed_ms.is_finite() || elapsed_ms < 0.0 {
        return Err(BridgeError::new(
            "invalid_elapsed",
            "elapsed_ms must be finite and non-negative",
        ));
    }
    let target: CheckTarget = serde_json::from_str(item_ref_json)
        .map_err(|error| BridgeError::json(&error, "invalid_item_ref"))?;
    let response = parse_response(response_json)?;
    let entry = bundle
        .content
        .items
        .iter()
        .find(|entry| entry.item.id == target.item.id && entry.item.version == target.item.version)
        .ok_or_else(|| BridgeError::new("item_not_found", "item version is not in the bundle"))?;
    let compiled = Compiled {
        slots: &entry.slots,
        tokens: &bundle.content.tokens,
    };
    let context = CheckCtx { compiled, lexicon };
    let outcome = entry.item.body.check(target.slot, &response, &context);
    match outcome {
        CheckOutcome::Checked {
            verdict,
            misconception,
        } => Ok(json!({
            "kind": "checked",
            "item": to_value(&target.item)?,
            "slot": target.slot,
            "verdict": to_value(&verdict)?,
            "misconception": to_value(&misconception)?,
            "elapsed_ms": elapsed_ms,
        })),
        CheckOutcome::NotChecked => Ok(json!({
            "kind": "not_checked",
            "item": to_value(&target.item)?,
            "slot": target.slot,
            "elapsed_ms": elapsed_ms,
        })),
    }
}

#[wasm_bindgen]
pub fn check_answer(
    bundle_json: &str,
    lexicon_json: &str,
    item_ref_json: &str,
    response_json: &str,
    elapsed_ms: f64,
) -> String {
    export(answer(
        bundle_json,
        lexicon_json,
        item_ref_json,
        response_json,
        elapsed_ms,
    ))
}

/// Parsed content kept in WASM memory for the lifetime of one content
/// version. Every free function above parses the bundle (and, for answer
/// checks, the whole lexicon) on each call; a browser session calls them
/// per answer, so the parse dominates the cost. `CoreContext` parses once
/// and answers the same calls with identical output.
#[derive(Debug)]
#[wasm_bindgen]
pub struct CoreContext {
    bundle: Bundle,
    families: Families,
    fold_key: String,
    lexicon: Option<Lexicon>,
}

impl CoreContext {
    fn lexicon(&self) -> Result<&Lexicon, BridgeError> {
        self.lexicon.as_ref().ok_or_else(|| {
            BridgeError::new("no_lexicon", "the context was created without a lexicon")
        })
    }
}

#[wasm_bindgen]
impl CoreContext {
    /// Parse a bundle and, optionally, its lexicon once.
    ///
    /// # Errors
    /// Returns the bridge error as a JavaScript string when the bundle or
    /// lexicon is invalid.
    #[allow(clippy::needless_pass_by_value)] // wasm-bindgen owns the JS string
    #[wasm_bindgen(constructor)]
    pub fn new(bundle_json: &str, lexicon_json: Option<String>) -> Result<CoreContext, JsValue> {
        let bundle = parse_bundle(bundle_json).map_err(|error| js_error(&error))?;
        let lexicon = match lexicon_json.as_deref() {
            Some(json) => Some(parse_lexicon(json).map_err(|error| js_error(&error))?),
            None => None,
        };
        let families = Families::of(&bundle);
        let fold_key = fold_key(&bundle);
        Ok(Self {
            bundle,
            families,
            fold_key,
            lexicon,
        })
    }

    /// Same result as [`fold_state`].
    #[allow(clippy::needless_pass_by_value)]
    pub fn fold_state(&self, snapshot_json_opt: Option<String>, events_json: &str) -> String {
        export(fold_with(
            &self.bundle,
            &self.families,
            &self.fold_key,
            snapshot_json_opt.as_deref(),
            events_json,
        ))
    }

    /// Same result as [`plan_session`].
    #[allow(clippy::needless_pass_by_value)] // wasm-bindgen passes an owned string
    pub fn plan_session(
        &self,
        snapshot_json: &str,
        now_ms: f64,
        budget_ms: f64,
        lang: &str,
        seed: f64,
        topic: Option<String>,
    ) -> String {
        export(plan_with(
            &self.bundle,
            snapshot_json,
            now_ms,
            budget_ms,
            lang,
            seed,
            topic.as_deref(),
        ))
    }

    /// Same result as [`kc_measures`].
    pub fn kc_measures(&self, snapshot_json: &str, now_ms: f64) -> String {
        export(kc_measures_with(&self.bundle, snapshot_json, now_ms))
    }

    /// Same result as [`next_item`].
    pub fn next_item(
        &self,
        snapshot_json: &str,
        plan_json: &str,
        now_ms: f64,
        seed: f64,
    ) -> String {
        export(next_with(
            &self.bundle,
            snapshot_json,
            plan_json,
            now_ms,
            seed,
        ))
    }

    /// Same result as [`replan_session`].
    pub fn replan_session(
        &self,
        snapshot_json: &str,
        plan_json: &str,
        outcome_json: &str,
        now_ms: f64,
    ) -> String {
        export(replan_with(
            &self.bundle,
            snapshot_json,
            plan_json,
            outcome_json,
            now_ms,
        ))
    }

    /// Same result as [`check_answer`].
    pub fn check_answer(
        &self,
        item_ref_json: &str,
        response_json: &str,
        elapsed_ms: f64,
    ) -> String {
        export(self.lexicon().and_then(|lexicon| {
            answer_with(
                &self.bundle,
                lexicon,
                item_ref_json,
                response_json,
                elapsed_ms,
            )
        }))
    }

    /// Same result as [`placement_start`].
    pub fn placement_start(&self, snapshot_json: &str, subject: &str, now_ms: f64) -> String {
        export(placement_start_with(
            &self.bundle,
            snapshot_json,
            subject,
            now_ms,
        ))
    }

    /// Same result as [`placement_next`].
    pub fn placement_next(&self, snapshot_json: &str, placement_json: &str, now_ms: f64) -> String {
        export(placement_next_with(
            &self.bundle,
            snapshot_json,
            placement_json,
            now_ms,
        ))
    }

    /// Same result as [`placement_answer`].
    #[allow(clippy::too_many_arguments)]
    pub fn placement_answer(
        &self,
        snapshot_json: &str,
        placement_json: &str,
        item_ref_json: &str,
        slot: u16,
        correct: bool,
        now_ms: f64,
    ) -> String {
        export(placement_answer_with(
            &self.bundle,
            snapshot_json,
            placement_json,
            item_ref_json,
            slot,
            correct,
            now_ms,
        ))
    }
}
