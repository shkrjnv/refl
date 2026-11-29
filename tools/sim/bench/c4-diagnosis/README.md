# Why C4 fails: where the model mispredicts (exploration)

**Exploratory, seed 21, 60 learners, 2000 answers, `validate quick`.** C4
asks the core to predict S4 answers better than a naive predictor (the
learner's own share of right answers on the KC so far, `(right + ½) /
(seen + 1)`). It has failed under hetero and actr since v4. The quick report
now breaks the core's and the naive Brier down by how many answers the
learner already had on the KC and by the days since the last one, and shows
the core's calibration by predicted p (`seed21-60.txt`).

## Findings

1. **The first answer on a new topic.** The core predicts about 0.67 for
   everyone; the real share right is 0.26 (actr), 0.33 (bkt), 0.35
   (wrong-graph), 0.62 (hetero). Brier on these answers: core 0.33–0.38
   against the naive 0.25. The prior of a new topic is the same for every
   learner; it ignores how this learner did on the first answers of earlier
   topics.
2. **Overconfidence at the top.** Predicted 0.9–1.0 comes true 0.83–0.88 of
   the time under every learner type, 0.8–0.9 comes true 0.79–0.84. The slip
   is one number for everyone (0.05); the simulated learners slip 3–18%.
3. **Too pessimistic after errors (hetero, actr).** Under actr every bin
   below 0.5 comes true 0.52–0.67 of the time; under hetero bins 0.1–0.6 are
   about 0.10 too low. The estimate falls fast after errors and recovers
   slowly (model measurement M1: about two logits behind), and actr learners
   keep partial old knowledge the prior does not see.
4. With many answers on a topic (31+) the core beats the naive predictor
   under hetero, bkt and wrong-graph and ties under actr: the problem is the
   start of a topic and the shared parameters, not the update itself.

## What it points to (all per learner, learned online from the learner's own answers)

- a **learner-level prior** for a new topic, pulled from the learner's first
  answers on earlier topics;
- a **personal slip**, from errors on topics the model holds as well known;
- **faster early updating**, so a few errors at the start of a topic do not
  hold the estimate down for long.

These are model changes (docs/03 first, then the core). Their values are
not fitted on synthetic learners (docs/11): the rules are written from
principles, checked here on a separate seed, and calibrated on pilot data.
