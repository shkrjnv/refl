//! Days of lessons through the bridge, with the events the browser client
//! writes. The simulator checks the planner and the model on their own; this
//! checks that what reaches them from the client is enough for them to work.

use std::fs;

use refl_core_wasm::CoreContext;
use serde_json::{Value, json};

const DAY: f64 = 86_400_000.0;
const START: f64 = 1_700_000_000_000.0;

fn bundle_json() -> String {
    let path = std::env::var("REFL_TEST_BUNDLE").unwrap_or_else(|_| {
        concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/../content/bench/v3/bundle.json"
        )
        .to_owned()
    });
    fs::read_to_string(path).unwrap()
}

fn parse(text: &str) -> Value {
    let value: Value = serde_json::from_str(text).unwrap();
    assert!(value.get("error").is_none(), "{value}");
    value
}

/// The browser client, without the screen.
struct Client {
    core: CoreContext,
    bundle: Value,
    snapshot: String,
    now: f64,
    events: u64,
    session: u64,
    /// Does the client measure the time to the first input and the typing?
    timed: bool,
    /// Is every answer wrong?
    wrong: bool,
    /// The topic the learner chose for the next lessons.
    topic: Option<String>,
    /// The topics of the tasks given, in order.
    given: Vec<(String, String)>,
    log: Vec<Value>,
}

impl Client {
    fn new(timed: bool) -> Self {
        let text = bundle_json();
        let core = CoreContext::new(&text, None).unwrap();
        let snapshot = parse(&core.fold_state(None, "[]"))["snapshot"].to_string();
        Self {
            core,
            bundle: serde_json::from_str(&text).unwrap(),
            snapshot,
            now: START,
            events: 0,
            session: 0,
            timed,
            wrong: false,
            topic: None,
            given: Vec::new(),
            log: Vec::new(),
        }
    }

    /// Draws a seed, as the client does for every decision.
    fn seed(&self) -> f64 {
        f64::from(u32::try_from(self.events * 7919 % 1_000_003).unwrap())
    }

    fn append(&mut self, payloads: Vec<Value>) -> Value {
        let mut events = Vec::new();
        for payload in payloads {
            self.events += 1;
            self.now += 1.0;
            #[allow(clippy::cast_possible_truncation)]
            let ts = self.now as i64;
            events.push(json!({
                "schema_version": 2,
                "event_id": format!("{:08x}-{:04x}-7000-8000-{:012x}", ts >> 16, ts & 0xffff, self.events),
                "learner_id": "01930000-0000-7000-8000-0000000000aa",
                "session_id": format!("01930000-0000-7000-8000-{:012x}", self.session),
                "client_ts": ts,
                "server_ts": null,
                "payload": payload,
            }));
        }
        let folded = parse(
            &self
                .core
                .fold_state(Some(self.snapshot.clone()), &json!(events).to_string()),
        );
        self.snapshot = folded["snapshot"].to_string();
        self.log.extend(events);
        folded["answer"].clone()
    }

    fn answer(&mut self, next: &Value) -> Value {
        let item = self.bundle["content"]["items"]
            .as_array()
            .unwrap()
            .iter()
            .find(|entry| entry["item"]["id"] == next["item"]["id"])
            .unwrap()["item"]
            .clone();
        let typed = item["type"] == json!("gap_fill");
        // Quick but not a rapid guess.
        let latency = item["expected_time"].as_u64().unwrap() * 1000 / 2;
        self.now += f64::from(u32::try_from(latency).unwrap());
        let typing = 1500.min(latency / 2);
        let time = |ms: u64| if self.timed { json!(ms) } else { Value::Null };
        let timed_typing = |ms: u64| if typed { time(ms) } else { Value::Null };
        let payload = json!({
            "type": "answer",
            "item": next["item"],
            "slot": next["slot"],
            "scaffold": 0,
            "revealed_deps": false,
            "context": next["context"],
            "response": if typed {
                json!({ "kind": "text", "value": "the" })
            } else {
                json!({ "kind": "option", "value": 0 })
            },
            "verdict": if self.wrong { "wrong" } else { "correct" },
            "misconception": null,
            "latency_ms": latency,
            "first_input_ms": time(latency - typing),
            "typing_ms": timed_typing(typing),
            "chars_typed": timed_typing(3),
            "edits": timed_typing(0),
            "input_device": "touch",
            "hidden_ms": time(0),
            "confidence": null,
            "hints": 0,
            "attempt": 1,
        });
        self.append(vec![payload])
    }

    fn lesson(&mut self) {
        self.session += 1;
        let started = parse(&self.core.plan_session(
            &self.snapshot,
            self.now,
            1_500_000.0,
            "ru",
            self.seed(),
            self.topic.clone(),
        ));
        let mut plan = started["plan"].to_string();
        let mut decisions = vec![started["issued"].clone()];
        for _ in 0..400 {
            let next = parse(
                &self
                    .core
                    .next_item(&self.snapshot, &plan, self.now, self.seed()),
            );
            decisions.push(next["issued"].clone());
            decisions.retain(Value::is_object);
            let outcome = match next["kind"].as_str().unwrap() {
                "lesson" => {
                    self.append(std::mem::take(&mut decisions));
                    self.now += 30_000.0;
                    self.append(vec![json!({
                        "type": "explanation_viewed",
                        "explanation": next["explanation"],
                        "depth": "short",
                        "seconds": 30,
                    })]);
                    json!({ "kind": "lesson" })
                }
                "item" => {
                    self.append(std::mem::take(&mut decisions));
                    let step = &parse(&plan)["steps"][0];
                    self.given.push((
                        step["kc"].as_str().unwrap().to_owned(),
                        step["phase"].as_str().unwrap().to_owned(),
                    ));
                    let result = self.answer(&next);
                    json!({
                        "kind": "answer",
                        "item": next["item"],
                        "slot": next["slot"],
                        "correct": result["correct"],
                        "rapid": result["rapid"],
                        "sure": false,
                    })
                }
                "finished" => {
                    self.append(std::mem::take(&mut decisions));
                    return;
                }
                other => panic!("unexpected {other}"),
            };
            let adapted = parse(&self.core.replan_session(
                &self.snapshot,
                &plan,
                &outcome.to_string(),
                self.now,
            ));
            plan = adapted["plan"].to_string();
            decisions.extend(adapted["issued"].as_array().unwrap().iter().cloned());
        }
        panic!("the lesson does not end");
    }

    fn days(&mut self, days: u32) {
        for day in 0..days {
            self.now = self.now.max(START + f64::from(day) * DAY);
            self.lesson();
        }
    }

    fn mastered(&self) -> usize {
        let state: Value = serde_json::from_str(&self.snapshot).unwrap();
        let kcs = state["kcs"].as_object().unwrap();
        kcs.values()
            .filter(|kc| kc["ever_mastered"] == json!(true))
            .count()
    }

    fn of_type<'a>(&'a self, name: &'a str) -> impl Iterator<Item = &'a Value> {
        self.log
            .iter()
            .map(|event| &event["payload"])
            .filter(move |payload| payload["type"] == json!(name))
    }
}

#[test]
fn a_learner_who_answers_right_masters_topics() {
    let mut client = Client::new(true);
    client.days(20);
    if std::env::var("REFL_TEST_BUNDLE").is_ok() {
        for kind in ["answer", "plan_issued", "explanation_viewed"] {
            let sizes: Vec<usize> = client
                .of_type(kind)
                .map(|p| p.to_string().len() + 250)
                .collect();
            println!(
                "{kind}: {} events, {} bytes",
                sizes.len(),
                sizes.iter().sum::<usize>()
            );
        }
        println!(
            "snapshot {} mastered {}",
            client.snapshot.len(),
            client.mastered()
        );
    }
    assert!(client.mastered() > 0);
}

/// The client once drew a progress of its own from the number of answers, and
/// a learner with nothing but mistakes saw 92%.
#[test]
fn the_measures_follow_the_answers_not_their_number() {
    let after = |wrong: bool| {
        let mut client = Client::new(true);
        client.wrong = wrong;
        client.days(5);
        let measures = parse(&client.core.kc_measures(&client.snapshot, client.now));
        let state: Value = serde_json::from_str(&client.snapshot).unwrap();
        let answered = |kc: &str| state["kcs"][kc]["observations"].as_u64().unwrap();
        measures["kcs"]
            .as_object()
            .unwrap()
            .iter()
            .filter(|(kc, _)| answered(kc) >= 5)
            .map(|(_, m)| {
                (
                    m["mastery"].as_f64().unwrap(),
                    m["recall"].as_f64().unwrap(),
                )
            })
            .collect::<Vec<_>>()
    };
    let (wrong, right) = (after(true), after(false));
    assert!(!wrong.is_empty() && !right.is_empty());
    let highest = wrong.iter().map(|m| m.0).fold(0.0, f64::max);
    let best = right.iter().map(|m| m.0).fold(0.0, f64::max);
    assert!(highest < 0.05, "only mistakes, mastery {highest}");
    assert!(best > 0.5, "only right answers, mastery {best}");
    assert!(
        wrong
            .iter()
            .chain(&right)
            .all(|m| (0.0..=1.0).contains(&m.1))
    );
}

/// The client once sent no times. Everything looked right, and no topic
/// could ever be mastered: fluency counts only measured answers.
#[test]
fn without_measured_times_nothing_is_mastered() {
    let mut client = Client::new(false);
    client.days(20);
    assert_eq!(client.mastered(), 0);
}

#[test]
fn every_decision_of_a_lesson_is_in_the_log() {
    let mut client = Client::new(true);
    client.days(2);
    let of_scope = |scope: &str| {
        client
            .of_type("plan_issued")
            .filter(|p| p["scope"] == json!(scope))
            .collect::<Vec<_>>()
    };
    assert_eq!(
        of_scope("next_item").len(),
        client.of_type("answer").count()
    );
    assert!(of_scope("session").len() >= 2);
    let seeds: std::collections::BTreeSet<u64> = of_scope("next_item")
        .iter()
        .map(|p| p["seed"].as_u64().unwrap())
        .collect();
    assert!(seeds.len() > 5, "each choice has its own seed");
    for decision in client.of_type("plan_issued") {
        assert_eq!(decision["violations"], json!([]));
    }
}

#[test]
fn a_bad_seed_or_language_is_an_error() {
    let client = Client::new(true);
    for (lang, seed) in [
        ("ru", -1.0),
        ("ru", 0.5),
        ("ru", 1e17),
        ("ru", f64::NAN),
        ("de", 1.0),
    ] {
        let text = client
            .core
            .plan_session(&client.snapshot, START, 1_500_000.0, lang, seed, None);
        assert!(text.contains("\"error\""), "{lang} {seed}");
    }
}

/// docs/04, «Тема ниже уровня»: whoever comes with A2 is not taught A1 from
/// the beginning. Each A1 topic gets a task without an explanation.
#[test]
fn a_learner_above_a_topic_is_asked_not_taught() {
    let explained_a1 = |start_level: f64| {
        let mut client = Client::new(true);
        client.append(vec![json!({
            "type": "placement_completed",
            "start_level": { "en": start_level },
            "answered": 10,
            "source": "diagnostic",
        })]);
        client.days(5);
        let content = &client.bundle["content"];
        let rank = |kc: &Value| {
            content["kcs"]
                .as_array()
                .unwrap()
                .iter()
                .find(|e| &e["kc"]["id"] == kc)
                .map(|e| e["level_rank"].as_u64().unwrap())
        };
        let kc_of = |explanation: &Value| {
            content["explanations"]
                .as_array()
                .unwrap()
                .iter()
                .find(|e| &e["id"] == explanation)
                .unwrap()["target"]["id"]
                .clone()
        };
        for decision in client.of_type("plan_issued") {
            assert_eq!(decision["violations"], json!([]));
        }
        let checks = client
            .of_type("plan_issued")
            .filter(|p| p["dominant"] == json!("level_check"))
            .count();
        let lessons = client
            .of_type("explanation_viewed")
            .filter(|p| rank(&kc_of(&p["explanation"])) == Some(1))
            .count();
        (checks, lessons)
    };
    let (checks, lessons) = explained_a1(0.0);
    assert_eq!(checks, 0);
    assert_eq!(lessons, 4);
    let (checks, lessons) = explained_a1(2.0);
    assert_eq!(checks, 4, "one per A1 topic of the bundle");
    assert_eq!(lessons, 0);
}

/// docs/04, «Занятие по выбранной теме»: the button once started an ordinary
/// lesson, and a learner who chose prepositions got pronouns. Every live
/// topic, for a learner who is new, who knows it all and who errs every time.
#[test]
fn a_chosen_topic_is_the_whole_lesson() {
    let topics: Vec<String> = Client::new(true).bundle["content"]["kcs"]
        .as_array()
        .unwrap()
        .iter()
        .filter(|e| e["status"] == json!("live"))
        .map(|e| e["kc"]["id"].as_str().unwrap().to_owned())
        .collect();
    assert!(topics.len() > 3);
    for (days, wrong) in [(0, false), (12, false), (0, true)] {
        let mut client = Client::new(true);
        client.days(days);
        client.wrong = wrong;
        for topic in &topics {
            client.given.clear();
            client.topic = Some(topic.clone());
            client.now += DAY;
            client.lesson();
            let other: Vec<_> = client.given.iter().filter(|(kc, _)| kc != topic).collect();
            assert!(other.is_empty(), "{topic} after {days} days: {other:?}");
            let own = client.given.iter().filter(|(kc, _)| kc == topic).count();
            assert!(own >= 3, "{topic} after {days} days: {own} tasks");
        }
        let of_topic = client
            .of_type("plan_issued")
            .filter(|p| p["trigger"] == json!("chosen_topic"))
            .count();
        assert_eq!(of_topic, topics.len());
        for decision in client.of_type("plan_issued") {
            assert_eq!(decision["violations"], json!([]));
        }
    }
}

#[test]
fn an_unknown_topic_is_an_error() {
    let client = Client::new(true);
    for topic in ["en.gram.nothing.here", "not an id"] {
        let text = client.core.plan_session(
            &client.snapshot,
            START,
            900_000.0,
            "ru",
            1.0,
            Some(topic.to_owned()),
        );
        assert!(text.contains("invalid_topic"), "{text}");
    }
}
