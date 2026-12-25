# refl

refl is a platform for learning English from zero to C1: general English and the IELTS format. Website: [refl.uz](https://refl.uz). Learners' native language is Uzbek or Russian; the interface and explanations are in Uzbek, Russian and English.

English is the first subject. From day one the core is built with a boundary between a shared engine (knowledge graph, learner model, planner, event log) and the subject, so **mathematics** (school curriculum, then university) and **Japanese** come next as separate tracks after stage 2 ([docs/10](docs/10-subjects.md)).

refl does not hand out points for activity. It builds a model of what the learner knows, what they are forgetting, what they do slowly and where they make systematic mistakes, and it assembles every session from that model. Every decision the system makes can be explained: "why this task" is not marketing, it is a formula.

> **Status (2026-12-25): prototype before the pilot.** The core, content compiler, server event log, WASM bridge and React PWA are built. The PWA includes entry/placement, Today, lesson, summary, progress, profile, settings, Vocabulary, Library with the offline book reader and a tap-on-a-word reference dictionary (Open English WordNet) with 143 thousand recorded pronunciations, word cards with changing example sentences, the layered/web knowledge graph, private notes and bookmarks, and the Iella/Sendo companion registry. **37 grammar topics are written** (5 Articles + 32 A1); all live: their ru and en texts have been read. The library has five collections of original texts, 25 of them for A2–B2, with questions about each, and 36 open articles by scientists (Frontiers for Young Minds, CC BY 4.0). A daily magazine adds up to four new open articles to the library; they are chosen by rules, not read by a person, and the app says so. The vocabulary bank has 445 words (A1 58, A2 93, B1 276, B2 18), read by Claude at the author's request and not yet by a person; they are learned in sets that ask a word before showing it; 6,872 recordings (American, Kokoro) cover the word catalogue. The planner runs as a textbook-ordered course with model-driven reviews and a pace set by how well the learner keeps passed topics (`session-prototype-10`), with a personal slip in the learner model (`knowledge-v1.9`), and passes all four criteria of offline validation v10 against a textbook course and Leitner on four synthetic learner types ([Offline validation](#offline-validation)). The server is a NixOS module (no host is running now) with backups (a local pgBackRest repository plus provider disk snapshots three times a week; S3 later), metrics and email sign-in, each covered by a VM test, and a host config for the pilot VPS at refl.uz ([Running on a server](#running-on-a-server-nixos)). Before the pilot the phone layout, the rest of A1 and a level filter at entry are still needed ([Stages](#stages)). Not built yet: full placement, the per-learner memory model, extended diagnostics and the quality dashboard. The implementation map is [docs/ARCHITECTURE_STATUS.md](docs/ARCHITECTURE_STATUS.md); everything below as a feature is the specification development follows, and what is built is listed under [Stages](#stages).
>
> The specifications in [`docs/`](docs/README.md) are written in Russian and are the single source of truth. This README is their English overview.

## Philosophy

refl is a personal learning system built as open educational infrastructure. The learner is at the centre: their knowledge, gaps and goals. Success is measured by how well a person learns to understand and apply things alone, so refl should make them less dependent on refl.

- The learner sets goals; the system proposes and explains, and never forces a route.
- Basic learning is free. Money comes from organisations, grants and donations, never from ads, data or paid shortcuts.
- Learning works offline; the network is for sync, updates and chat.
- The code is open (AGPL-3.0-only) and the formats are documented; anyone can build their own content on the same infrastructure.
- No AI as a source of truth: the core is deterministic and checkable.
- Not here: rankings, endless rewards, a score for a person's worth, forced routes. Full text and maturity criteria: [docs/00](docs/00-philosophy.md).

## Contents

- [Philosophy](#philosophy)
- [What is our own](#what-is-our-own)
- [Who it is for](#who-it-is-for)
- [How refl teaches](#how-refl-teaches)
- [Method](#method)
- [Learner model](#learner-model)
- [Quality control](#quality-control)
- [Other subjects](#other-subjects)
- [Content](#content)
- [Interface](#interface)
- [Motivation without pressure](#motivation-without-pressure)
- [Social features and safety](#social-features-and-safety)
- [Privacy](#privacy)
- [Architecture](#architecture)
- [Repository layout](#repository-layout)
- [Stack](#stack)
- [Development](#development)
- [Stages](#stages)
- [Specifications](#specifications)
- [License](#license)

## What is our own

| Part | What it is | Where |
| --- | --- | --- |
| Deterministic learning core | answer checking, learner model, placement and planner: one Rust implementation, bit-for-bit identical on the server and offline in the browser; no AI at runtime | [docs/01](docs/01-architecture.md) |
| Learner state model | assembled from proven parts (IRT-style Bayesian skill estimates, FSRS-6, a lognormal response-time model, beta estimates of misconceptions, graph propagation from knowledge space theory); what is ours is how they are combined: eight topic states and learner traits, each with its own remedy | [docs/03](docs/03-layer2-learner-model.md) |
| System quality control | not only content is checked, but also predictions, diagnoses, plans and real outcomes, via audit items | [docs/11](docs/11-quality.md) |
| Content compiler with formal checks | answer patterns compile to automata; that accepted and error patterns never overlap is proven with an automaton product, not tested on examples | [docs/02](docs/02-layer1-content.md) |
| Our own method | the "from reflection to reflex" cycle built from the techniques with the strongest evidence | [docs/12](docs/12-method.md) |
| Multi-subject core | English, then mathematics and Japanese on the same model and planner | [docs/10](docs/10-subjects.md) |
| Reproducible log | offline-first event log; any model state and any planner decision can be replayed and checked after the fact | [docs/02](docs/02-layer1-content.md), [docs/11](docs/11-quality.md) |

## Who it is for

- **Learners aged 8–20+**, from absolute zero to C1. Children learn under an adult's supervision; their accounts follow separate privacy rules.
- **IELTS candidates.** Strong general English first, then the exam format: timed mocks and a band forecast with an interval.
- **Mentors**: a parent, teacher, older brother or sister. They see their learners' knowledge map and weak spots, review writing, and get summaries.

refl is not "10 minutes a day". These are full sessions: deep explanations, production tasks (the learner writes the answer rather than only choosing), writing and listening.

## How refl teaches

```mermaid
flowchart LR
  PL[Placement<br/>~25 minutes] --> MAP[Knowledge map]
  MAP --> PLAN[Planner<br/>today's session]
  PLAN --> S[Session:<br/>reviews, new material,<br/>fixing errors]
  S --> CHK[Answer check<br/>in the core]
  CHK --> M[Learner model]
  M --> PLAN
  M --> MAP
```

**1. Placement.** Instead of a single CEFR letter, the starting state of the model: an estimate for every topic, vocabulary size and level per skill. Four steps from coarse to fine: overall level (anchor items), vocabulary, topic diagnosis within the level window, reading and listening. About 25 minutes and at most 40 items; a complete beginner exits after 3–4 items without impossible questions. Topic and word levels rely on the English Grammar Profile and English Vocabulary Profile (Cambridge).

**Level is not a letter.** CEFR borders are conventional, and the road from B1 to B2 is long. refl shows a continuous position with an interval and a per-skill profile: "B1 · 40% of the way to B2 (likely 25–55%)", with grammar, vocabulary, reading and listening shown separately, the "I can …" descriptors already covered, and what would move the learner forward most. The position is the sum of importance-weighted level coverages, so it does not jump at borders, and gaps at lower levels honestly pull it down ([docs/04](docs/04-placement-planner.md)).

**A break lowers the level.** Level is computed from what the learner knows now, with per-topic forgetting, so after a break it drops and its interval widens. There is no calendar threshold: well-learned material lasts long, recently learned material lasts days (research shows retention depends mostly on how well something was learned, and production fades faster than recognition). When the model sees noticeable forgetting (or after 14 days), the first session starts with a short production-first return check: what is recalled gets stronger than usual, what is forgotten goes into reviews before anything new. After 90 days the check is broader; after a year a new placement is offered ([docs/03](docs/03-layer2-learner-model.md), [docs/04](docs/04-placement-planner.md)).

**2. Planner.** Compares every possible action on one scale, value per minute:

- **learn**: a gap or a new topic; accounts for importance, prerequisite readiness (no Present Perfect for someone who doesn't have Past Simple), active misconceptions and how many topics wait on this one;
- **review**: memory has dropped below 90% or is about to.

A session is built as a knapsack problem within a time budget under pedagogical constraints: 15–35% reviews, new material, fixing misconceptions, mixing topics. The next item is chosen on the device, so it works offline. A 25-minute block is one session (pomodoro built in).

**3. Tasks** follow a ladder: recognition → guided production → free production. A topic is never considered mastered from multiple choice alone: recognition systematically overestimates knowledge.

| Type | Level |
| --- | --- |
| Multiple choice, find the error, matching, True / False / Not Given | recognition |
| Gap fill, transformation ("rewrite using since"), sentence assembly, translation uz/ru → en, dictation | guided production |
| Own sentence on a prompt, letters and essays, IELTS Writing Task 1/2 | free production |

Reading and listening are "passages": a text or audio with embedded tasks of any type. An IELTS section is the same passage with strict timing and conversion to a band.

**4. Confidence.** Before answering, the learner marks "sure / not sure". A confident error is a strong signal of a misconception; a lucky correct answer is weak evidence of knowledge.

**5. Feedback is a diagnosis, not "wrong".** Every distractor and error pattern is tied to a specific misconception. "I live here since 2019" is not just "an error": it is "Present Simple instead of Present Perfect with since", and the system shows a contrastive explanation and picks remedial tasks. A typo does not penalise grammar: it goes to the spelling topic, and the target topic counts as passed.

**6. Explanations** come in three depths: short, "why" and deep. The contrast with the native language is written separately for Uzbek and Russian (different texts, not translations). From B2, explanations default to English, with the native language one tap away.

**7. "Why this task".** The explanation comes from the same formula that chose the task: "Reviewing X: without a review, in 3 days the chance of recalling it drops below 90%", "Errors in Y seem to come from X; let's check X", "You've confused … 4 times; this task is exactly about that".

**8. Long-term plan.** Exam date → weekly load accounting for weak spots; the IELTS band forecast is only shown as a range and only when there is enough data.

### By skill

| Skill | What it will include |
| --- | --- |
| Grammar | A1–C1 topic graph, lessons, typed-answer tasks, error notebook |
| Vocabulary | a model by word senses (not words), FSRS for every sense, a personal dictionary: a word from a text goes into reviews together with its sentence |
| Reading | an open library by level, texts with personal vocabulary coverage, tap a word → card |
| Listening | our own audio (original scripts + local TTS), a player with a "gist → details → text → intensive" cycle, synchronised word highlighting, dictation with error classification (weak forms, linking), shadowing |
| Writing | free answers, metrics (length, linkers, variety), Hunspell and a local LanguageTool, an IELTS criteria checklist, a model answer, mentor review |
| Speaking | measuring instruments, not a chatbot: pronunciation by sound, intonation and rhythm (DSP on the device), fluency, vocabulary and grammar of speech via local models (whisper.cpp, ONNX) in an async queue |

## Method

Our own cycle built from techniques with the strongest evidence: **from reflection to reflex**. The learner first thinks about the rule and their own knowledge, then makes it automatic. Every technique is a data and planner mechanism, not advice to a teacher ([docs/12](docs/12-method.md)).

| Step | Technique | How refl does it |
| --- | --- | --- |
| Attempt before explanation | productive failure | pretest at the start of a lesson |
| Explanation | three depths, native-language contrast, concrete → pictorial → abstract | short / why / deep; timelines, fraction bars |
| Faded worked examples | worked examples, backward fading | a multi-step task shows some steps already solved; how many is decided by the model, not by the task number |
| Variation | variation theory | a series where exactly one parameter changes: since ↔ for, the sign of a coefficient |
| Practice | desirable difficulty, recognition → production ladder | target prediction 0.7–0.8 |
| Interleaving | interleaving | confusable topics mixed after the blocked phase |
| Diagnosis and refutation | diagnostic distractors, buggy rules | a contrast pair or a numeric counterexample to the wrong rule |
| Self-explanation | self-explanation | a "why?" question after a correct answer; confidence calibration |
| Spacing | retrieval practice, spacing | FSRS-6 |
| Automaticity | fluency | retrieval-time model, fluency drills |

## Learner model

The model is a pure function `fold(state, event) → state` in the Rust core. For every knowledge component it keeps four independent quantities and predicts the answer to any task before the learner sees it.

| Quantity | Meaning | Remedy when low |
| --- | --- | --- |
| Knowledge μ, σ | how well the learner knows the rule and how sure the system is | explanation and tasks |
| Memory S, D, R (FSRS-6) | stability, difficulty, probability of recall now | review |
| Fluency τ | how fast a correct answer is recalled, reading and typing left out (lognormal time model) | speed practice |
| Misconceptions α, β | strength of each wrong idea and reliability of the estimate | contrastive tasks |

"Doesn't know", "forgot", "knows but slowly" and "knows but holds on to a wrong idea" are four different states, and each is treated differently.

**Extended diagnostics.** Four more topic states: "confuses similar topics" (knows both separately, mixes them up together), "knows it in one form but not another" (recognises but can't produce; solves a bare problem but not a word problem), "correct but doesn't know the rule", "root cause in a prerequisite". And learner traits: rapid guesses (such answers do not change the estimate), confidence calibration, slips, pace, hint dependence, fatigue. A new axis first lives as a log diagnostic and becomes a model parameter only if it improves prediction accuracy on real data.

FSRS-6 memory: R(t) = (1 + F·t/S)^(−w₂₀), F = 0.9^(−1/w₂₀) − 1. Forgetting temporarily lowers the skill in predictions; a review restores it.

**A topic is mastered** when all hold at once: the probability that skill is above the threshold is ≥ 0.8; the learner is fluent on it; at least two correct answers on typed or free-answer tasks.

**Fluency** (model v1.3, [docs/03](docs/03-layer2-learner-model.md)) measures recall, not the whole answer time. The answer event records only per-task totals: time to the first tap or keystroke, typing time, characters typed and deleted, the input device and how long the page was hidden; never the rhythm of keystrokes, which is biometric. Retrieval time is the time to the first input, plus, for typed answers, any typing beyond 1.5 times the learner's own usual time for that many characters (their typing speed per device, shrunk to 1.5 characters a second on touch and 3 on a keyboard). It is compared with the expected retrieval time of the task family, βᶠ: the author's expected time minus the time to type the reference answer. In the prototype βᶠ is that prior; later it will be calibrated on many learners' answers, never on one learner's, or it would absorb that learner's own speed. Only clean answers count: correct, first attempt, no hint, no rapid guess, page never hidden, not the first answer after a new instruction, a task not seen in the last 3 days. A topic is fluent after at least 6 such answers if the learner is at most 1.22 times slower than expected, or, for learners who are slow everywhere but steady (slow readers, young children), if the topic is no slower than their usual pace on topics they know and the times are steady. The same residual sets the FSRS grade: slow is Hard, fast is Easy.

**The model checks itself:** the prediction is made before the task is shown, and "prediction vs outcome" calibration is visible to the learner in the "Model" tab of the statistics. A new model can run "in the shadow" next to the old one (the `LearnerModel` trait) and be compared on the real log.

**Built so far: version 1** (`core/src/model/`). Knowledge, FSRS-6 memory (default weights of py-fsrs 6.3.3 / fsrs-rs 7.0.0), fluency, misconceptions, the rapid-guess filter and the spread of success to prerequisites are one fold. One `predict` function serves the fold, the planner and calibration, and the fold reports the prediction made when the task was shown. From the state the core derives KC statuses (including "long-term" and "forgetting"), the continuous level per domain with an 80% interval, and whether the next session starts with a return check. Unknown events mark the state incomplete. A late event or a `reclassified` triggers a full replay, which folds each corrected answer with its latest verdict. The same log gives the same state hash on the server and in WASM; a test folds 20 000 generated events both ways. 100 000 events fold in about 0.13 s natively. Not in v1: extended diagnostics other than rapid guesses, and the "Why?" task kind. A mentor's "known" mark is one weak observation (weight 0.3) of μ and σ only, so it never masters a topic by itself. The v1 readings of the formulas are in docs/03, «Уточнения версии 1». **Versions 1.1–1.2** (M2) add process noise: at the start of processing an answer, where the daily growth η·Δt is applied, every topic of the answer gets σ² += q, q = 0.02, so old errors weigh less. The prediction (also the planner's `predict`) and the update use the same σ², at the moment the task was shown. The frozen benchmark v1 was run with q = 0 (`model-params.json`); `just bench-v1` now differs from `expected.txt` by this change. **Version 1.3** replaces automaticity by fluency (above): τ, the counted answers and the last 8 residuals per topic, typing speed per input device and the baseline pace per subject are in the state. The family table (instruction and βᶠ prior of every family) is built from the bundle's current tasks when it is loaded and is part of `fold_version`, so frozen bundles still fold. Event schema 2, not released yet, carries the timing fields and drops `backgrounded`; answers upcast from schema 1 never count for fluency. The model version is now `knowledge-v1.3+<parameter hash>`, so old snapshots are not reused. Counted answers are the clean ones: the first answer under each instruction in a session does not count, nor does a task answered in the last 3 days (both are priors to revisit on pilot logs); an answer whose parts of time exceed the whole is accepted, updates knowledge, does not count for fluency and appears as `timing-inconsistent` in the quality report. On the simulator ([`tools/sim/bench/g/`](tools/sim/bench/g/README.md)) 13–15% of correct answers count; with the first rules (after any change of instruction, 14 days) only 2% did. These are simulator numbers, not a measure of the model.

## Quality control

How do we know the system understands the learner and builds a good plan? Predictions can be checked directly, plans only indirectly, so there are several levels ([docs/11](docs/11-quality.md)):

| Level | Question | Instrument |
| --- | --- | --- |
| Prediction | does the model predict answers? | log-loss, calibration, baselines, shadow models |
| Diagnosis | are misconceptions and difficulties identified correctly? | a diagnosis as a prediction of the next error; content audit: dead distractors, unrecognised answers, difficulty mismatch |
| Rules | does a plan violate pedagogical constraints? | a validator on every plan, zero violations allowed |
| Outcome | is "mastered" really mastered? | audit items chosen not by the planner, 7 / 30 / 90 days after mastery |
| Decisions | is the plan better than alternatives? | a decision log with reasons, micro-randomisation of near-equal options, a learner simulator (built on a different model than ours) against baseline planners |
| Outside view | do we agree with people? | external tests, mentor overrides, blind scoring of writing |

**Prototype session builder** (built for the "Articles" prototype, `core/src/plan/`, [docs/04](docs/04-placement-planner.md), «Сборка сессии в прототипе»). A simple session without the value-per-minute knapsack: a 10 / 15 / 25-minute budget, an upper bound rather than a target, filled by tasks' expected time and by explanations (100 words a minute times the learner's own reading-speed factor: the median ratio of their actual to expected reading time, pulled towards 1; a per-explanation correction waits for population statistics); a session with nothing valuable left ends early and records why (time is up, nothing due, reviews done, the topic practised alone reached its cap, the topics were mastered, the topic is deferred, an otherwise eligible task was rejected by the three-in-a-row rule with nothing else left, or no unseen task is left); FSRS reviews up to 35%, no new topic while reviews don't fit; up to two topics to learn among those not yet mastered (the second opens only when nothing else is left to interleave, see P1 below) (a topic set aside after 12 tasks without progress comes back the next day), picked by learning value with seeded micro-randomisation among near-equal options; a block of tasks on it, then interleaving with reviews, contrasting topics and other started topics, never more than three in a row while anything else can be given (see P1b below); a final block of this session's errors in new variants. The next task is picked by target difficulty, the type ladder and family freshness; six adaptation rules re-plan after each answer. Every plan and every task choice is logged as `plan_issued` with its candidates, factors, seed, propensity, dominant factor and validator violations. The plan is a pure function of the session's answers, the learner state and the bundle, recomputed after every answer; the core API is `build_session`, `next_item`, `adapt` and `validate_plan`. A session plan takes under 1 ms and a task choice about 0.1 ms on 200 topics (native; in WASM under wasmtime about 1.3× that).

**P1, practice volume** (planner `session-prototype-2`, docs/04). A session keeps going while a started, not-mastered topic can get a task and time is left. A topic is practised in a block until its block closes (3 correct, one of them typed), then interleaved with reviews, contrasting topics and other started topics, still never more than three in a row. If nothing is left to interleave with, a second new topic opens (at most two per session), picked the same way as the first. The reason a session ends goes into `plan_issued` (new field `end`, event schema 2; an upcaster lifts version 1 events).

Measured on the simulator ([`tools/sim/bench/p1/`](tools/sim/bench/p1/README.md), `just p1`, 200 learners × 30 days, seeds 1 and 2, the content with the "a / an requires first mention" edge). After P1, ours masters 4.5 / 4.4 topics per learner (2.7 / 2.8 before; «only FSRS» 3.6 / 3.7), with a median of 6 / 5 calendar days to mastery (12 / 11 before; FSRS 5 / 4). Practice in the first five days barely changed (7 answers and about 1.8 minutes a session): the content graph has one root topic, so a fresh learner has nothing else ready. «Only FSRS» is still ahead on early volume (15 answers, 3.0 minutes), on median session length later (2.2 against 1.7 minutes) and on calendar days to mastery. P1 has a cost: false mastery is 11.3% / 10.1%, at or above the 10% cap (FSRS 14.5% / 13.3%), and truly known topics per active hour fell from 3.3 to 2.9 (FSRS 2.7 / 2.8). No advantage is claimed: simulator v2 decides.

**P1b, a topic practised alone** (planner `session-prototype-3`, docs/04, «Одна KC без партнёра»). When nothing is left to interleave with and no second topic can open, the topic being learned no longer stops after three more tasks: it keeps getting interleaved-practice tasks one after another until it is mastered, runs out of unseen tasks or time, or has had 12 of them in the session (a starting value, not tuned). Three in a row applies again as soon as a review, a contrasting or started topic, or a second topic appears; the second-topic rule is still checked after every answer. The final block is outside the 12. Two end reasons replace "nothing left to interleave": `kc_cap` and `kc_mastered`. The plan validator checks the run rule and the new cap on the steps ahead with its own reading of whether anything else is left.

Measured in [`tools/sim/bench/p1b/`](tools/sim/bench/p1b/README.md) (`just p1b`, same cohort and content as P1, seeds 1 and 2). In the first five days a session now has a median of 15 answers and 3.7 minutes (7 and 1.8 after P1; «only FSRS» 15 and 3.0), and most of those sessions end because the root topic has no unseen task left. False mastery rose to 13.3% / 12.8%, above the 10% cap, and truly known topics per active hour fell to 2.7 / 2.6, so P1b does not pass its acceptance. The same measurement traced the earlier rise of false mastery: from 3.3–3.8% (M2) to about 10% it comes from the content (bundle v2 adds the edge "a / an requires first mention"), not from model 1.2 (0–1 point) or P1 (1–3 points). An experiment that required a correct typed answer at least 12 hours after a topic's first answer before calling it mastered changed nothing: almost no topic is mastered on the day it is first answered. It stays off main.

**P1c, the second topic** (planner `session-prototype-4`, docs/04, rule 6). The second topic of a session is now picked from all topics at the moment, not only from those that were ready when the session started: a topic whose prerequisite was practised earlier in the same session can open. Topics set aside today by the 12-tasks rule still cannot. Measured in [`tools/sim/bench/p1c/`](tools/sim/bench/p1c/README.md): days 1–5 average 20.8 / 20.6 answers and a median of 4.8 / 4.9 minutes a session (P1b: 17.6 / 17.5 and 3.7), 4.9 / 4.8 topics mastered per learner, false mastery 14.5% / 13.8%, still above the 10% cap.

Where that false mastery comes from (`just p1c`, same page). At the moment of mastery the model is not fooled: false and true cases reach the bar the same way, mostly from the topic's own answers, and the learner's real skill is above it in both. Mastery always fires when the confidence condition is met last. Two things go wrong after it. 53–69% of the false cases are topics learned in one or two days and forgotten within a week, while the model's default FSRS memory still expects 90% recall. The rest are topics the learner still knows, whose tasks also need a secondary topic they have not learned. With "a / an requires first mention", 5 of the 12 first-mention slots need a / an, which comes later; this is how that edge moved false mastery onto first mention. Two topics, first mention and a / an, carry 74–85% of it. The structural options are in the report; none is applied.

**Simulator run** (`just cohort`: 200 learners, 30 daily sessions on "Articles", all topics treated as live). No plan or task choice broke a validator rule in about 140,000 checks. Three arms on the same learners and seeds:

| | ours | only FSRS | only FSRS + our task choice |
| --- | --: | --: | --: |
| topics mastered per learner | 1.24 | 0.22 | 0.28 |
| topics truly known at the end | 3.2 | 1.2 | 1.2 |
| recall of mastered topics at the end | 0.90 | 0.79 | 0.84 |
| frustrated sessions | 10% | 77% | 75% |

The third arm shows that our task choice on its own adds little. An audit of this run ([`AUDIT.md`](tools/sim/bench/v1/AUDIT.md)) found where the gain comes from: how the baseline was built. The baselines start every learner on "a / an", whose tasks all need the "first mention" topic, but the graph has no edge between them, so they never teach it and 182 of 200 learners never master "a / an". Ours moves on after 12 tasks without progress; the baselines wait for mastery. With that one edge added in memory, «only FSRS» masters 2.15 topics per learner against 0.92 for ours. We claim no planner advantage until simulator v2. Two weak spots: the model needs a median of 46–65 answers per topic to call it mastered (there is no fixed target any more: docs/03 now asks for the fewest answers with false mastery at most 10%), and sessions are short. Ours take a median of 1.8 minutes on days 1–5 and 1.5 on days 6–30, and 94% of them end because the topic's block is closed and nothing is left to interleave with it. The baselines take 2–3 minutes and always end when the topic's tasks run out. With five topics of about 13 tasks each, no planner fills 25 minutes.

This run is frozen as simulator benchmark v1 (`tools/sim/bench/v1/`, bundle in `content/bench/v1/`): the git tag `bench-v1` freezes it, and `just bench-v1` reproduces it byte for byte by building the tag in a temporary worktree, whatever the current planner and model are. A test checks only the simulator's own determinism: the same seed gives the same learners and hidden-state trajectory. Changes to the simulator, its baselines or its metrics go into v2; a new reference result is a new versioned output naming its commit; v1 is never edited ([docs/11](docs/11-quality.md)).

**Why the model is slow to call a topic mastered** (measurement M1, [`tools/sim/m1/REPORT.md`](tools/sim/m1/REPORT.md), `just m1`). The model treats a learner's skill as fixed between answers, so an early error weighs as much as today's success. When a learner first gets 80% of a topic's tasks right, the model's estimate is still about two logits behind, and it calls the topic mastered only after a median of 54 answers. Replaying the v1 logs through variants of the update shows that letting the estimate drift (a variance increase before each answer, or a larger daily one) cuts this to 41–46 answers, keeps false mastery under 10% and predicts answers better. Lowering the thresholds saves answers only by moving the bar. **M2 results** (v1 against v1.1, `just m1` and `just m2`; 200 learners × 30 days; false mastery = share of mastered topics whose true correct rate 7 days later without reviews is below 0.7). Same logs, replayed: median answers to mastery for the topics v1 mastered 54 → 46 (seed 1) and 51 → 42 (seed 2); false mastery 3.2% → 5.1% and 1.2% → 5.3%; log loss 0.4953 → 0.4720 and 0.4819 → 0.4601. Learners following the v1.1 planner (on-policy): 1.24 → 3.75 mastered topics per learner (seed 2: 1.25 → 3.43), median 54 → 51 answers (51 → 50), false mastery 3.2% → 3.5% (1.2% → 3.5%). On-policy log loss is not comparable: v1.1 learners reach harder topics and the log loss rises (0.4953 → 0.4979; 0.4819 → 0.5025). These are the numbers of model 1.2 (q at the start of processing, the same σ² for prediction and update) with the planner before P1; the first M2 run, with q after the prediction, differed in the third digit. With the P1 planner the same runs (`just m1`, `just m2`, outputs as committed now) see about twice as many answers, and q = 0.02 then goes over the false-mastery cap on-policy: 13.4% (seed 1) and 10.4% (seed 2), against 5.1% and 5.8% for v1; off-policy 9.5% and 8.9%. q stays an expert prior to refit on pilot logs, but this is a warning about its value. The model still under-reports confidence where it says under 10% (the learner is above the bar 56–63% of the time under v1.1, 74–77% under v1). Seed 1 is the bench v1 cohort; seed 2 is a fresh one on the same frozen content; the numbers are the simulator's, not pilot results. The spec change (M2, knowledge model v1.1) is in docs/03: before each knowledge update, every topic of the answer gets extra variance q = 0.02 (an expert value, to be refitted on pilot logs); the p′ formula now uses the smoothed slope like the code; "15–25 answers" is replaced by "fewest answers with false mastery ≤ 10%, measured on held-out items 7 days later without reviews"; θ* = 1.5 and γ = 0.3 stay, with the measured trade-off recorded.

**Learners who already know something** (planner `session-prototype-10`, docs/04, «Этап 1» and «Тема ниже уровня»). The placement used to add the level up from the mastery of each topic, and ten answers cannot prove thirty topics: one wrong answer put a learner who knows all of A1 near level 0. The level is now one number read from all the answers. A topic at least half a level below it is not taught: it gets one production task without an explanation, a right answer sends it to review, a wrong one to ordinary study. Measured in [`tools/sim/bench/level-checks/`](tools/sim/bench/level-checks/README.md).

### Offline validation

**The question:** does our planner teach better than the simple alternatives? Without real learners yet, we answer it on simulated ones (`tools/sim`, `validate run`). A simulated learner has a hidden "true" knowledge that the planner cannot see; it answers tasks, learns and forgets by its own rules. Each strategy gets the same learners, 2000 answers at 20 a day, and then we measure what the learner really remembers right after the course (R0), 7 days later (R7) and 30 days later (R30). R30 is the main number: it is what is left a month later.

Three strategies:

- **S0, textbook**: topics in the course order, each until it is passed, no planned reviews;
- **S1, Leitner**: flashcard boxes, the classic spaced-repetition baseline;
- **S4, our product**: the course order for new topics plus reviews chosen by the learner model.

Four kinds of simulated learner, each built on a different theory than our model, so that our model cannot simply "recognise itself": **hetero** (six archetypes: from zero, uneven, fossilised errors, fast but careless, guesser, steady; native-language misconceptions with a strength), **bkt** (knowledge tracing: a topic is known or not, can be learned and forgotten), **actr** (ACT-R memory: every practice leaves a trace that decays), **wrong-graph** (bkt, but the real prerequisites differ from our graph).

Four criteria, fixed since v1 and never changed after a result. "Ahead" means the lower end of the 95% confidence interval (cluster bootstrap over learners, B = 2000) is above the bound:

| | criterion | in plain words |
| --- | --- | --- |
| C1 (required) | S4 − S1 in R30 > −0.03 for all 4 learner types | we are never noticeably worse than flashcards |
| C2 | S4 − S0 in R30 > 0 for at least 3 of 4 | we beat a textbook course |
| C3 | S4 − S1 in R30 > 0 for at least 3 of 4 | we beat flashcards |
| C4 | on S4 answers our model's Brier score is lower and AUC higher than a naive predictor's, for at least 3 of 4 | the model predicts the learner's answers better than "the learner's average so far" |

**Protocol.** Every run is pre-registered: its README with the change, the criteria and a new seed is committed and pushed before the run; the results are a separate commit; a seed used for exploration is never used to confirm. Changing a simulated learner right after a result is not allowed; such a change is its own pre-registered run.

| run | what changed | C1 | C2 | C3 | C4 |
| --- | --- | :-: | :-: | :-: | :-: |
| [v3](tools/sim/bench/validation-v3/README.md) | before the course mode | pass | fail (textbook ahead everywhere) | pass | 3/4 |
| [v4](tools/sim/bench/validation-v4/README.md), seed 4 | course mode (`session-prototype-6`) | 4/4 | 3/4 | 4/4 | 2/4 |
| [v5](tools/sim/bench/validation-v5/README.md), seed 5 | fixed a hetero bug that penalised practice under a misconception | 4/4 | 4/4 | 4/4 | 2/4 |
| [v6](tools/sim/bench/validation-v6/README.md), seed 6 | hetero now forgets: memory stability saturates at 60 days instead of growing without a limit | 4/4 | 4/4 | 4/4 | 2/4 |
| [v7](tools/sim/bench/validation-v7/README.md), seed 7 | pace by retention (`session-prototype-7`, below) | 4/4 | 4/4 | 4/4 | 2/4 |
| [v8](tools/sim/bench/validation-v8/README.md), seed 8 | personal slip (model 1.6, below); its rule compared across seeds and tripped | 4/4 | 3/4 | 4/4 | 3/4 |
| [v9](tools/sim/bench/validation-v9/README.md), seed 9 | personal slip against 1.5 on the same learners; adopted | 4/4 | 4/4 | 4/4 | **3/4** |
| [v10](tools/sim/bench/validation-v10/README.md), seed 10 | simulated answer times fixed; hard topics (40 answers without three right in a row) tested and left off | 4/4 | 4/4 | 4/4 | 3/4 |

v10 also measured **false mastery** for the first time on this graph: of the topics the model calls mastered, 4.0–8.2% would be answered right less than 70% of the time a week later without practice (limit 10%, docs/03). Earlier runs could not show it: the simulated times of typed answers contradicted each other, and almost no topic could be mastered.

v6 numbers (v7 repeats them within 0.02; see its README). Difference in R30, S4 minus the other strategy (share of topics remembered after 30 days, 95% CI):

| learner | S4 − S0 (textbook) | S4 − S1 (Leitner) |
| --- | --: | --: |
| hetero | +0.110 [+0.094, +0.126] | +0.139 [+0.133, +0.145] |
| bkt | +0.019 [+0.014, +0.024] | +0.193 [+0.183, +0.203] |
| actr | +0.007 [+0.006, +0.007] | +0.413 [+0.409, +0.416] |
| wrong-graph | +0.009 [+0.003, +0.016] | +0.228 [+0.217, +0.238] |

What this does and does not say:

- Flashcards lose by a wide margin under every learner type; a textbook course is a strong baseline, and we beat it by a lot only under hetero, the learner with native-language misconceptions that our tasks target. Under the other three the gain is 1–2 points.
- **Early weakness:** if study stopped after 400 answers, the textbook would be ahead under bkt (−0.130) and wrong-graph (−0.060), and under wrong-graph still after 1000 (−0.067). An exploration on a separate seed ([`fast-start`](tools/sim/bench/fast-start/README.md)) located the cause: once a session's one or two new topics have closed their blocks, the rest of the session goes to spare retrieval of every started topic, about a third of the first 400 answers. Turning it off makes the product fast under bkt and wrong-graph but costs much of the lasting gain under hetero and actr, Opening more new topics per session trades one for the other along a curve (under hetero R30 0.86 → 0.77 at up to 8 topics, under bkt 680 → 380 answers to 70%), because the two learners disagree on whether practice after a topic passed is useful. The planner therefore sets the pace per learner (**pace by retention**, docs/04): a learner whose spaced retrievals of passed topics are right at least 90% of the time (r*, at least 5 of them, the latest 20) gets the next course topic as soon as the session's topics have closed their blocks, up to 8 a session; anyone else keeps the slower rule. In v7 this cut bkt's answers to 70% from 720 to 560 and halved its early gap to the textbook, with hetero and actr unchanged; the textbook is still faster under bkt (340), and wrong-graph did not change.
- **C4 fails 2/4:** under actr the model predicts worse than the naive predictor, under hetero its AUC is level with it (0.718 vs 0.723). A breakdown on a separate seed ([`c4-diagnosis`](tools/sim/bench/c4-diagnosis/README.md)) shows where: the first answer on a new topic (the core predicts about 0.67 for every learner; the real share right is 0.26–0.62), overconfidence at the top (predicted 0.9–1.0 comes true 0.83–0.88; the slip is one number for everyone), and slow recovery after errors. With many answers on a topic the core beats the naive predictor. The first fix is a **personal slip** (model 1.6, docs/03 «Личный срыв»): the shared 0.05 plus the errors beyond the model's expectation on answers it predicted at 0.85 or more. In v8 C4 passed for the first time (3/4: hetero joined bkt and wrong-graph; actr still fails). v8's pre-registered rule compared retention with v7 across seeds and tripped under bkt (−0.015, a seed effect), so v9 ran both models on the same learners: C4 passes 3/4 under 1.6 and 2/4 under 1.5, retention changes by at most −0.005, and the personal slip is on by default. Under actr the model still predicts worse than the naive predictor. A per-learner prior for a new topic was tried and dropped: it helped the first answer and hurt the next ones.
- These are synthetic learners. No efficacy claim follows from them; they rule out obvious mistakes before the pilot.

**Extended measurement** ([`extended-v1`](tools/sim/bench/extended-v1/README.md), `validate extended`, same setup and seed as v6, descriptive). S0 above is an *ideal* textbook: it never moves on before three right answers in a row. It adds **S0b, an ordinary fixed-pace course**: the same topics and tasks, an equal share of the answers for each topic whether or not it was learned, and a review unit after every 4 topics. It also measures recall 90 and 180 days after the study and **answers to a level** (until the mean true recall over the learner's topics reaches 50% and 70%).

| learner | R30: S0 ideal | S0b ordinary | S4 product | answers to 70%: S0 ideal | S4 product |
| --- | --: | --: | --: | --: | --: |
| hetero | 0.744 | 0.485 | 0.853 | 600 | 140 |
| bkt | 0.400 | 0.240 | 0.419 | 320 | 720 |
| actr | 0.825 | 0.294 | 0.832 | 560 | 480 |
| wrong-graph | 0.383 | 0.215 | 0.392 | 1040 | 1480 |

Against the ordinary course the product is ahead by 0.18–0.54 in R30 under every learner type. In speed it is about 4× faster than the ideal textbook under hetero and slightly faster under actr, but about twice as slow under bkt and wrong-graph: the early-stage weakness, measured directly. 180 days after the study, with no study in between, the differences to the ideal textbook vanish.

Repeated on the current core ([`extended-v2`](tools/sim/bench/extended-v2/README.md), seed 11): against the ordinary course +0.18 to +0.54 in R30 again, 1.8 to 2.8 times as much retained; against the ideal textbook +0.11 under hetero and +0.01 to +0.02 under the others.

Reproduce: `cargo run --release -p refl-sim --bin validate -- run content/bench/v4/bundle.json 500 2000 6` (about 35 minutes on 2 cores). Other modes (`sanity`, `explore`, `ablate`, `trace`, `archetypes`) are for exploration on separate seeds.

Metrics are computed per topic and per answer, not per learner, so they are meaningful even with a few learners; each is shown with a confidence interval. For pooled metrics it is a cluster bootstrap over learners (resample learners with replacement, B = 2000, 80% and 95% percentile intervals, fixed seed), because one learner's answers are not independent; the Wilson interval stays only for a single learner's own view. Model parameters live as expert priors that data shifts in proportion to its volume, and a fitted parameter is accepted only if it improves log-loss both on the last 20% by time and with each learner left out, with its interval from the learner bootstrap. The pilot is exploratory: its results guide the next stage and are not evidence of effectiveness for a population.

**Pilot.** 6–15 learners give about 25,000 answers in three months: enough to calibrate the model and check retention at stage 1, but not to compare planners across learners (the simulator and micro-randomisation do that). Synthetic learners test code and thresholds, but parameters are never fitted on them. Success criteria are written down before launch; causal evidence in a small group comes from a multiple-baseline design: topics not yet being taught to the same learner serve as the control. No public efficacy claims before six months of data ([docs/11](docs/11-quality.md)).

## Other subjects

Shared by all subjects: knowledge graph, misconceptions, slots, log, learner model, placement, planner, quality control, method. A subject supplies a level scale, topic domains, an input checker and item kinds; an item kind is the `ItemKind` trait in the core ([docs/10](docs/10-subjects.md)).

- **Mathematics.** The goal is a reference course that beats the best products in the industry on diagnostic precision and adaptivity, without AI at runtime. The curriculum is our own: topic dependencies follow the logic of mathematics and researched learning trajectories; from the Singapore, Japanese, Davydov and Chinese traditions, Cognitive Tutor and ALEKS we take what each does best; the Uzbek state standard is only a grade mapping. Our own deterministic module in the core, no external CAS, verified by property and metamorphic tests and a golden corpus: exact rational numbers, expressions with canonicalisation and exact equivalence checking. A correct answer = equivalence + a form requirement ("expand the brackets" does not accept `(x+1)²`). Buggy rules (`(a+b)² → a²+b²`) are executable: from them the core derives expected errors, distractors and a numeric counterexample. Seeded problem generators (one template, unlimited tasks, each verified at build time), multi-step solutions, visual primitives (number line, fractions, coordinate plane). Scale: grades 1–11, then university tracks.
- **Japanese.** Scale pre-N5 (kana) → N5…N1, input via IME without romaji, readings in content markup (`{食|た}べる`) give both furigana and accepted answers without a runtime analyser; common errors (っ, dakuten, long vowels, particles) are misconceptions with patterns. Uzbek is also agglutinative with SOV order, so contrast with it is especially useful.

## Content

Content is code: everything lives in git, is written in [Nickel](https://nickel-lang.org) and goes through `content-build` on every commit.

**A knowledge component (KC)** is a small testable rule with "requires" and "part of" links. The topic graph is the basis of the knowledge map and the planner. Vocabulary is modelled separately: a word sense with frequency rank, forms and audio, via FSRS rather than the graph.

**A misconception** is a named wrong idea (with its origin: native-language transfer, overgeneralisation, …) and a remedy topic.

**An item family** is one construction in 40–60 variants: on review the learner gets a different family member, so the system tests the rule, not memory of a particular sentence.

**Answer pattern language.** Accepted and erroneous answers are described compactly and compiled to an automaton:

```
I have (lived|been living) here since 2019 [.]
(a|an) apple
```

Alternatives `( | )`, optional `[ ]`, nesting up to 4, no repetition: the language is always finite. Normalisation (case, spaces, apostrophes, unambiguous contractions) is versioned and lives in the core: one implementation for the build and for checking on the learner's device.

**What content-build checks:**

- schema and references (KCs, misconceptions, explanations, audio);
- every task has only the fields of its kind, so a checker setting on a choice task is an error;
- subjects: ids carry the subject prefix, levels and domains exist in the subject, the scale has a positive step, a task's KCs and the spelling KC belong to its subject, and `requires` never crosses subjects;
- no prerequisite cycles in the graph;
- no implied prerequisite: if every session-available task of topic A has topic B as a secondary topic, A must require B (the task cannot be solved without B, and the planner could otherwise give A first). The current content has the required `en.gram.article.a-an-sound` → `en.gram.article.first-mention` edge, so this check passes; a new missing edge fails the build;
- no redundant `supports` edge: a soft `supports` link between two topics already joined by a `requires` path (either direction) is an error, since the hard dependency says it already;
- no downstream secondary topic: a secondary topic of a slot must not require the slot's primary topic, in any task, whatever its status. The planner gives the primary first, so the learner would meet a rule they have not studied, and an edge cannot fix it (it would close a cycle). A prerequisite of the primary or an unrelated topic is allowed. This is why the five first-mention tasks with a vowel noun (*an umbrella*, *an egg*) have a / an as primary;
- one instruction per task family, whatever the status (`family-instruction`): fluency reads the instruction and the expected retrieval time of the family;
- explanation markup, as the app reads it (`*…*` is an English fragment, `**…**` the key form): in a ru explanation, micro-explanation or hint, two or more Latin letters outside `*…*` are the error `english-outside-markup`, and an unpaired `*` or `**` in any language is `markup-unbalanced`. uz is written in Latin script and en is English, so review checks their markup. The error names the record, the language and the fragment;
- every task has a primary KC and enough distractors and error patterns, each tied to a misconception;
- the correct answer is accepted, distractors are not;
- accepted and error patterns do not overlap, checked by an exact automaton product with the shortest witness in the report;
- topic status (live / draft) is computed: live only with a reviewed explanation in ru and en, at least 10 tasks, 3 families, 3 production tasks and difficulty spread over two adjacent levels.
- **publication:** a published task version never changes or disappears. The server rejects a bundle that lacks a stored (task, version) projection or changes one, even if `item-versions.lock` was lost; the lock's digest only guards the file itself.
- **review gate:** a text written by Claude is `draft`, in every language, until a named person has read it (`reviewed` without `by` is a build error). A draft is never shown to a learner: the language chain interface → ru → en skips it. A topic is live only if its title, its explanation, the micro-explanations of the misconceptions its tasks diagnose, and those tasks' instructions are reviewed in ru and en; the report says which one blocks. A task goes into a session only if its `why` and `hint` are reviewed in ru and en, and a topic's live conditions (≥ 10 tasks, 3 families, 3 production tasks, difficulty spread) count only such tasks. **A review is bound to the text:** each review record stores the SHA-256 of the exact text it covers, and editing a reviewed text is the build error `reviewed-text-changed` until a person re-reads it and the new hash is set. uz is optional and not shown until reviewed. The "Articles" unit's uz, ru and en texts were reviewed by Hara (`content/reviews.lock`), and its five topics were live from 2026-11-25. On 2026-12-01 the A1 explanations were rewritten (v2) and the English in ru texts was wrapped in `*…*` (markup only); the edited texts lost their review (`just drop-stale-reviews`), so every topic is draft until Hara re-reads them. A topic needs at least 10 live tasks in at least 3 families, with no upper bound: practice volume per session is limited by the task count (P1b). A family may hold tasks with different primary topics. A line in that file whose record is gone is the build error `orphan-review`. A topic that only receives observations from other tasks (`observed_only`, like the subject's spelling topic) is never live and is not listed by `just missing`. Tests check review state only on fixtures, so a new review never breaks CI. `just review` writes, to `target/review/`, the review queue (by language, keyed by record id and field, `path:line` only as a hint), the hashes, and a file of every task as a learner sees it; `just mark-reviewed` marks records reviewed and writes the hash to `content/reviews.lock`. No flag, variable or marker file switches a build check off, tests included.
- every `contrasts` pair has a live task whose wrong answer is right for the other topic (`confuses_with`), so confusing the two can be measured. A pair without one blocks both topics from going live, whatever their status; the report lists it.
- task versions are locked: `content/item-versions.lock` holds, for every published (task id, version), the *model projection* of that version (kind, per-slot topics with roles, number of choices and diagnosed misconceptions, difficulty, expected time, family). content-build only appends to it; changing the projection of a published version without a version bump, or losing an entry, fails the build (`projection-changed`, `lock-corrupt`; CI runs `--locked`).

The result is a deterministic bundle; the content version is the SHA-256 of its contents. The bundle carries the projections of all published task versions, so the fold finds the task of an old event even after the task's version was bumped; full task bodies are current-version only. If an author later adds an accepted answer, old events do not change: the server writes `reclassified` and the model is recomputed.

**Content cost** is reduced by three things ([docs/02](docs/02-layer1-content.md)): tools (`scaffold` for topics and misconceptions in uz / ru / en, interactive `test-item`, a "what is missing before live" report), order (topics with the highest importance and the most dependants first) and a "draft → automatic checks → review" flow where the author only reads what has already passed checks. In mathematics, generators produce most of the tasks.

## Interface

The design code is in [docs/08](docs/08-design.md) and is being revised; until then the prototype follows the artboards in [`design/reference/`](design/reference/README.md). Its fixed parts: the serious structure of a work tool (side panel, ⌘K search, dense data) with the living feel of a learning platform (illustrated scenes, motion where it means something). Mobile first: one column, large touch targets.

| Screen | What is on it |
| --- | --- |
| Today | the session route, skills, memory, forecast |
| Session | one main action, "sure / not sure", a diagnosis after the answer |
| Knowledge map | the topic graph coloured by state |
| Statistics | monthly summary and "Advanced": skills, memory, vocabulary, errors, time, model honesty (docs/09) |
| Error notebook | builds itself: error, correction, rule, misconception status |
| Notes | markdown with `[[…]]` links, attached to a topic, word or text, a note graph over the knowledge map |
| Library | open texts by level |
| Profile | animated background, framed avatar, title, achievements, cards, gifts |

**Themes** are data packages: tokens, illustrations by slot, sounds, companion looks. A new theme or a redesign does not touch screen code. Light and dark schemes follow the system.

**Companions** (docs/06) are pixel characters with their own story: **Iella**, a swallow mail carrier, and **Sendo**, keeper of the library. The story only advances on real milestones (level, mastered topics), never on streaks or time in the app. A companion never scolds or pressures, and stays still while the learner answers. Iella's colours follow only light and dark mode, never the palette or skin: every palette shows the approved bird from `design/iella/iella-32.json`.

**First run**: the interface language is chosen before sign-in; after sign-in, four short pages with Iella explain the companion, a session, spaced review and how mistakes are used ([design/intro/SPEC.md](design/intro/SPEC.md)). They can be skipped in one tap, swiped, and shown again from settings.

**Navigation** has five sections on a phone and a computer alike: Today, Vocabulary, Resources (library, notes, and the knowledge map from level A2), Progress and Profile. A session is started from Today.

**Accessibility:** WCAG AA contrast in every theme, "correct / wrong" never by colour alone, respect for "reduce motion", fonts with full Cyrillic, Uzbek Latin (oʻ, gʻ) and IPA.

## Motivation without pressure

Everything is built on one unlock model and the same event log (docs/07).

- **Achievements** only for results: mastered topics, cured misconceptions, long-term memory, texts read. Up to six tiers (I–VI) with progress "N more to IV". Secret ones have a real, undisclosed condition. Unique ones go to the first in a team.
- **Profile cosmetics**: five slots: avatar, frame, animated background, title, effect. Rarity from common to legendary reflects how hard the condition is, never a drop chance. A "fitting room" shows any item and how to get it.
- **Tier frames** grow with level: Sprout → Meadow wreath → Hoarfrost → Twilight laurel → Amethyst wings → Solar crown, and never go down.
- **Cards**: one card per mastered topic; rarity = the topic's level; on the back, the rule, your example and the cured error.
- **Gifts**: postcards to friends for their milestones.
- **Day streak with freezes**: one missed day does not reset it.

**Deliberately absent:** in-app currency and shop, daily login rewards, XP levels and leaderboards, achievements for time spent, loot boxes and random drops, card trading.

## Social features and safety

- **Teams** by invite link or public code, shared goals instead of leaderboards; a team owner can be a mentor.
- **Clubs** (planned, stage 3): open groups from age 14 around meetings, such as a conversation club; a dated meeting with a topic and a host, no feed and no rankings. Later, calls inside refl: voice only, up to six people, each device records only its owner ([docs/05](docs/05-audio-player-speaking.md), «Созвоны»).
- **Friends** by code or from a team; real-time chat in teams and privately between mutual friends; a message can embed a task, word or note as a live card.
- **Telegram bot:** a reminder when reviews pile up, a daily summary, mentor notifications, Telegram login.
- **Profile** shows level, cosmetics, a showcase of achievements and cards, gifts. Statistics, streak, errors and notes are visible only to the learner and their mentor.
- **Children:** an adult creates the account and becomes the guardian; the profile is private by default; no private messages, chat only in the team chat; gifts only within the team and without text. Date of birth is not stored.
- **Login** by one-time email code or via Telegram; no passwords.
- **Deletion:** a learner's data is erased on request by a separate procedure with a separate database role.

## Privacy

refl collects little and explains every field ([docs/14](docs/14-privacy-license.md)). Personal data is any information that identifies a person: email, Telegram ID, display name, avatar, chat messages, and the learning log, since it belongs to an account. No date of birth, phone, passwords, location, contacts or advertising IDs; no third-party analytics, trackers or ads. Servers and backups are in Tashkent, Uzbekistan. A child's account is created by a guardian, who gives consent. Learners can export all their data as JSON and delete their account completely; deleted data leaves backups within 35 days.

## Architecture

```mermaid
flowchart LR
  subgraph content["content/ (Nickel)"]
    N[KCs, misconceptions,<br/>tasks, explanations]
  end
  CB["tools/content-build<br/>checks + bundle"]
  subgraph core["core/ — refl-core (Rust, no_std)"]
    A[answer checking<br/>patterns → DFA]
    M[learner model<br/>FSRS-6]
    P[placement<br/>and planner]
  end
  S["server/ — axum + sqlx"]
  DB[(PostgreSQL<br/>event log)]
  W["web/ — React PWA<br/>IndexedDB"]
  N --> CB --> DB
  CB -. uses .-> core
  S --> core
  W -- WASM --> core
  S <--> DB
  W <-- events, sync --> S
```

All learning logic lives in one Rust core. The server calls it natively, the PWA through WASM, so answer checking and the learner model work without internet and compute the same results. The exact module status, data flows, event limits and deferred gaps are in [docs/ARCHITECTURE_STATUS.md](docs/ARCHITECTURE_STATUS.md).

**Principles** (in full in [docs/01](docs/01-architecture.md)):

1. **The event log is the single source of truth.** Append-only; every event carries `schema_version`, old formats are read through upcasters. Mistakes are corrected with new events (`reclassified`), never by editing old ones. Model snapshots are only a speed-up and can be deleted and recomputed.
2. **The core is pure and deterministic.** No I/O, clocks or randomness (time comes as an argument; random choice only through the core's PRNG with a seed recorded in the event); float maths only via `libm`, only ordered structures in state. Native and WASM builds produce bit-for-bit identical state; a test compares hashes.
3. **Offline-first.** Events are created on the client with UUIDv7 and kept in IndexedDB until sync; sync is idempotent and conflict-free because the log only grows.
4. **The server writes derived events.** Milestones, achievements and unlocks are computed from the log by the core and recorded by the server with a unique key, so recomputation is idempotent. Offline, the client celebrates immediately from its own fold: the computation is the same.
5. **Content as code**, answer checking without external AI services.
6. **Extensibility through traits:** `ItemKind` (ladder step, quality rule and checking for an item kind; data is the `ItemBody` enum; rendering is a component in the client registry over generated TS types) and `LearnerModel`. Subject boundary: scale, domains, checker and item kinds belong to the subject, everything else is shared ([docs/10](docs/10-subjects.md)).
7. **Performance is built in at content build time:** graph closure, pattern automata, indexes, not at runtime.

A subject's methodology adapts through the subject's data (item kinds, input checker, misconception sources, fluency tasks), never through subject branches in the shared core ([docs/00](docs/00-philosophy.md), principle 11).
8. **A monolith on one server.** Microservices, message brokers and multiple servers are deliberately postponed; chat, notifications and team progress share one WebSocket.
9. **Decisions are auditable.** The planner records every decision with its candidates and reasons; near-equal options are chosen by a PRNG with a recorded seed, so the plan stays deterministic and can be evaluated after the fact ([docs/11](docs/11-quality.md)).

**Sync and versions** ([docs/13](docs/13-sync-versions.md)). One `/v1/sync` endpoint exchanges batches in both directions: the client uploads unsent events, the server returns events from other devices and derived events after the client's cursor (`server_seq`). The client corrects for a wrong device clock using the server time. Three versions are tracked separately: event schema, core (including the model and its parameters) and content. A device with an older core never drops or guesses at unknown events: it stores them, marks its state as incomplete and recomputes after updating; learning continues meanwhile. A device never activates a content bundle whose format or minimum core version it does not support, or whose hash does not match; it keeps the previous bundle and asks for an app update, and the server serves the newest bundle compatible with the client's core. For settings-like events (theme, companion, cosmetic slot, showcase, achievement visibility) the latest event_id per key wins. Updates are applied only between sessions; a new model version triggers a full recompute on the device in a Web Worker. The device keeps a snapshot plus recent events and fetches the full log from the server on demand. Ops: continuous WAL archiving (RPO ≤ 5 min), monthly automatic restore drills that compare recomputed model hashes, backward-compatible migrations, one-command rollback.

**Data in PostgreSQL** (migrations in `server/migrations`):

| What | How |
| --- | --- |
| event log | append-only, updates and deletes rejected by triggers; the application role can only append; each row gets a `server_seq` receipt number for the sync cursor, and inserts take a per-learner lock so a cursor never skips an event; events from a newer client are rejected, not stored; every integer in an event fits in 2⁵³ − 1 so the JavaScript client reads it exactly |
| model snapshots | fold speed-up, tied to model and weights version and to the **fold version** they were computed with: a hash of exactly what the fold reads from the bundle (requires graph, KC ranks and importance, misconception priors, subject parameters), without item projections. Another fold version means a full refold (on the device too); editing a text or adding a task keeps it |
| users, login, roles | learner, mentor, author, admin; child flag; login methods in a separate table |
| social graph and privacy | teams, friends, blocks, reports, public codes, `profile_visibility` |
| notifications | channels (Telegram, push, email), settings per (kind, channel) pair, outbox |
| content | tables by content version, idempotent bundle import |
| deletion | a separate role and procedure for erasing a learner's data |

**An applied migration never changes; a fix is a new migration.** sqlx stores each applied migration's checksum and refuses to start when the file changed (`VersionMismatch`), which is how an in-place edit of 0020 stopped refl.uz (0020 is restored, 0021 carries the change). `server/migrations.lock` holds `<file> <sha256>` for every migration file, append-only; the `migrations_match_the_lock` test fails on a changed or removed file and on a new migration that is not appended yet ([docs/13](docs/13-sync-versions.md), «Миграции»).

## Repository layout

| Path | Contents |
| --- | --- |
| `core/` | `refl-core`: domain types, events, normalisation, pattern language, DFA, unlock model, learner model v1 with FSRS-6, the prototype session builder with its plan validator, the SplitMix64 PRNG. `no_std` + `alloc`; the `std` feature is for tests and tools, `ts` for TS type generation |
| `server/` | `refl-server`: migrations, event writes, bundle import (including the projections of all published task versions), tests on a temporary PostgreSQL. HTTP from stage 1 |
| `tools/content-build/` | CLI for building and checking content; keeps `content/item-versions.lock` (`--locked` in CI); test fixtures for every check |
| `tools/book-import/` | Stage 1 importer: EPUB/text-layer PDF/TXT/Markdown to canonical `content/books/<slug>/source.md`, structural repair and optional OCR |
| `tools/book-build/` | deterministic graded-reader compiler, license checks, `content/book-versions.lock` and web book assets |
| `tools/sim/` | `refl-sim`: synthetic bundles and learner logs for the fold and planner tests; the native = WASM hash checks of the fold (`fold-hash`) and of planned sessions (`plan-hash`) with timings; the K5 cohort simulator (`cohort`): learners from a different model than ours, our sessions against the «only FSRS» baseline; frozen benchmark configurations in `bench/` (v1: the F2 run); measurements in `m1/` (`m1`: why the knowledge model lags) |
| `content/` | Nickel content: schema (`lib/`) and a sample "Articles" topic (`articles/`); `item-versions.lock`, the generated append-only projections of published task versions; `bench/`, frozen content builds for the simulator benchmarks |
| `web/` | the client; for now, TS types generated from Rust in `web/src/generated/core/` |
| `docs/` | specifications (in Russian), the single source of truth for decisions |
| `design/reference/` | artboards from the design canvas: the visual reference for the prototype |
| `.claude/skills/` | project skills for the coding agent, e.g. `refl-writing` for all texts |
| `flake.nix`, `justfile` | environment, build and CI |

## Stack

| Part | Choice |
| --- | --- |
| Core | Rust (version in `rust-toolchain.toml`), native and `wasm32-unknown-unknown`; `wasm32-wasip1` under wasmtime for the native = WASM check |
| Server | axum + tokio, sqlx, PostgreSQL |
| Client | TypeScript + React + Vite, PWA, IndexedDB; types from Rust (ts-rs) |
| Content | Nickel → `content-build` in Rust |
| Answer checking | in the core; typos are told apart from real words with the SCOWL word list (en\_US + en\_GB, size 60, from nixpkgs), shipped as a separate versioned file |
| Memory | FSRS-6 in the core; fsrs-rs only offline, for fitting weights |
| Audio | original scripts → Piper / Kokoro → Opus; Montreal Forced Aligner for word timings; served by nginx |
| Writing | Hunspell, local LanguageTool |
| Speaking | DSP in the core, whisper.cpp (whisper-rs), ONNX Runtime; the queue is a Postgres table |
| i18n | Fluent (uz / ru / en, correct plural forms) |
| Observability | tracing (`LOG_FORMAT=json` for machines), Prometheus `/metrics` on a separate address, Grafana dashboard; model quality metrics planned |
| Backups | pgBackRest: WAL every ≤ 5 minutes, a weekly full and a daily differential backup, a local repository plus an optional S3 repository encrypted with AES-256; restore from both is tested in VM tests ([nix/BACKUP.md](nix/BACKUP.md)) |
| Build and deploy | Nix flake (fenix + crane), NixOS module, systemd |

## Development

You need Nix with flakes enabled; everything else comes from the environment. With direnv the environment loads automatically (`.envrc`).

```sh
nix develop        # Rust, sqlx-cli, PostgreSQL, Nickel, Node, just, wasmtime
just dev           # PostgreSQL on :5433, refl-server on :3000, Vite on :5173
just               # fmt-check, clippy, tests, wasm32 core build, native = WASM fold hash, content-build
just --list        # individual recipes
just ci            # everything `just` runs, plus the web tests, the web build and `nix build .#refl-web`
```

`just dev` initializes and starts `.pgdata` on port 5433 with its socket in
`/tmp`, applies the server migrations, and runs the API and Vite together.
Create an optional, untracked `.env.local` to pass local integrations:

```sh
TELEGRAM_BOT_TOKEN=...          # optional Telegram bot for login and approvals
TELEGRAM_BOT_USERNAME=...       # bot username without @; enables the Login Widget
ADMIN_TELEGRAM_ID=...           # bootstrap admin Telegram id
ADMIN_TELEGRAM_CHAT_ID=...      # chat that receives approval requests; falls back to ADMIN_TELEGRAM_ID
ADMIN_EMAIL=...                 # bootstrap admin email
VITE_TELEGRAM_BOT_ID=...        # optional; `just dev` derives it from the token prefix
VITE_TELEGRAM_BOT_USERNAME=...  # optional; `just dev` copies TELEGRAM_BOT_USERNAME
```

A copy of the same keys is in [`.env.example`](.env.example). The bot must be
able to message the admin chat (send `/start` to it once). For browser login,
add the exact origin used to open the app to the bot domain in BotFather;
`trycloudflare.com` URLs change, so each tunnel host needs to be registered.
When Telegram returns a domain error, the sign-in form now names the origin
instead of failing silently.

`Ctrl+C` stops the API and Vite together; PostgreSQL keeps running for the
next `just dev`.

| Recipe | What it does |
| --- | --- |
| `just dev` | initialize `.pgdata` on :5433 and run the API plus Vite on :3000/:5173 |
| `just fmt` / `just fmt-check` | format / check formatting |
| `just lint` | clippy with `-D warnings` |
| `just test` | all tests, including the database (temporary PostgreSQL) and TS type freshness |
| `just wasm` | build the core for the browser |
| `just wasm-hash` | fold one generated log and plan three sessions on it natively and in wasm32 under wasmtime; the state and plan hashes must match |
| `just fold-speed` | time the fold of 100 000 generated events |
| `just plan-speed` | time `build_session` and `next_item`, native and in wasm32 |
| `just cohort` | build `content/` and run the K5 cohort on it (draft KCs as live): 200 learners × 30 days under our sessions, «only FSRS» and «only FSRS + our task choice»; session length by day and why sessions ended |
| `just bench-v1` | build and run the code of the tag `bench-v1` in a temporary git worktree (not the current tree) and diff the K5 benchmark v1 report (`tools/sim/bench/v1/`) against the recorded one; always identical unless the tag or the toolchain changed |
| `just p1 [seed]` | P1: our sessions and the «only FSRS» baseline on the frozen bundle `content/bench/v2/` (200 learners × 30 days): minutes and answers per session, end reasons, topics mastered, answers and days to mastery, false mastery, known topics per active hour; results in `tools/sim/bench/p1/` |
| `just p1b [seed]` | P1b: the p1 report plus the share of topics mastered on the day of their first answer, and per-learner tables in `target/` for paired comparisons (`p1b --paired A.tsv B.tsv`); results in `tools/sim/bench/p1b/` |
| `just p1c [seed]` | P1c: false mastery per topic on bundles v2 and v1, the sources of the model's estimate at mastery, the last mastery condition met, the learner's true skill then and a week later; results in `tools/sim/bench/p1c/` |
| `just m2` | model v1.1 against v1 on a fresh cohort (seed 2) into `tools/sim/m2/output-seed2.txt`; the seed-1 comparison is in the «v1 against v1.1» section of `just m1` (about 1.5 minutes each) |
| `just m1` | measurement M1: replay the v1 cohort through variants of the knowledge update and write `tools/sim/m1/output.txt` (about 1 minute) |
| `just review` | write the review queue, the hashes and the tasks as a learner sees them to `target/review/` |
| `just read` | read the topics waiting for review one by one and confirm them (y / n / s / q); pulls main first, commits and pushes `content/reviews.lock` at the end |
| `just drop-stale-reviews` | after a reviewed text was edited, remove its stale lines from `content/reviews.lock` (the topic goes back to draft until re-read) |
| `just missing` | what keeps each draft topic from going live, most valuable first |
| `just mark-reviewed --by NAME --lang ru (--all \| RECORD…)` | mark records (or a `review_group`) reviewed: computes the hash of their text and writes status, name and hash to `content/reviews.lock` (commit it) |
| `just content` | check `content/`, bundle into `target/bundle.json`; appends newly published task versions to `content/item-versions.lock` (commit it; CI runs with `--locked` and fails if the file is stale) |
| `just bindings` | regenerate TS types after core type changes (the result is committed) |

Server tests start a throwaway PostgreSQL cluster themselves (`initdb` in a temporary directory); no system database is needed.

### Running on a server (NixOS)

The flake exports `packages.refl-server`, `packages.refl-web` and `nixosModules.refl`; `nixosConfigurations.staging` is a build-only example, and `nixosConfigurations.refl` is the pilot host. The module runs PostgreSQL locally (peer authentication; the first migration creates the `refl_app` and `refl_erasure` roles), the server under systemd with the bundle imported before start, and nginx with ACME. Secrets (`SMTP_URL`, `TELEGRAM_BOT_TOKEN`, S3 keys, the backup passphrase) come only from runtime `environmentFile`s and never enter the Nix store.

| Option group | What it sets |
| --- | --- |
| `services.refl.{domain, bindAddr, registrationMode, bundle, environmentFile}` | the site, the API address, who may register, the content bundle, runtime secrets |
| `services.refl.{logFormat, metricsAddr}` | `json` logs; `/metrics` on its own address |
| `services.refl.backup.*` | pgBackRest: `repoPath`, `retentionFull`, `retentionDiff`, `environmentFile` |
| `services.refl.backup.s3.*` | repo2 on S3-compatible storage: `bucket`, `endpoint`, `port`, `region`, `path`, `uriStyle`, `caFile`; always encrypted (`aes-256-cbc`, passphrase `PGBACKREST_REPO2_CIPHER_PASS`) |
| `services.refl.monitoring.*` | Prometheus, node and PostgreSQL exporters, Grafana with the refl dashboard |

**The pilot host** (`nix/hosts/refl/`, runbook [nix/HOST.md](nix/HOST.md)) is one KVM VPS at Eskiz in Tashkent: 2 vCPU, 4 GB RAM, a 40 GB disk, legacy BIOS, a static address. Its OS is built from the stable `nixpkgs-host` input (nixos-26.11); the server, web client and content bundle still come from this flake. disko lays out the disk (GPT with a 1 MiB BIOS boot partition and one ext4 root, GRUB), and `nixos-anywhere` installs it from the operator's machine in one command, so the same command rebuilds the host from scratch. Only ports 22, 80 and 443 are open; SSH takes keys only; Grafana and `/metrics` listen on 127.0.0.1 and are reached through an SSH tunnel. Registration is closed: learners join by invite. Backups for the pilot are the local pgBackRest repository plus the provider's disk snapshots three times a week; S3 comes later. The check `host-refl` builds the host's system, so a module change that breaks it fails CI. Sign-in needs SMTP or the Telegram bot; `DEV_AUTH` must never be set on this host, because it returns the sign-in code to whoever asks.

**Pilot activity** (for the regularity criterion of [docs/11](docs/11-quality.md): success if at least 60% of learners study 3+ days a week after two months, failure below 30%). Every 5 minutes the server counts, from `answer` events of users with the `learner` role, and exports to `/metrics`: `refl_learners` (ever answered), `refl_learners_active{window="1d"|"7d"|"28d"}`, `refl_learners_regular` (answers on 3+ distinct days of the last 7) and `refl_answers{window="1d"|"7d"}`. A day is the answer's `client_ts` (when the learner studied, even offline) as a calendar day in Asia/Tashkent; an answer more than a day ahead of its `server_ts` is ignored as a wrong device clock. Only aggregate counts leave the database. The Grafana row "Pilot activity" shows them and the regular share, regular learners over all learners, with the 30% and 60% thresholds.

Sign-in codes go by email when `SMTP_URL` and `SMTP_FROM` are set (lettre over rustls; letters in uz / ru / en). Email addresses are never written to logs. Sign-in is limited per address and server-wide, and nginx limits the three sign-in endpoints per IP ([docs/13](docs/13-sync-versions.md), «Ограничения входа по коду»); the numbers are starting values for the pilot.

VM tests (`nix build .#checks.x86_64-linux.<name> --no-link -L`; each builds a NixOS VM, so run only the one you changed rather than the whole `nix flake check`):

| Check | What it proves |
| --- | --- |
| `nixos-refl` | the whole deployment boots: local PostgreSQL, the imported bundle, the server behind nginx and the static web client |
| `nixos-refl-restore` | a full backup to the local repository, `DROP DATABASE`, restore, the rows are back |
| `nixos-refl-s3` | the same through S3 (MinIO with a self-signed TLS certificate, verification on): the objects in the bucket do not contain the row's plain text, the repository reports `aes-256-cbc`, the database is restored from S3 alone |
| `nixos-refl-mail` | a sign-in code arrives by SMTP (mailpit) |

`nixos-refl-s3` takes MinIO from a pinned `nixos-26.05` input (`nixpkgs-minio`), because nixos-unstable dropped the package; production can use any S3-compatible store.

**How to add:**

- **a content topic**: Nickel files in `content/<topic>/`: KCs, misconceptions, explanations, tasks with patterns; `just content` shows the report and live / draft status. Once a task is live, changing its kind, topics, choices, diagnosed misconceptions, difficulty, expected time or family needs a new `version`, otherwise the build fails;
- **an item kind**: an `ItemBody` variant implementing `ItemKind` in the core (ladder step, quality rule, checking) and a rendering component in the client registry;
- **a subject**: a subject record in content (scale, domains, checker) and its item kinds; the model and planner do not change (docs/10);
- **an achievement**: content on an existing core predicate; a new achievement is awarded retroactively to everyone who earned it;
- **a visual theme**: a data package following the slot schema (docs/08), no code.

**Rules:**

- the spec changes before the code, with a rationale in the commit; decisions not in the spec are never made silently;
- this README is updated together with the spec, in English: everything built or planned is reflected here in the same change;
- small commits, one purpose each, in English;
- no temporary workarounds or hacks: if something doesn't fit the architecture, the architecture is fixed;
- any learner model change goes through simulator regression and a log-loss comparison;
- no secrets in commits;
- personal data: a new field is added to docs/14 before the code;
- every learner-facing text and this README follow the `refl-writing` skill ([`.claude/skills/refl-writing`](.claude/skills/refl-writing/SKILL.md)): example before rule, one idea per text, no AI-sounding filler, native uz / ru / en.

## Stages

Every stage has a measurable exit criterion. Value starts after stage 1, not at the end.

**Next milestone: ready for the pilot.** The pilot starts when four things are done, and nothing is added to this list without a reason: (1) the PWA works on a phone: mobile-first layout with three widths, starting with the sign-in screen; (2) A1 is complete: the missing A1 grammar topics and a vocabulary bank of several hundred words (now 445); (3) a level filter at entry tells learners above A1 that the course is for beginners for now; (4) the pilot host runs with email sign-in. After the pilot, the results are read against the criteria of [docs/11](docs/11-quality.md), and the criterion that fails decides the next step (learners drop out: companions, derived events, social layer; 30-day retention below 80%: the model and FSRS; A1 finished quickly: A2 content; too little data: no per-learner model yet). Mathematics does not come right after the pilot. Batches 4A and 4B (lexical layer, notes and bookmarks, offline library and reader, knowledge graph, Sendo) are built.

| Stage | Scope | Status |
| --- | --- | --- |
| 0. Foundation | monorepo, Nix flake, CI; domain types; content-build with checks; DB schema and event log | in progress: 0.1–0.3 done, unknown events and schema-1 additions done |
| 1. Learning core | item kinds, checking pipeline, learner model v1 + FSRS, lessons, offline PWA, sync, Telegram bot; grammar A1–A2 (~60 KCs) | in progress: learner model v1.8, the course session builder with pace by retention and level checks (`session-prototype-10`), 37 live A1 topics, the pilot server module done |
| 2. Placement and planner | adaptive placement, planner, knowledge map, "why this task", mentor, teams and friends, error notebook; up to B1 (~120 KCs) | — |
| 3. Vocabulary, reading, library | vocabulary model, FSRS for words, texts, personal dictionary, notes graph, achievements, cosmetics, cards | in progress: lexical cards and passive credit, personal words, notes/bookmarks, graded reader, library, graph and Sendo registry done; reviewed bank, server book delivery, achievements and cosmetics pending |
| 4. Listening | audio pipeline, player, dictation with error classification, shadowing | — |
| 5. Writing | free answers, LanguageTool, criteria checklists, mentor review | — |
| 6. IELTS | full timed mocks, band conversion, forecast with an interval; B2–C1 | — |
| 7. Speaking | intonation and rhythm via DSP, then pronunciation scoring | — |

Other subject tracks ([docs/10](docs/10-subjects.md)), after stage 2:

| Track | Scope | Status |
| --- | --- | --- |
| M1. Mathematics: foundations | expression module, generators, multi-step tasks, visual primitives; grades 1–6 | planned |
| M2. Mathematics: 7–9 | algebra, functions and graphs, geometry | planned |
| M3. Mathematics: 10–11 and beyond | radicals, trigonometry, logarithms, introductory calculus; university tracks later | planned |
| J1. Japanese: kana and N5 | Japanese checker, furigana, CJK font | when a native reviewer is available |

A proof builder for university level is on the far horizon and is not being designed yet.

## Specifications

In Russian; the index is in [docs/README.md](docs/README.md).

| File | Topic |
| --- | --- |
| [00-philosophy](docs/00-philosophy.md) | philosophy and goals: principles, direction, anti-goals, funding, maturity criteria |
| [01-architecture](docs/01-architecture.md) | architecture, foundation, stack, stages, social features, users and social graph |
| [02-layer1-content](docs/02-layer1-content.md) | KCs, graph, misconceptions, tasks, answer pattern language, explanations, lessons, events, versions, authoring tools |
| [03-layer2-learner-model](docs/03-layer2-learner-model.md) | learner model: knowledge, FSRS-6, fluency, misconceptions, breaks and returns, extended diagnostics, mastery, self-check |
| [04-placement-planner](docs/04-placement-planner.md) | placement, continuous level, session planner, return checks, "why this task" |
| [05-audio-player-speaking](docs/05-audio-player-speaking.md) | audio pipeline, player, dictation, speaking |
| [06-companions](docs/06-companions.md) | companions Iella and Sendo, chapters by milestone, privacy |
| [07-themes-achievements-frames](docs/07-themes-achievements-frames.md) | themes, achievements, cosmetics, cards, gifts, profile |
| [08-design](docs/08-design.md) | design code, themes as data packages, motion, first run |
| [09-stats](docs/09-stats.md) | statistics and where every number comes from |
| [10-subjects](docs/10-subjects.md) | core / subject boundary, Japanese, mathematics |
| [11-quality](docs/11-quality.md) | quality control: prediction, diagnosis, plan validator, audit items, decision log, simulator, pilot |
| [12-method](docs/12-method.md) | method: the reflection-to-reflex cycle |
| [13-sync-versions](docs/13-sync-versions.md) | sync protocol, versions, on-device storage, multiple devices, backups and deployment |
| [14-privacy-license](docs/14-privacy-license.md) | personal data, children and consent, licenses |
| [15-prototype](docs/15-prototype.md) | the end-to-end "Articles" prototype: scope, visual reference, "looks finished" bar, acceptance criteria |
| [16-vocabulary-library-notes-graph](docs/16-vocabulary-library-notes-graph.md) | Batch 4: vocabulary and personal words, A1–C1 library and books, knowledge graph, offline notes and bookmarks, Sendo, new events and delivery order |
| [17-grammar-map](docs/17-grammar-map.md) | Grammar map: 65 topics up to B1 in ten batches, prerequisites, what is hard for Uzbek and Russian speakers, a draft list for B2–C1 |
| [18-writing-topics](docs/18-writing-topics.md) | How to write a topic and its tasks: which reference books to check, what to take from them, what must be ours, the check for repeated phrases |
| [19-checking-tasks](docs/19-checking-tasks.md) | How another model checks the tasks: the steps, the whole prompt, how strict it is, a trial run with spoiled tasks |

## License

The code (everything except `content/`) is licensed under the [GNU Affero General Public License v3.0 only](LICENSE). If you run a modified version of refl as a network service, you must offer its source code to its users.

The learning content in `content/` (topics, tasks, patterns, misconceptions, explanations, media) is © the refl author, all rights reserved; see [content/LICENSE](content/LICENSE). The schema in `content/lib/` is part of the software and is under the AGPL.

Third-party data and models are listed with their licenses in [THIRD\_PARTY.md](THIRD_PARTY.md) before they are used; so far, the SCOWL word list.
