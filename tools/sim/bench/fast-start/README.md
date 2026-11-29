# Fast start: why the product is slow early under bkt and wrong-graph (exploration)

**Exploratory, seed 21, 100 learners, 2000 answers.** Nothing here is a
validation result or a claim; it locates a cause for a planner change that
will be pre-registered separately. `validate quick` runs only S0 (ideal
textbook) and S4 (product) with the extended report (`extended-v1`), plus two
diagnostics read at 400 answers: how the answers split between target topics
before and after they passed the course rule (3 right in a row), and, for
S4, the planner phase of the answers on already passed topics.

## Finding

In the first 400 answers the product spends about a third of its answers on
topics that already passed; the textbook almost none:

| learner | S0: before pass / after pass | S4: before pass / after pass | S4 after pass by phase |
|---|--:|--:|---|
| hetero | 379 / 11 | 237 / 145 | Interleaved 113, Final 26, Review 7 |
| bkt | 336 / 30 | 216 / 140 | Interleaved 112, Final 25, Review 4 |
| actr | 322 / 78 | 162 / 238 | Interleaved 157, Final 60, Review 20 |
| wrong-graph | 359 / 2 | 266 / 83 | Interleaved 67, Final 14, Review 3 |

(40-learner run, 600 answers, same seed; the phase split repeats in the
100-learner runs below.)

Reviews are a small part, so the review knobs change nothing
(`REVIEW_SHARE` 0.1 / 0.2, `TARGET_RECALL` 0.8, `READY_MIN` 0, `MAX_RUN`
6 / 99, `LEARN_MAX` 4 / 99: answers to 70% under bkt stay 660–700 against
the textbook's 320). The "Interleaved" answers on passed topics are the
**spare retrieval** of `docs/04` («Свободное время сессии»): once the
session's learning topics (at most two, rule 6) have closed their blocks,
the rest of the session gives one spaced retrieval to every started topic
not yet practised in it. The more topics started, the more of every session
goes there. `LEARN_MAX` has no effect because rule 6 only ever opens a
second topic.

Turning spare retrieval off (`REFL_VALIDATE_SPARE=0`) confirms it and shows
the price:

| learner | answers to 70%: S0 | S4 | S4 spare off | R30: S0 | S4 | S4 spare off |
|---|--:|--:|--:|--:|--:|--:|
| hetero | 620 | 140 | 934 | 0.747 | 0.856 | 0.626 |
| bkt | 320 | 680 | 400 | 0.392 | 0.416 | 0.373 |
| actr | 560 | 480 | 781 | 0.837 | 0.843 | 0.682 |
| wrong-graph | 940 | 1480 | 860 | 0.369 | 0.392 | 0.377 |

Without spare retrieval the product is fast under bkt and wrong-graph, but
sessions end early (1300–1650 answers instead of 1980) and retention falls
sharply under hetero and actr: spaced retrieval is where much of the
product's lasting gain comes from. So the fix is not to drop it but to
**open the next course topic before spare retrieval**, and to keep spare
retrieval for what it is good at. That is a change to the session rules
(docs/04 first), to be pre-registered as v7 on a new seed.

Files: `seed21-<variant>.txt`; variants are environment overrides of
`validate` (`REFL_VALIDATE_REVIEW_SHARE`, `_TARGET_RECALL`, `_READY_MIN`,
`_SPARE`, `_MAX_RUN`, `_LEARN_MAX`).
