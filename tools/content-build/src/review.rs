//! `report --review`: the review queue and the tasks as a learner sees them
//! (`docs/02-layer1-content.md`, «Вычитка и показ», «Инструменты автора»).
//!
//! The queue lists every written text that is still draft, by language, as
//! `path:line — what it is`. A text exported from Nickel has no source
//! position, so the line is the nearest one: the first line of the file that
//! holds the longest run of words the text shares with the source. For a
//! text built from a template, that run is the literal part around the
//! substituted words.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Write as _;
use std::path::{Path, PathBuf};

use refl_core::content::{ExplanationTarget, LangReviews, Review, text_hash};
use refl_core::ids::{InstructionId, KcId, LexemeId, MisconceptionId};
use refl_core::item::{Item, ItemStatus, KcRole};
use refl_core::value::{Lang, Localized};

use crate::load::{Content, Sourced};

const LANGS: [Lang; 3] = [Lang::Uz, Lang::Ru, Lang::En];

fn name(lang: Lang) -> &'static str {
    match lang {
        Lang::Uz => "uz",
        Lang::Ru => "ru",
        Lang::En => "en",
    }
}

#[derive(Debug)]
pub struct ReviewFiles {
    /// `queue.txt`.
    pub queue: String,
    /// `tasks.md`.
    pub tasks: String,
    /// `hashes.txt`.
    pub hashes: String,
    /// `topics/<lang>/<kc>.md`, `topics/<lang>/README.md` and
    /// `words/<file>.md`.
    pub topics: Vec<(PathBuf, String)>,
}

/// The sources of the content files, read once.
struct Sources<'a> {
    root: &'a Path,
    files: BTreeMap<PathBuf, String>,
}

impl<'a> Sources<'a> {
    fn new(root: &'a Path) -> Self {
        Self {
            root,
            files: BTreeMap::new(),
        }
    }

    fn text(&mut self, file: &Path) -> &str {
        let root = self.root;
        self.files
            .entry(file.to_path_buf())
            .or_insert_with(|| std::fs::read_to_string(root.join(file)).unwrap_or_default())
    }

    /// Where an entry is: the file as the author opens it, and the line.
    fn place(&mut self, file: &Path, needles: &[&str]) -> (String, usize) {
        let line = locate(self.text(file), needles);
        (self.root.join(file).display().to_string(), line)
    }
}

/// The 1-based line of `source` nearest to the first needle that has a
/// match: the longest run (at least two words, 12 characters) of the needle's
/// words that appears on one line. Line 1 if nothing matches.
fn locate(source: &str, needles: &[&str]) -> usize {
    for needle in needles {
        let words: Vec<&str> = needle.split_whitespace().collect();
        for n in (2..=words.len().min(10)).rev() {
            for window in words.windows(n) {
                let run = window.join(" ");
                if run.chars().count() < 12 {
                    continue;
                }
                if let Some(i) = source.lines().position(|l| l.contains(&run)) {
                    return i + 1;
                }
            }
        }
    }
    1
}

/// The text cut to a short quotation for the queue.
fn quote(text: &str) -> String {
    let flat = text.replace('\n', " ");
    let mut short: String = flat.chars().take(60).collect();
    if flat.chars().count() > 60 {
        short.push('…');
    }
    format!("“{short}”")
}

/// One line of the queue. The key — record id and field — is what names the
/// text; the place is only a hint, because matching a text to a line can hit
/// a duplicate.
type Queue = BTreeMap<Lang, Vec<(String, String, usize, String)>>;

fn push_entry(queue: &mut Queue, lang: Lang, key: String, place: (String, usize), what: String) {
    queue
        .entry(lang)
        .or_default()
        .push((key, place.0, place.1, what));
}

/// Whether the item has any `why` or `hint` text in `lang`.
fn has_task_text(item: &Item, lang: Lang) -> bool {
    item.body
        .slots()
        .iter()
        .any(|s| s.why.get(lang).is_some() || s.hint.as_ref().and_then(|h| h.get(lang)).is_some())
}

fn reviewed(reviews: &LangReviews, lang: Lang) -> bool {
    reviews.is_shown(lang)
}

/// Both files. Call it only on content that passed the build checks: the
/// queue holds what is left for a person.
///
/// # Panics
/// Never: writing to a `String` does not fail.
#[allow(clippy::too_many_lines)] // one record kind after another
pub fn review_files(
    root: &Path,
    content: &Content,
    sentences: &BTreeMap<LexemeId, Vec<String>>,
) -> ReviewFiles {
    let mut sources = Sources::new(root);
    let mut queue = Queue::new();

    for e in &content.explanations {
        let x = &e.value;
        if x.review.is_shown() {
            continue;
        }
        let place = sources.place(&e.file, &[&x.body]);
        let depth = format!("{:?}", x.depth).to_lowercase();
        let what = format!("explanation ({depth}): {}", quote(&x.body));
        push_entry(&mut queue, x.lang, format!("{}#body", x.id), place, what);
        if let Some(contrast) = &x.l1_contrast {
            let place = sources.place(&e.file, &[contrast]);
            let what = format!("explanation: L1 contrast {}", quote(contrast));
            let key = format!("{}#l1_contrast", x.id);
            push_entry(&mut queue, x.lang, key, place, what);
        }
    }
    for e in &content.instructions {
        for lang in LANGS {
            if let Some(text) = e
                .value
                .text
                .get(lang)
                .filter(|_| !reviewed(&e.value.review, lang))
            {
                let place = sources.place(&e.file, &[text]);
                let what = format!("instruction: {}", quote(text));
                let key = format!("{}#text", e.value.id);
                push_entry(&mut queue, lang, key, place, what);
            }
        }
    }
    for e in &content.kcs {
        for lang in LANGS {
            if let Some(text) = e
                .value
                .title
                .get(lang)
                .filter(|_| !reviewed(&e.value.review, lang))
            {
                let place = sources.place(&e.file, &[text]);
                let what = format!("KC title {}", quote(text));
                let key = format!("{}#title", e.value.id);
                push_entry(&mut queue, lang, key, place, what);
            }
        }
    }
    for e in &content.misconceptions {
        for lang in LANGS {
            if let Some(text) = e
                .value
                .title
                .get(lang)
                .filter(|_| !reviewed(&e.value.review, lang))
            {
                let place = sources.place(&e.file, &[text]);
                let what = format!("misconception title {}", quote(text));
                let key = format!("{}#title", e.value.id);
                push_entry(&mut queue, lang, key, place, what);
            }
        }
    }
    for e in &content.items {
        let item = &e.value;
        for lang in LANGS {
            if reviewed(&item.review, lang) || !has_task_text(item, lang) {
                continue;
            }
            let slot = &item.body.slots()[0];
            let why = slot.why.get(lang).unwrap_or_default();
            let hint = slot
                .hint
                .as_ref()
                .and_then(|h| h.get(lang))
                .unwrap_or_default();
            let place = sources.place(&e.file, &[why, hint]);
            let what = format!("task v{}: why and hint {}", item.version.0, quote(why));
            let key = format!("{}#why,hint", item.id);
            push_entry(&mut queue, lang, key, place, what);
        }
    }

    for e in &content.lexemes {
        for sense in &e.value.senses {
            for lang in LANGS {
                let text = sense.covered_text(lang)[0];
                if text.is_empty() || reviewed(&sense.review, lang) {
                    continue;
                }
                let place = sources.place(&e.file, &[text]);
                let what = format!("word {}: {}", e.value.lemma, quote(text));
                push_entry(&mut queue, lang, format!("{}#word", sense.id), place, what);
            }
        }
    }

    let mut out = String::new();
    for lang in LANGS {
        let _ = writeln!(out, "== {}", name(lang));
        let mut entries = queue.remove(&lang).unwrap_or_default();
        entries.sort();
        entries.dedup();
        for (key, file, line, what) in &entries {
            let _ = writeln!(out, "{key} — {what} (≈ {file}:{line})");
        }
        let _ = writeln!(out, "({} to review)\n", entries.len());
    }
    ReviewFiles {
        queue: out,
        tasks: tasks_file(content),
        hashes: hashes_file(content),
        topics: topic_files(content)
            .into_iter()
            .chain(word_files(content, sentences))
            .collect(),
    }
}

/// A text a review record covers, with the hash of exactly that text and the
/// review records that must carry the hash.
#[derive(Debug)]
pub struct Covered<'a> {
    /// `explanation:<id>`, `instruction:<id>`, `kc:<id>`, `misconception:<id>`,
    /// `item:<id>`, `sense:<id>`, or `group:<name>` for a shared task review.
    pub key: String,
    pub lang: Lang,
    pub file: PathBuf,
    pub hash: String,
    /// Every record whose `reviewed` status claims this text.
    pub reviews: Vec<&'a Review>,
}

/// Every review-covered text of the content, hashed in the fixed order of
/// `docs/02-layer1-content.md`, «Вычитка и показ». Records without text in
/// a language are left out.
#[allow(clippy::too_many_lines)] // one record kind after another
pub fn covered(content: &Content) -> Vec<Covered<'_>> {
    fn push<'a>(
        out: &mut Vec<Covered<'a>>,
        key: String,
        lang: Lang,
        file: &Path,
        parts: &[&str],
        reviews: Vec<&'a Review>,
    ) {
        if parts.iter().all(|p| p.is_empty()) {
            return;
        }
        out.push(Covered {
            key,
            lang,
            file: file.to_path_buf(),
            hash: text_hash(parts),
            reviews,
        });
    }
    let mut out = Vec::new();
    for e in &content.explanations {
        let x = &e.value;
        push(
            &mut out,
            format!("explanation:{}", x.id),
            x.lang,
            &e.file,
            &x.covered_text(),
            vec![&x.review],
        );
    }
    for lang in LANGS {
        for e in &content.instructions {
            let reviews = e.value.review.get(lang).into_iter().collect();
            push(
                &mut out,
                format!("instruction:{}", e.value.id),
                lang,
                &e.file,
                &e.value.covered_text(lang),
                reviews,
            );
        }
        for e in &content.kcs {
            let reviews = e.value.review.get(lang).into_iter().collect();
            push(
                &mut out,
                format!("kc:{}", e.value.id),
                lang,
                &e.file,
                &e.value.covered_text(lang),
                reviews,
            );
        }
        for e in &content.misconceptions {
            let reviews = e.value.review.get(lang).into_iter().collect();
            push(
                &mut out,
                format!("misconception:{}", e.value.id),
                lang,
                &e.file,
                &e.value.covered_text(lang),
                reviews,
            );
        }
        for e in &content.lexemes {
            for sense in &e.value.senses {
                let reviews = sense.review.get(lang).into_iter().collect();
                push(
                    &mut out,
                    format!("sense:{}", sense.id),
                    lang,
                    &e.file,
                    &sense.covered_text(lang),
                    reviews,
                );
            }
        }
        // Items: alone, or together with the others of their group, in id order.
        let mut groups: BTreeMap<String, Vec<&Sourced<Item>>> = BTreeMap::new();
        for e in &content.items {
            let key = e
                .value
                .review_group
                .as_ref()
                .map_or_else(|| format!("item:{}", e.value.id), |g| format!("group:{g}"));
            groups.entry(key).or_default().push(e);
        }
        for (key, mut members) in groups {
            members.sort_by(|a, b| a.value.id.cmp(&b.value.id));
            let parts: Vec<&str> = members
                .iter()
                .flat_map(|m| m.value.covered_text(lang))
                .collect();
            let reviews = members
                .iter()
                .filter_map(|m| m.value.review.get(lang))
                .collect();
            push(&mut out, key, lang, &members[0].file, &parts, reviews);
        }
    }
    out
}

/// `hashes.txt`: the hash to set in a record when a person marks its text
/// reviewed — `key`, language, hash.
fn hashes_file(content: &Content) -> String {
    let mut out = String::from(
        "# record\tlang\thash: set `status = \"reviewed\"`, `by` and this `hash` in the record's review\n",
    );
    for c in covered(content) {
        let _ = writeln!(out, "{}\t{}\t{}", c.key, name(c.lang), c.hash);
    }
    out
}

fn localized(text: &Localized, lang: Lang) -> &str {
    text.get(lang).unwrap_or("—")
}

/// Every task, in id order, as a learner sees it in each language, with the
/// review status of its `why` and `hint` next to the language.
fn tasks_file(content: &Content) -> String {
    let mut items: Vec<&Item> = content.items.iter().map(|i| &i.value).collect();
    items.sort_by(|a, b| a.id.cmp(&b.id));
    let mut out = String::from(
        "# Tasks as a learner sees them\n\n\
         One block per task and language. The options are in authoring order, \
         the answer first (the app shuffles them). `[draft]` or `[reviewed by …]` \
         is the review of the `why` and `hint` in that language.\n",
    );
    for item in items {
        let _ = writeln!(
            out,
            "\n## {} v{} · {} · difficulty {} · {}",
            item.id,
            item.version.0,
            format!("{:?}", item.body.tag()).to_lowercase(),
            item.difficulty.get(),
            format!("{:?}", item.status).to_lowercase()
        );
        let _ = writeln!(out, "\nStimulus: {}", item.body.stimulus().text);
        for lang in LANGS {
            let _ = writeln!(
                out,
                "\n### {} [{}]",
                name(lang),
                status_label(item.review.get(lang))
            );
            write_task(&mut out, content, item, lang);
        }
    }
    out
}

/// `draft` or `reviewed by <name>`.
fn status_label(review: Option<&Review>) -> String {
    match review {
        Some(r) if r.is_shown() => format!("reviewed by {}", r.by.as_deref().unwrap_or("")),
        _ => "draft".to_owned(),
    }
}

/// The instruction, options, answer, `why` and `hint` of a task in `lang`.
fn write_task(out: &mut String, content: &Content, item: &Item, lang: Lang) {
    let instruction = content
        .instructions
        .iter()
        .find(|i| i.value.id == item.instruction)
        .map_or("—", |i| localized(&i.value.text, lang));
    let _ = writeln!(out, "\nInstruction: {instruction}");
    for (n, slot) in item.body.slots().iter().enumerate() {
        if item.body.slots().len() > 1 {
            let _ = writeln!(out, "\nGap {}:", n + 1);
        }
        if !slot.options.is_empty() {
            let options: Vec<&str> = std::iter::once(slot.answer.as_str())
                .chain(slot.options.iter().map(|o| o.text.as_str()))
                .collect();
            let _ = writeln!(out, "- Options: {}", options.join(" · "));
        }
        let _ = writeln!(out, "- Answer: {}", slot.answer);
        let _ = writeln!(out, "- Why: {}", localized(&slot.why, lang));
        if let Some(hint) = &slot.hint {
            let _ = writeln!(out, "- Hint: {}", localized(hint, lang));
        }
    }
}

/// One topic in one language: everything a learner sees of a KC, and the
/// review records that cover it (`topic:<kc>` in `mark-reviewed`).
#[derive(Debug)]
pub struct Topic {
    pub kc: KcId,
    pub lang: Lang,
    /// Record keys, in reading order, that have text in the language.
    pub keys: Vec<String>,
    /// `topics/<lang>/<kc>.md`.
    pub text: String,
    /// Every record is reviewed in the language.
    pub done: bool,
}

/// The topic of `kc` in `lang`: the KC title and explanations, the
/// instructions of its live tasks, the misconceptions those tasks diagnose
/// with their titles and explanations, and the review groups of the tasks
/// (whole: a group is reviewed as one text). The same records the live
/// conditions read (`status.rs`), so marking a topic marks what it needs.
#[must_use]
#[allow(clippy::too_many_lines)] // one section after another, in reading order
pub fn topic(content: &Content, kc: &KcId, lang: Lang) -> Topic {
    let covered: BTreeMap<String, Covered<'_>> = covered(content)
        .into_iter()
        .filter(|c| c.lang == lang)
        .map(|c| (c.key.clone(), c))
        .collect();
    let mut keys: Vec<String> = Vec::new();
    let mut text = String::new();
    let add = |keys: &mut Vec<String>, key: String| {
        if covered.contains_key(&key) && !keys.contains(&key) {
            keys.push(key);
        }
    };
    let entry = content.kcs.iter().map(|k| &k.value).find(|k| &k.id == kc);
    let title = entry
        .and_then(|k| k.title.get(lang))
        .unwrap_or("(no title)");
    let _ = writeln!(text, "# {title}\n\n`{kc}` · {}", name(lang));
    let _ = writeln!(
        text,
        "\nRead everything below. If it is right, confirm the whole topic:\n\n    \
         just mark-reviewed --by <your name> --lang {} topic:{kc}\n\n\
         If something is wrong, do not mark it: send the task id and what to change.",
        name(lang)
    );
    if let Some(k) = entry {
        let _ = writeln!(
            text,
            "\n## Title [{}]\n\n{title}",
            status_label(k.review.get(lang))
        );
        add(&mut keys, format!("kc:{kc}"));
    }
    let explanations = |target: &ExplanationTarget| {
        let mut found: Vec<_> = content
            .explanations
            .iter()
            .map(|e| &e.value)
            .filter(|e| &e.target == target && e.lang == lang)
            .collect();
        found.sort_by_key(|e| (e.depth, e.id.clone()));
        found
    };
    let write_explanation =
        |text: &mut String, x: &refl_core::content::Explanation, level: &str| {
            let depth = format!("{:?}", x.depth).to_lowercase();
            let _ = writeln!(
                text,
                "\n{level} Explanation ({depth}) [{}]\n\n{}",
                status_label(Some(&x.review)),
                x.body
            );
            if let Some(c) = &x.l1_contrast {
                let _ = writeln!(text, "\nNative-language contrast: {c}");
            }
            for e in &x.examples {
                let _ = writeln!(text, "- {}", e.text);
            }
        };
    for x in explanations(&ExplanationTarget::Kc(kc.clone())) {
        write_explanation(&mut text, x, "##");
        add(&mut keys, format!("explanation:{}", x.id));
    }
    let primary = |item: &Item| {
        item.body.slots().iter().any(|s| {
            s.kcs
                .iter()
                .any(|k| &k.kc == kc && k.role == KcRole::Primary)
        })
    };
    let mut items: Vec<&Item> = content
        .items
        .iter()
        .map(|i| &i.value)
        .filter(|i| i.status == ItemStatus::Live && primary(i))
        .collect();
    items.sort_by(|a, b| a.id.cmp(&b.id));
    let instructions: BTreeSet<&InstructionId> = items.iter().map(|i| &i.instruction).collect();
    if !instructions.is_empty() {
        let _ = writeln!(text, "\n## Instructions");
        for id in instructions {
            if let Some(ins) = content
                .instructions
                .iter()
                .map(|i| &i.value)
                .find(|i| &i.id == id)
            {
                let _ = writeln!(
                    text,
                    "- [{}] {}",
                    status_label(ins.review.get(lang)),
                    localized(&ins.text, lang)
                );
                add(&mut keys, format!("instruction:{id}"));
            }
        }
    }
    let diagnosed: BTreeSet<&MisconceptionId> = items
        .iter()
        .flat_map(|i| i.body.slots())
        .filter(|s| {
            s.kcs
                .iter()
                .any(|k| &k.kc == kc && k.role == KcRole::Primary)
        })
        .flat_map(|s| {
            s.options
                .iter()
                .filter_map(|o| o.misconception.as_ref())
                .chain(s.expected_wrong.iter().map(|w| &w.misconception))
        })
        .collect();
    if !diagnosed.is_empty() {
        let _ = writeln!(text, "\n## Mistakes the tasks recognise");
        for m in diagnosed {
            let mis = content
                .misconceptions
                .iter()
                .map(|x| &x.value)
                .find(|x| &x.id == m);
            let title = mis.and_then(|x| x.title.get(lang)).unwrap_or("(no title)");
            let status = status_label(mis.and_then(|x| x.review.get(lang)));
            let _ = writeln!(text, "\n### {title} [{status}]\n\n`{m}`");
            add(&mut keys, format!("misconception:{m}"));
            for x in explanations(&ExplanationTarget::Misconception(m.clone())) {
                write_explanation(&mut text, x, "####");
                add(&mut keys, format!("explanation:{}", x.id));
            }
        }
    }
    // Tasks by review group; a group is one text, so all its tasks are shown.
    let mut groups: BTreeMap<String, Vec<&Item>> = BTreeMap::new();
    for item in &items {
        let key = item
            .review_group
            .as_ref()
            .map_or_else(|| format!("item:{}", item.id), |g| format!("group:{g}"));
        if groups.contains_key(&key) {
            continue;
        }
        let members: Vec<&Item> = match &item.review_group {
            Some(g) => {
                let mut m: Vec<&Item> = content
                    .items
                    .iter()
                    .map(|i| &i.value)
                    .filter(|i| i.review_group.as_ref() == Some(g))
                    .collect();
                m.sort_by(|a, b| a.id.cmp(&b.id));
                m
            }
            None => vec![*item],
        };
        groups.insert(key, members);
    }
    if !groups.is_empty() {
        let _ = writeln!(text, "\n## Tasks");
    }
    for (key, members) in &groups {
        let _ = writeln!(text, "\n### {key} · {} task(s)", members.len());
        for item in members {
            let _ = writeln!(
                text,
                "\n#### {} · {} · difficulty {} [{}]\n\nStimulus: {}",
                item.id,
                format!("{:?}", item.body.tag()).to_lowercase(),
                item.difficulty.get(),
                status_label(item.review.get(lang)),
                item.body.stimulus().text
            );
            write_task(&mut text, content, item, lang);
        }
        add(&mut keys, key.clone());
    }
    let done = keys.iter().all(|k| {
        covered
            .get(k)
            .is_some_and(|c| !c.reviews.is_empty() && c.reviews.iter().all(|r| r.is_shown()))
    });
    Topic {
        kc: kc.clone(),
        lang,
        keys,
        text,
        done,
    }
}

/// `words/<file>.md`: the words of one file of `lexemes/`, all languages
/// together, with the commands that confirm them.
#[must_use]
pub fn word_files(
    content: &Content,
    sentences: &BTreeMap<LexemeId, Vec<String>>,
) -> Vec<(PathBuf, String)> {
    let mut files: BTreeMap<String, String> = BTreeMap::new();
    for e in &content.lexemes {
        let stem = e
            .file
            .file_stem()
            .map_or_else(String::new, |s| s.to_string_lossy().into_owned());
        let text = files.entry(stem.clone()).or_insert_with(|| {
            let mut head = format!(
                "# Words: {stem}\n\nRead every word, then confirm each language you have read:\n\n"
            );
            for lang in ["en", "ru", "uz"] {
                let _ = writeln!(
                    head,
                    "    just mark-reviewed --by <your name> --lang {lang} words:{stem}"
                );
            }
            head
        });
        let w = &e.value;
        for sense in &w.senses {
            let _ = writeln!(
                text,
                "\n## {} ({}) [{}] {}US /{}/\n\n`{}`\n",
                w.lemma,
                format!("{:?}", w.pos).to_lowercase(),
                status_label(sense.review.get(Lang::En)),
                if sense.ipa_uk.is_empty() {
                    String::new()
                } else {
                    format!("/{}/, ", sense.ipa_uk)
                },
                sense.ipa_us,
                sense.id
            );
            if !w.forms.is_empty() {
                let _ = writeln!(text, "- Forms: {}", w.forms.join(", "));
            }
            let _ = writeln!(text, "- Definition: {}", sense.definition_en);
            for (lang, gloss) in [(Lang::Ru, &sense.gloss_ru), (Lang::Uz, &sense.gloss_uz)] {
                let label = status_label(sense.review.get(lang));
                let _ = writeln!(text, "- {} [{label}]: {gloss}", name(lang));
            }
            for x in &sense.examples {
                let _ = writeln!(text, "- Example: {}", x.text);
            }
            let _ = writeln!(text, "- Phrases: {}", sense.collocations.join("; "));
            if let Some(more) = sentences.get(&sense.id) {
                let _ = writeln!(text, "- From the tasks: {}", more.join(" · "));
            }
        }
    }
    files
        .into_iter()
        .map(|(stem, text)| (PathBuf::from(format!("words/{stem}.md")), text))
        .collect()
}

/// Every topic (KCs that are not observed-only) in every language, and an
/// index per language: `topics/<lang>/README.md`.
#[must_use]
pub fn topic_files(content: &Content) -> Vec<(PathBuf, String)> {
    let mut files = Vec::new();
    let kcs: BTreeSet<&KcId> = content
        .kcs
        .iter()
        .filter(|k| !k.value.observed_only)
        .map(|k| &k.value.id)
        .collect();
    for lang in LANGS {
        let mut index = format!(
            "# Topics to read ({})\n\nOne file per topic. Read it, then confirm it with the command at its top.\n\n",
            name(lang)
        );
        for kc in &kcs {
            let t = topic(content, kc, lang);
            let mark = if t.done { "x" } else { " " };
            let _ = writeln!(index, "- [{mark}] [{kc}]({kc}.md)");
            files.push((
                PathBuf::from(format!("topics/{}/{kc}.md", name(lang))),
                t.text,
            ));
        }
        files.push((
            PathBuf::from(format!("topics/{}/README.md", name(lang))),
            index,
        ));
    }
    files
}
