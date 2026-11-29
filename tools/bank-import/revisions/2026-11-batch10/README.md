# Batch 10: five A1 gap topics

`batch10-as-received.json` is the generated batch as it came. The committed
source `../../../../content/a1-core/bank/source/batch10.json` is it after two passes:

1. `fix10.py`: my review (Claude). Gap marker `***` → `___`; exact misconception
   labels (`s-after-doesnt`, `s-after-does`, `do-does-person`, `be.wrong-person`,
   `dont-doesnt-person`); three unnatural sentences; and the whose misconception
   `separated-from-noun` removed, because it taught «Whose is this bag?» as
   wrong, and that is correct English (whose without a noun, PEU).
2. `fix10b.py`: findings of an independent reviewer that wrote none of this
   (`audit10.json`, 22 errors, 7 minor, all applied). The main ones: a bare
   «Yes.» / «No.» is a correct reply, so it can't be a distractor (the
   bare-yes-no misconception goes); the wrong-auxiliary rule said Are → are
   (Are you…? — Yes, I am); hints that named the answer; distractors nobody
   writes («My brother there is…» → «At my older brother there is…», the
   ru/uz transfer of у меня есть / menda bor); a two-word answer under a
   one-word instruction.

Review (`just read`) is still the author's: nothing here is marked reviewed.
