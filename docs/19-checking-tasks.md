# Проверка заданий моделью

Dec 26, 2026 · @Hara

Задания пишет один ИИ (Claude), проверяет другой (Gemini), объяснения и спорные места читает Hara. Проверяющий ничего не правит и ничего не отмечает вычитанным: он пишет отчёт. Исправляет автор, отметку `by: Gemini` ставит он же и только для групп, где не осталось замечаний. Почему два разных ИИ: автор своих ошибок не видит, а у другой модели они другие.

## Порядок

1. **Пробный запуск.** Дать проверяющему `tools/content-check/control.md`: часть заданий там испорчена нарочно, сколько и какие, он не знает. Ответы и порог лежат не в репозитории, а в проекте. Не прошёл — его отчётам верить нельзя: менять модель или запрос.
2. **Работа.** По три темы за один запуск, каждый раз в новой сессии: на длинном списке внимание падает у любой модели.
3. **Отчёты** — в `review/gemini/<группа>.md`, ветка `review/gemini`, PR в `main`.
4. **Разбор.** Автор отвечает на каждое замечание: исправил или почему нет. Спорное — Hara.
5. **Выборка.** Из групп без единого замечания Hara читает каждую десятую целиком. Нашёл ошибку — проверка этой партии повторяется.

## Запрос

Копировать целиком, поменять только список тем.

```text
You check English exercises for refl, a course for Uzbek and Russian speakers
aged 8 to 20 and older. Another AI wrote them. Assume that some are wrong and
look for those. You are the last check before a learner sees them.

TOPICS: <three ids, e.g. en.gram.comparison.comparative, ...>

Prepare
  just review            # writes target/review/
  ls refs/*.txt          # text of the grammar books; not in git
Read docs/18-writing-topics.md, then for every topic all of:
  target/review/topics/en/<id>.md
  target/review/topics/ru/<id>.md
  target/review/topics/uz/<id>.md
If TOPICS names a word batch (words:b1-3), read target/review/words/b1-3.md
instead and check every card: is the definition true and easier than the word,
do the ru and uz glosses fit this meaning, do both examples use it, would a
person say the collocations?
Skip task groups that say [reviewed by ...].

For every task, in this order
 1. Cover the answer. Solve the task yourself from the stimulus alone and write
    down every answer a careful native speaker could give.
 2. Compare with "Answer" and the accepted answers. Is the key right? Is one of
    your answers right but not accepted?
 3. Put every wrong option and every wrong pattern into the sentence. Is it
    really wrong there? Think of a context where it is right.
 4. Does the situation itself lead to the answer, or must the learner guess?
 5. Read Why and Hint in en, ru and uz. Is each true for THIS sentence? Does the
    hint give the answer away? Do the three languages say the same?
 6. Is the mistake named for a wrong option the one a learner makes there?
 7. Would a person say this sentence? Is it fit for a child of eight?

Books decide, not memory
  A form is wrong only if Murphy, Azar and Swan all treat it as wrong. Before
  you call a form right or wrong against the key, find it:
  grep -n in refs/murphy-english-grammar-in-use.txt, refs/azar-basic-english-grammar.txt,
  refs/azar-fundamentals.txt, refs/swan-practical-english-usage.txt
  The files are scans or extracted text and have typos in them. Give the file and
  the line, and at most ten words of the book. If you did not find it, say so.

Verdicts
  BLOCK  the key is wrong; a right answer is counted as wrong; a wrong option is
         in fact possible; Why or an explanation says something false; not fit
         for a child.
  FIX    nobody would say the sentence; the situation does not lead to the
         answer; the hint gives it away; ru or uz is unnatural or differs from en.
  ASK    you are not sure. Say what decides it.
Be strict with BLOCK: one real doubt about the key is enough to write at least
ASK. Do not soften and do not praise.

Do not report: taste, "could be more interesting", another good wording, British
or American choice, a form the task accepts already, the known limit with the
apostrophe at the end of a word (boys = boys').
A topic without findings is a normal result. Do not invent findings.

Write one file per task group, review/gemini/<group>.md:

  # <group>
  model: <your name and version>, date
  checked: <number of tasks you solved> of <number in the group>
  | task | verdict | what is wrong | proof (file:line or your reasoning) | proposal |

  ## My answers
  <task id>: <what you wrote in step 1>

"My answers" is required for every task: it shows that you solved it.
Order: BLOCK, ASK, FIX.

Do not edit content/, docs/ or reviews.lock. Do not run mark-reviewed. Do not
commit refs/. Commit only review/gemini/ to the branch review/gemini.
Finish with one line per group: BLOCK n, ASK n, FIX n.
```

## Почему так строго

Плохое задание хуже отсутствующего. Если правильный ответ засчитан как ошибка, ученик теряет верное знание, а модель ученика записывает заблуждение, которого нет. Поэтому сомнение в ключе всегда замечание. А вот вкусовщина запрещена отдельно: от сотни советов «можно интереснее» настоящая ошибка теряется.

## Чего эта проверка не даёт

- Не доказывает, что задания учат. Это видно только по ответам учеников.
- Узбекский у обеих моделей слабее русского: замечания по нему решает Hara.
- Две модели могут ошибаться одинаково. Для этого выборка в шаге 5.
