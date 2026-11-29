# Independent audit of the A1 content, 2026-11-29

Three reviewers that did not write the content read every topic file
(`just review` → `target/review/topics/{en,ru,uz}/`) with `prompt.md` and wrote
`findings-{0,1,2}.jsonl`: 101 findings.

Applied by `apply.py` (already run; kept as the record):

- accepted: ambiguous tasks (a second correct option or answer), wrong or
  unnatural English, rules stated wrongly in explanations and micro-explanations,
  mistake texts that describe another error (new mistake
  `en.mis.continuous.simple-for-now`), hints that gave the answer, Russian and
  Uzbek grammar and terms;
- false positives, because the reviewers could not see the accepted answers:
  bare uncountable nouns (`[(some|the)] homework` already accepts them) and full
  forms like *do not live*. Bank gap tasks now compare with
  `contractions = "equivalent"`, so *don't* and *do not* are the same answer;
- not done: moving the article tasks between topics (a structure change, not
  an error).

Edited texts lost their review (`just drop-stale-reviews`); `just read` shows
those topics again.
