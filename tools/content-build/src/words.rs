//! The word queue (docs/16, «Каталог слов»): which words of the catalogue
//! `data/words.tsv` the bank still lacks, in the order they are worth
//! writing, and which tasks use words above their own level.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Write as _;

use refl_core::content::LexemePos;
use refl_core::item::{ItemStatus, KcRole};
use refl_core::value::Lang;

use crate::load::Content;

const MAX_RANK: u32 = 100_000;
const LEVELS: [&str; 6] = ["A1", "A2", "B1", "B2", "C1", "C2"];

/// One line of the catalogue.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Entry {
    pub word: String,
    pub pos: String,
    pub level: String,
    /// Absent for a phrase: the frequency list has single words.
    pub rank: Option<u32>,
    pub ipa_us: String,
    pub forms: Vec<String>,
}

/// Reads `data/words.tsv`.
///
/// # Errors
/// A line without the six columns, or a rank that is not a number.
pub fn parse_catalogue(text: &str) -> Result<Vec<Entry>, String> {
    let mut out = Vec::new();
    let lines = text.lines().enumerate();
    for (i, line) in lines.filter(|(_, l)| !l.starts_with('#')).skip(1) {
        let fields: Vec<&str> = line.split('\t').collect();
        let [word, pos, level, rank, ipa, forms] = fields[..] else {
            return Err(format!("line {}: expected 6 columns", i + 1));
        };
        let rank = match rank {
            "" => None,
            n => Some(
                n.parse()
                    .map_err(|_| format!("line {}: rank `{n}` is not a number", i + 1))?,
            ),
        };
        out.push(Entry {
            word: word.to_owned(),
            pos: pos.to_owned(),
            level: level.to_owned(),
            rank,
            ipa_us: ipa.to_owned(),
            forms: forms
                .split(',')
                .filter(|f| !f.is_empty())
                .map(str::to_owned)
                .collect(),
        });
    }
    Ok(out)
}

fn is_content_word(e: &Entry) -> bool {
    const GRAMMAR: [&str; 21] = [
        "am", "are", "be", "can", "could", "did", "do", "does", "had", "has", "have", "is", "may",
        "might", "must", "ought", "shall", "should", "was", "will", "would",
    ];
    matches!(e.pos.as_str(), "noun" | "verb" | "adj" | "adv")
        && !(e.pos == "verb" && GRAMMAR.contains(&e.word.as_str()))
}

/// Position on the CEFR scale; anything below A1 counts as A1.
pub(crate) fn level_rank(level: &str) -> usize {
    LEVELS.iter().position(|l| *l == level).unwrap_or(0)
}

pub(crate) fn pos_name(pos: LexemePos) -> String {
    serde_json::to_value(pos)
        .ok()
        .and_then(|v| v.as_str().map(str::to_owned))
        .unwrap_or_default()
}

/// The report on the bank against the catalogue.
#[derive(Debug)]
pub struct WordReport<'a> {
    pub summary: String,
    /// Words the bank lacks: by level, then the number of tasks that use
    /// them, then frequency.
    pub queue: Vec<(&'a Entry, usize)>,
}

/// What the tasks say about the words of the catalogue.
#[derive(Debug, Default)]
struct TaskWords<'a> {
    tasks: usize,
    /// Catalogue index → tasks that use the word.
    used: BTreeMap<usize, usize>,
    /// Word → its level and the tasks below that level.
    above: BTreeMap<String, (&'a str, Vec<&'a str>)>,
    unknown: BTreeMap<String, usize>,
}

fn scan_tasks<'a>(content: &'a Content, catalogue: &'a [Entry]) -> TaskWords<'a> {
    let mut by_form: BTreeMap<String, BTreeSet<usize>> = BTreeMap::new();
    for (i, e) in catalogue.iter().enumerate() {
        for form in std::iter::once(&e.word).chain(&e.forms) {
            by_form.entry(form.to_lowercase()).or_default().insert(i);
        }
    }
    let kc_level: BTreeMap<_, _> = content
        .kcs
        .iter()
        .map(|e| (&e.value.id, level_rank(e.value.level.as_str())))
        .collect();

    let mut out = TaskWords::default();
    for entry in &content.items {
        let item = &entry.value;
        if item.status == ItemStatus::Retired {
            continue;
        }
        out.tasks += 1;
        let level = item
            .body
            .slots()
            .iter()
            .flat_map(|s| &s.kcs)
            .filter(|k| k.role == KcRole::Primary)
            .filter_map(|k| kc_level.get(&k.kc))
            .max()
            .copied();
        let words: BTreeSet<String> = std::iter::once(item.body.stimulus().text.as_str())
            .chain(item.body.slots().iter().map(|s| s.answer.as_str()))
            .flat_map(crate::words)
            .map(|w| {
                // `teacher's`, `parents'`: the possessive is grammar.
                let w = w.replace('\u{2019}', "'");
                let bare = w.strip_suffix("'s").or_else(|| w.strip_suffix('\''));
                match bare {
                    Some(bare) if !by_form.contains_key(&w) => bare.to_owned(),
                    _ => w,
                }
            })
            .collect();
        for word in words {
            let Some(entries) = by_form.get(&word) else {
                *out.unknown.entry(word).or_default() += 1;
                continue;
            };
            for &i in entries {
                *out.used.entry(i).or_default() += 1;
            }
            // The task does not say which part of speech it means: the
            // easiest one counts.
            let easiest = entries
                .iter()
                .map(|&i| catalogue[i].level.as_str())
                .min_by_key(|l| level_rank(l))
                .unwrap_or_default();
            if level.is_some_and(|l| level_rank(easiest) > l) {
                out.above
                    .entry(word)
                    .or_insert((easiest, Vec::new()))
                    .1
                    .push(item.id.as_str());
            }
        }
    }
    out
}

/// Compares the bank and the tasks of `content` with `catalogue`.
#[must_use]
pub fn word_report<'a>(content: &Content, catalogue: &'a [Entry]) -> WordReport<'a> {
    let tasks = scan_tasks(content, catalogue);
    let bank: BTreeMap<(String, String), bool> = content
        .lexemes
        .iter()
        .map(|e| {
            let shown = e.value.senses.iter().any(|s| s.review.is_shown(Lang::En));
            ((e.value.lemma.to_lowercase(), pos_name(e.value.pos)), shown)
        })
        .collect();
    let in_bank = |e: &Entry| bank.get(&(e.word.to_lowercase(), e.pos.clone()));

    let mut queue: Vec<(&Entry, usize)> = catalogue
        .iter()
        .enumerate()
        .filter(|(_, e)| in_bank(e).is_none())
        .map(|(i, e)| (e, tasks.used.get(&i).copied().unwrap_or(0)))
        .collect();
    queue.sort_by(|(a, m), (b, n)| {
        level_rank(&a.level)
            .cmp(&level_rank(&b.level))
            .then(n.cmp(m))
            .then(a.rank.unwrap_or(u32::MAX).cmp(&b.rank.unwrap_or(u32::MAX)))
            .then(a.word.cmp(&b.word))
            .then(a.pos.cmp(&b.pos))
    });

    let mut out = String::from(
        "level  catalogue  for cards  in bank  reviewed  used in tasks, not in bank\n",
    );
    for level in LEVELS {
        let of_level = |e: &Entry| e.level == level;
        let total = catalogue.iter().filter(|e| of_level(e)).count();
        if total == 0 {
            continue;
        }
        let written = catalogue
            .iter()
            .filter(|e| of_level(e))
            .filter_map(in_bank)
            .collect::<Vec<_>>();
        let _ = writeln!(
            out,
            "{level:<5}  {total:>9}  {:>9}  {:>7}  {:>8}  {:>27}",
            catalogue
                .iter()
                .filter(|e| of_level(e) && is_content_word(e))
                .count(),
            written.len(),
            written.iter().filter(|shown| ***shown).count(),
            queue
                .iter()
                .filter(|(e, n)| of_level(e) && is_content_word(e) && *n > 0)
                .count(),
        );
    }

    let mismatched = mismatches(content, catalogue);
    if !mismatched.is_empty() {
        let _ = writeln!(out, "\nBank words that differ from the catalogue:");
        for line in mismatched {
            let _ = writeln!(out, "  {line}");
        }
    }

    out.push_str(&task_lines(tasks));
    WordReport {
        summary: out,
        queue,
    }
}

/// Words of the bank that the catalogue lacks or gives another level.
fn mismatches(content: &Content, catalogue: &[Entry]) -> Vec<String> {
    content
        .lexemes
        .iter()
        .filter_map(|e| {
            let l = &e.value;
            let pos = pos_name(l.pos);
            let found = catalogue
                .iter()
                .find(|c| c.word.eq_ignore_ascii_case(&l.lemma) && c.pos == pos);
            match found {
                None => Some(format!("{} ({pos}): not in the catalogue", l.lemma)),
                Some(c) if c.level != l.level.as_str() => Some(format!(
                    "{} ({pos}): {} in the bank, {} in the catalogue",
                    l.lemma,
                    l.level.as_str(),
                    c.level
                )),
                Some(_) => None,
            }
        })
        .collect()
}

/// Task words above their task's level, and those the catalogue lacks.
fn task_lines(tasks: TaskWords<'_>) -> String {
    let mut out = String::new();
    let mut above: Vec<_> = tasks.above.into_iter().collect();
    above.sort_by(|a, b| b.1.1.len().cmp(&a.1.1.len()).then(a.0.cmp(&b.0)));
    let _ = writeln!(
        out,
        "\nWords above the level of their task: {} words in {} tasks",
        above.len(),
        tasks.tasks
    );
    for (word, (level, items)) in &above {
        let _ = writeln!(
            out,
            "  {word} ({level}): {} task(s), {}",
            items.len(),
            items.iter().take(3).copied().collect::<Vec<_>>().join(", ")
        );
    }
    let mut unknown: Vec<_> = tasks.unknown.into_iter().collect();
    unknown.sort_by(|a, b| b.1.cmp(&a.1).then(a.0.cmp(&b.0)));
    let _ = writeln!(
        out,
        "\nNot in the catalogue (names, contractions, rare words): {}\n  {}",
        unknown.len(),
        unknown
            .iter()
            .map(|(w, n)| format!("{w} {n}"))
            .collect::<Vec<_>>()
            .join(", ")
    );
    out
}

/// The next `count` words as rows for a file of `lexemes/`: what the
/// catalogue knows is filled in, the texts are left to the author. Only
/// words with a meaning to learn on a card: articles, pronouns,
/// prepositions and the like are taught by the grammar topics.
#[must_use]
pub fn draft_rows(queue: &[(&Entry, usize)], level: &str, count: usize) -> String {
    let quote = |s: &str| serde_json::to_string(s).unwrap_or_default();
    let mut out = String::new();
    for (e, tasks) in queue
        .iter()
        .filter(|(e, _)| e.level == level && is_content_word(e))
        .take(count)
    {
        let forms: Vec<String> = e.forms.iter().map(|f| quote(f)).collect();
        let _ = writeln!(
            out,
            "        # in {tasks} task(s)\n        {{\n          lemma = {},\n          pos = {},\n          rank = {},\n          forms = [{}],\n          sense = \"\",\n          en = \"\",\n          uz = \"\",\n          ru = \"\",\n          example = \"\",\n          with = [],\n          uk = \"\",\n          us = {},\n        }},",
            quote(&e.word),
            quote(&e.pos),
            // The bank keeps ranks up to 100 000; a phrase has none.
            e.rank.unwrap_or(MAX_RANK).min(MAX_RANK),
            forms.join(", "),
            quote(&e.ipa_us),
        );
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    const TSV: &str = "# note\nword\tpos\tlevel\trank\tipa_us\tforms\n\
        cat\tnoun\tA1\t1500\tkæt\tcats\n\
        alarm clock\tnoun\tA2\t\t\t\n\
        the\tdet\tA1\t1\tðə\t\n";

    #[test]
    fn the_catalogue_is_read_and_checked() {
        let words = parse_catalogue(TSV).unwrap();
        assert_eq!(words.len(), 3);
        assert_eq!(words[0].forms, ["cats"]);
        assert_eq!(words[1].rank, None);
        assert_eq!(words[1].forms, [""; 0]);
        assert!(parse_catalogue("h\ncat\tnoun\n").is_err());
        assert!(parse_catalogue("h\ncat\tnoun\tA1\tmany\t\t\n").is_err());
    }

    #[test]
    fn drafts_hold_what_the_catalogue_knows() {
        let words = parse_catalogue(TSV).unwrap();
        let queue: Vec<(&Entry, usize)> = words.iter().map(|w| (w, 2)).collect();
        let rows = draft_rows(&queue, "A1", 5);
        assert!(rows.contains("lemma = \"cat\"") && rows.contains("forms = [\"cats\"]"));
        assert!(!rows.contains("\"the\""), "grammar words get no card");
        assert!(draft_rows(&queue, "A2", 5).contains("rank = 100000"));
        assert_eq!(draft_rows(&queue, "A1", 0), "");
    }
}
