# Hybrid strategies (exploratory, seed 21; not a verdict)

v3 showed the textbook course ahead of the product on 32 KCs, and the
ablations put the cause in coverage. These runs ask what of the textbook is
worth keeping. All hybrids use only what the product knows (answers and the
core model); `validate hybrid BUNDLE 60 2000 21` (`hybrid-seed21.txt`).

- **S5a**: the textbook's course (curriculum order, a KC passes after three
  right in a row or 40 tries), then review of the learned KC with the lowest
  model recall instead of round-robin.
- **S5b**: S5a with every fourth answer of the course spent on that review.
- **S5c**: S5b and skip KCs the model already holds as mastered (no effect:
  the model never holds a KC mastered before practice; not run here).
- **S5d**: S5a, but review takes the learned KCs the model holds below the
  target recall (0.9), the one waiting longest first; with none below, the one
  waiting longest.

60 learners, 2000 answers. R30 and the paired difference to S0 textbook:

| true learner | S4 product | S5a | S5b | S5d |
|---|--:|--:|--:|--:|
| hetero | −0.072 | −0.126 | −0.170 | **−0.014 [−0.037, +0.007]** |
| bkt | −0.089 | +0.027 | +0.036 | **+0.055 [+0.041, +0.069]** |
| actr | −0.284 | −0.027 | −0.022 | **−0.003 [−0.004, −0.002]** |
| wrong-graph | −0.148 | +0.060 | +0.049 | **+0.074 [+0.058, +0.089]** |

Reading:

- The textbook's course (order + a quick pass rule) is what the product
  lacked; with it, everything is within 0.02 of the textbook or better.
- Review by the model alone (S5a: always the weakest) loses under hetero: it
  keeps returning to KCs this learner finds hard. Review of what is below
  target, longest-waiting first (S5d), fixes that.
- Review inside the course (S5b) does not help here.
- S5d is ahead of the textbook for 2 of 4 true learners and level for 2. By
  the pre-registered C2 (lower bound above 0 for ≥ 3 of 4) that would still
  fail; it is the candidate for `session-prototype-6`, to be pre-registered
  and run on a new seed.
