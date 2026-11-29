# Why S4 loses: ablations (exploratory)

These runs come after the pre-registered result in `README.md` and are
labelled exploratory. They localise the cause; they do not reopen the
verdict. Seed 21, 300 learners, otherwise the same protocol.
Reproduce: `validate ablate content/bench/v3/bundle.json 300 400 21`.

Each ablation changes one thing in S4 and keeps the rest:

- **fill idle**: when the planner has nothing to give, review the KC the core
  model thinks is weakest. Uses only what the product knows.
- **oracle review**: a KC the learner had truly learned (true recall ≥ 0.9)
  is reviewed the moment its true recall falls below 0.85. Uses the
  hidden truth, so it shows what *perfect review timing* would be worth.
- **fair share**: a target KC with under half of an even share of answers
  gets the next one. Uses only answer counts.

## R30 minus S1 Leitner, mean [95% CI] (`ablate-seed21.txt`)

| change to S4 | hetero | bkt | actr | wrong-graph |
|---|--:|--:|--:|--:|
| none (S4) | +0.025 [−0.019, +0.069] | −0.007 [−0.014, −0.000] | −0.056 [−0.061, −0.051] | −0.028 [−0.044, −0.013] |
| fill idle | +0.032 | −0.005 | −0.027 | −0.025 |
| oracle review | +0.026 | +0.004 | −0.045 | −0.016 |
| **fair share** | **+0.089** [+0.041, +0.135] | −0.008 | **+0.011** [+0.005, +0.015] | **+0.014** [+0.001, +0.027] |
| all three | +0.093 | +0.012 | +0.040 | +0.025 |

## What this localises

1. **The main cause is how S4 spreads its answers across KCs, not how well
   the model predicts.** Fair share alone turns ACT-R and wrong-graph from
   clear losses into small wins, and doubles the hetero lead. Perfect review
   timing (oracle) barely helps (+0.01 at most). So S4 is not failing
   because it reviews at the wrong moment.
2. **Ending early costs a little.** Fill idle recovers about half of the
   ACT-R gap. S4 stops when nothing is due; under these learners, extra
   spaced retrieval would still have paid.
3. **A looser mastery rule makes it worse, not better.** With the model's
   mastery threshold lowered (θ* 1.5 → 1.0, confidence 0.8 → 0.6), S4 drops
   on ACT-R from −0.057 to −0.086 / −0.101 (seed 21, 150 learners). The
   model then declares mastery sooner, and S4 practises those KCs even less.

The day-by-day trace (`trace-actr-s4-learner0-seed21.txt`) shows the
mechanism. A session works on one or two KCs in depth. `a-an-sound` gets no
answers until day 8, because it waits for `first-mention`. A KC the model
calls mastered (`countability` from day 12) gets no answers for the
remaining 8 days, because the model's R stays above 0.9. The true recall
there is still high on day 20, but the uneven spread is what costs the
30-day number.

## Caveat

With 5 KCs and 400 answers, "practise everything evenly" is close to the
best possible policy, and that flatters fair share. With a large graph,
an even spread is impossible and the choice of topics matters. The fix to
try is therefore not "spread evenly". It is to spend spare budget on spaced
retrieval of learned KCs, weakest first, and to keep a newly opened KC in
rotation until it settles. Both are checked on a new seed with criteria
fixed in advance.
