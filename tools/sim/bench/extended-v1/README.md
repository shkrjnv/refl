# Extended measurement v1: an ordinary course, long retention, answers to a level

**Descriptive, not a validation run.** The pre-registered criteria C1–C4 and
their verdicts stay in `validation-v6/`. This adds measurements to the same
setup (planner `session-prototype-6`, model `knowledge-v1.5`, bundle
`content/bench/v4/bundle.json`, the v6 true learners, 500 learners, 2000
answers at 20 a day, seed 6) to answer three questions v6 does not. The
design below was written before the full run; a 12-learner smoke run on
seed 77 only checked that the code works.

## What is added

**S0b, an ordinary fixed-pace course** (`Strategy::Course`). S0 is an ideal
textbook: it does not move on until three answers in a row are right, and
after the course it reviews every topic in turn. Ordinary courses move at a
fixed pace. S0b: the 2000 answers are split evenly over the units; a unit is
one topic in the course order, and after every 4 topics a review unit cycles
through those 4 (`COURSE_REVIEW_EVERY = 4`, like the "Review" pages of common
coursebooks). 32 topics + 8 review units = 40 units of 50 answers. A unit's
tasks repeat if it has fewer. No mastery check, no review after the last
unit. Same content and order as S0 and S4.

**Retention long after the study**: R90 and R180, the mean true recall over
the learner's target topics 90 and 180 days after the study ends, without
any study in between.

**Answers to a level**: the number of answers until the mean true recall
over the targets, read at the end of each study day, first reaches 0.5 and
0.7. The report shows the median over learners (learners who never reach it
count as more than 2000) and the share who reached it. This measures speed,
which a fixed number of answers hides.

## Reading fixed in advance

- S4 − S0b is the answer to "how much better than an ordinary course"; S4 −
  S0 stays the answer to "how much better than an ideal one".
- R90 / R180 after the study ends are expected to shrink every difference,
  because nothing is studied in that time; they show how long the gain lasts,
  not a gain from long study.
- No new criterion is defined here and nothing is tuned on these numbers.

Run: `validate extended content/bench/v4/bundle.json 500 2000 6`
(about 45 minutes on 2 cores). Report: `report-seed6.txt`.

---

## Results, seed 6 (`report-seed6.txt`)

R30 and answers to a level (median; share of learners who reached it):

| learner | S0 ideal | S0b ordinary | S1 Leitner | S4 product | S4 − S0b, R30 [95% CI] |
|---|--:|--:|--:|--:|--:|
| hetero | 0.744 | 0.485 | 0.714 | 0.853 | +0.368 [+0.354, +0.382] |
| bkt | 0.400 | 0.240 | 0.226 | 0.419 | +0.179 [+0.173, +0.185] |
| actr | 0.825 | 0.294 | 0.419 | 0.832 | +0.537 [+0.529, +0.545] |
| wrong-graph | 0.383 | 0.215 | 0.164 | 0.392 | +0.177 [+0.170, +0.184] |

| learner | to 70%: S0 ideal | S0b ordinary | S4 product |
|---|--:|--:|--:|
| hetero | 600 (80%) | 560 (60%) | **140 (100%)** |
| bkt | **320 (94%)** | > 2000 (13%) | 720 (92%) |
| actr | 560 (100%) | > 2000 (13%) | **480 (100%)** |
| wrong-graph | **1040 (76%)** | > 2000 (2%) | 1480 (71%) |

- **Against an ordinary course the product is far ahead under every learner:**
  +0.18 to +0.54 in R30. The ordinary course fails most bkt, actr and
  wrong-graph learners: under a fixed pace a topic that was not learned in
  its unit stays unlearned.
- **Speed splits by learner.** Under hetero the product reaches 70% in 140
  answers against 600 for the ideal textbook (about 4× faster); under actr
  480 against 560. Under bkt and wrong-graph it is about **twice as slow**
  as the ideal textbook (720 vs 320, 1480 vs 1040). This is the early-stage
  weakness v6 showed after 400 answers, now measured directly: the fixed
  review share and prerequisite routing cost speed where learners have no
  native-language misconceptions or the graph is wrong.
- **Long after the study** the differences against the ideal textbook
  vanish (R180: within ±0.01), as expected with no study in between; against
  the ordinary course they shrink but stay positive (+0.02 to +0.47).
- The ordinary course is a model of one common design, not of a particular
  coursebook; its share of review (8 of 40 units) is a choice written above.
