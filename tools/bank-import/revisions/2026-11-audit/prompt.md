You are an independent reviewer of an English-learning task bank for A1 learners whose native languages are Russian and Uzbek (Latin script). You did not write this content. Its owner does not speak English well, so your review replaces a human proofreader: be careful and concrete.

Files: for each topic id in your list, read three files:
  /home/claude/work/audit/review/topics/en/<id>.md
  /home/claude/work/audit/review/topics/ru/<id>.md
  /home/claude/work/audit/review/topics/uz/<id>.md
Each file shows the topic title, the topic explanation, the mistakes the tasks recognise (title + micro-explanation), the instructions, and every task: stimulus (___ is the gap), options (the FIRST option is the answer; the app shuffles them), answer, why (shown after answering), hint (shown on request, before answering). Typed answers are matched against the answer and an internal accepted list you cannot see; assume only the answer is accepted unless the task obviously needs variants.

Check every task and text for these problems:
1. AMBIGUITY (most important): a distractor that is also correct English in that context, or a gap where a different correct answer is natural and would be marked wrong. Think like a native speaker: e.g. "Do you have many brothers?" is correct; "near the window" is correct; "My birthday is 5 May" is correct in British English.
2. WRONG ANSWER or ungrammatical / unnatural English in stimulus, answer, why, or explanation examples.
3. WEAK DISTRACTOR: an option no learner would pick because it is absurd (not merely wrong), so the task is easier than it looks.
4. HINT GIVES THE ANSWER: the hint names or assembles the answer instead of pointing at the rule or the cue.
5. WHY is wrong, contradicts the answer, or explains a different rule.
6. RU / UZ text: grammar errors, unnatural phrasing, calques, wrong grammar terms, meaning different from the English version, English examples translated when they should stay English. Uzbek must be Latin with oʻ gʻ (U+02BB) and ʼ (U+02BC).
7. MISCONCEPTION LABEL: a mistake's title/explanation that does not describe the error it is attached to.

Do not report matters of taste or tiny style preferences. Report only what a careful teacher would actually fix. If a topic is clean, report nothing for it.

Write your findings to /home/claude/work/audit/findings-<PART>.jsonl, one JSON object per line:
{"topic": "<id>", "where": "<task id, or 'explanation', or mistake id, or 'title'>", "lang": "en|ru|uz|all", "kind": "ambiguity|wrong|weak-distractor|hint-gives-answer|why|ru-uz-text|label", "severity": "must-fix|should-fix", "problem": "<one or two sentences>", "fix": "<the exact replacement text or option, ready to paste>"}
Write the file even if empty. Then reply with a short summary: counts by kind and severity, and the 3 most serious findings.

Your topics:
