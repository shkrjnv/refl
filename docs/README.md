# Спецификации

Единственный источник правды по решениям проекта. Меняется только коммитами. Документы Claude Docs по ссылкам ниже — архив исходных версий, их не обновляем.

| Файл | Содержание | Архив |
| --- | --- | --- |
| 00-philosophy.md | философия и цели: принципы, направление, чего не будет, деньги, критерии зрелости | — |
| 01-architecture.md | архитектура, фундамент, стек, этапы 0–7, социальные функции | https://claude.ai/artifact/1UZoBKdntCipZqjTeHsEzf |
| 02-layer1-content.md | слой 1: KC, заблуждения, задания, проверка ответов, лог, версии | https://claude.ai/artifact/734jmwdycVPn7Cv28YxxDc |
| 03-layer2-learner-model.md | слой 2: модель ученика (знание, FSRS, беглость, заблуждения) | https://claude.ai/artifact/Csr1PjWxgzMQ5ek5jSfVvK |
| 04-placement-planner.md | слои 3–4: placement и планировщик сессий | https://claude.ai/artifact/3ywA1fow5Bb84ypCEkWa6d |
| 05-audio-player-speaking.md | аудио, плеер, speaking | https://claude.ai/artifact/9JyYVNfL2x49NaGTMqrHcX |
| 06-companions.md | компаньоны: система, вехи и эпизоды, Iella, Sendo, приватность | — |
| 07-themes-achievements-frames.md | темы, ачивки со ступенями, косметика профиля, рамки, карточки, подарки, профиль, модель разблокировок | — |
| 08-design.md | дизайн-код: токены, «Живая Студия», экраны, как добавлять темы, шрифты, чего не делать, первый вход | — |
| 09-stats.md | статистика: итог, «Расширенно», откуда каждое число | — |
| 10-subjects.md | граница ядра и предмета; японский; математика: выражения, ошибочные правила, генераторы, многошаговые решения | — |
| 11-quality.md | контроль качества: прогноз, диагноз, валидатор плана, проверочные задания, лог решений, симулятор с эталонами, ментор | — |
| 12-method.md | методика refl: цикл от рефлексии к рефлексу, затухание разбора, вариация, опровержение, самообъяснение, беглость | — |
| 13-sync-versions.md | протокол синхронизации, время устройства, токены, несовпадение версий схемы / ядра / контента, неизвестные события, хранение на устройстве, несколько устройств, бэкапы и выкатка | — |
| 14-privacy-license.md | персональные данные: что храним, зачем и сколько; дети и согласие; лицензии кода (AGPL-3.0) и контента (все права защищены) | — |
| 15-prototype.md | сквозной прототип «Артикли»: объём, визуальный эталон (`design/reference/`), планка «выглядит завершённым», первый вход с Iella, критерии приёмки; заморозка спеки этапов 0–1 | — |
| 16-vocabulary-library-notes-graph.md | Batch 4: lexical layer and personal words, library and books A1–C1, knowledge map, offline notes and bookmarks, Sendo, new events and rollout order | — |
| 17-grammar-map.md | карта грамматики: 66 тем до B1 в десяти партиях, пререквизиты, трудности для uz и ru, черновой список B2–C1 | — |
| [ARCHITECTURE_STATUS.md](ARCHITECTURE_STATUS.md) | implementation map: system data flows, schema-2 event set, module status across core/wasm/server/tools/content/web, quality gates and deferred gaps | — |

**README.md в корне — на английском** (публичное лицо репозитория); спецификации в `docs/` — на русском. **README дополняется вместе со спекой:** всё, что появляется в `docs/` как сделанное или запланированное, в том же изменении отражается в README.

Эталонный урок (интерактивное демо, HTML-артефакт, не выгружен): https://claude.ai/artifact/6bo7kdn9bvhSEEe7wGcqqp

Диаграммы исходных документов в выгрузку не попали; на их месте метки `[embedded content: …]`.
