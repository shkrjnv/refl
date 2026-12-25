# Level after the placement, and topics below it

**The rules and the decision below were written and committed before the run.**

Two things are measured on learners who come with knowledge: each of the four
true learners of [`../validation`](../validation/README.md) has 10, 50, 80 or
100% of the topics learned long ago, takes the placement, then studies with
the real planner.

1. **Placement.** The start level used to be added up from the mastery of
   each topic. Ten answers cannot prove thirty topics, so anyone with a
   single wrong answer got a level near 0, and only 10 out of 10 gave A2. Now
   the level is one number read from all ten answers (docs/04, «Этап 1»).
2. **Level checks** (`session-prototype-10`, `level_checks`). A topic at least
   half a level below the start level counts as known until an answer on it is
   wrong. It gets one production task instead of a lesson.

Exploration was on seed 1. New seed: 13. 100 learners per cell, 300 answers,
`content/bench/v4/bundle.json`, the same learners and placement with the
checks off and on:

    level content/bench/v4/bundle.json 100 300 13

## Decision, fixed now

The checks are on by default only if all hold:

1. For learners who knew 80 or 100% before the start, lessons on topics they
   already know fall by at least a quarter under every true learner.
2. In no cell do learners meet fewer unknown topics in the first 100 answers.
3. R30 over the unknown topics is lower by no more than 0.02 in any cell, and
   over all topics by no more than 0.01.
4. Of the learners who knew 10%, at most one in ten starts at 1.5 or higher.

A miss of any one keeps the checks off. The placement stays either way: the
old one is an error, not an alternative.

What this cannot show: real people. And the bank is almost all A1, so a
strong learner soon runs out of new topics here whatever the planner does.
