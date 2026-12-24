# Spare retrieval by predicted recall (exploration)

**Exploratory, seed 21, 40 learners, 2000 answers, `content/bench/v4`.** It
picks the variant that `validation-v11` tests on a new seed; nothing here is
a result.

Why: in the first 400 answers S4 spends 80–160 on topics that already passed,
nearly all as spare retrieval (`../fast-start`). It goes to every started
topic in every session, whatever the model predicts for it.

1. **Slips and guesses in the pace.** The pace compared the share of correct
   answers with r\* = 0.9, a target for recall. `pace_true_recall` takes the
   learner's slip and the slots' guessing out. Alone it changes almost
   nothing (`p_true`), with the bar at 0.8 a little (`p_true8`).
2. **Only topics about to fade get spare retrieval before the next topic**
   (`spare_recall`, `s93`…`s98`), for every learner. Fast under bkt and
   wrong-graph, but under hetero a fifth of the learners never reach 70%:
   those whose memory only grows through spaced practice.
3. **Both** (`c_<spare_recall>_<pace_recall>`): the second rule, only for a
   learner whose measured recall of passed topics is at least `pace_recall`.

R30 / answers to 70% (share of learners who got there):

| variant | hetero | bkt | actr | wrong-graph |
|---|--:|--:|--:|--:|
| S0 ideal textbook | 0.747 / 660 (79%) | 0.404 / 380 (95%) | 0.849 / 520 (100%) | 0.343 / 1040 (75%) |
| current rules | 0.861 / 180 (100%) | 0.414 / 560 (92%) | 0.855 / 440 (100%) | 0.359 / 1400 (78%) |
| 2, at 0.95 | 0.763 / 280 (79%) | 0.427 / 420 (95%) | 0.851 / 460 (100%) | 0.362 / 860 (82%) |
| 3, 0.95 and 0.5 | 0.820 / 300 (100%) | 0.415 / 420 (92%) | 0.856 / 380 (100%) | 0.370 / 1080 (75%) |
| 3, 0.95 and 0.6 | 0.835 / 300 (100%) | 0.411 / 420 (98%) | 0.856 / 420 (100%) | 0.366 / 1000 (82%) |
| **3, 0.95 and 0.7** | 0.851 / 260 (100%) | 0.420 / 480 (92%) | 0.856 / 420 (100%) | 0.367 / 1060 (80%) |
| 3, 0.95 and 0.8 | 0.857 / 260 (100%) | 0.422 / 540 (88%) | 0.855 / 420 (100%) | 0.357 / 1140 (65%) |

Taken to validation: 0.95 and 0.7, the lowest bar that keeps R30 under
hetero within 0.01.
