//! More examples for the words of the bank, taken from the tasks (docs/16,
//! «Примеры»): the sentence of a task with its gaps filled by the right
//! answer. The word catalogue keeps out what is too hard for the word's
//! level and what may use the word in another part of speech.

use std::collections::{BTreeMap, BTreeSet};
use std::path::Path;

use refl_core::content::{Lexeme, LexemePos};
use refl_core::ids::LexemeId;
use refl_core::item::{Item, ItemBody, ItemStatus};

use crate::load::Content;
use crate::words::{Entry, level_rank, pos_name};

/// Sentences the author took out of a card, in the content directory.
const SKIP_FILE: &str = "lexemes/skip-sentences.tsv";

/// (sense id, sentence) pairs that are not shown.
#[derive(Debug, Default)]
pub struct Skip(BTreeSet<(String, String)>);

impl Skip {
    /// A missing file skips nothing.
    ///
    /// # Errors
    /// A line without two columns.
    pub fn load(content: &Path) -> std::io::Result<Self> {
        let Ok(text) = std::fs::read_to_string(content.join(SKIP_FILE)) else {
            return Ok(Self::default());
        };
        text.lines()
            .filter(|l| !l.starts_with('#'))
            .skip(1)
            .map(|line| {
                line.split_once('\t')
                    .map(|(sense, text)| (sense.to_owned(), text.to_owned()))
                    .ok_or_else(|| {
                        std::io::Error::other(format!(
                            "{SKIP_FILE}: expected 2 columns in `{line}`"
                        ))
                    })
            })
            .collect::<Result<_, _>>()
            .map(Self)
    }
}

/// Enough for a few reviews without a repeat.
const MAX: usize = 12;
const WORDS: std::ops::RangeInclusive<usize> = 3..=10;
const GAP: &str = "___";

/// The words of the catalogue by lowercase form.
struct Forms<'a>(BTreeMap<String, Vec<&'a Entry>>);

impl<'a> Forms<'a> {
    fn new(catalogue: &'a [Entry]) -> Self {
        let mut out: BTreeMap<String, Vec<&Entry>> = BTreeMap::new();
        for e in catalogue {
            for form in std::iter::once(&e.word).chain(&e.forms) {
                out.entry(form.to_lowercase()).or_default().push(e);
            }
        }
        Self(out)
    }

    fn of(&self, word: &str) -> &[&'a Entry] {
        self.0.get(word).map_or(&[], Vec::as_slice)
    }

    /// No word of the sentence is above `level`. A word the catalogue lacks
    /// is let through only as a name or a contraction.
    fn fits(&self, sentence: &str, level: usize) -> bool {
        crate::word_spans(sentence).all(|span| {
            let word = span.to_lowercase().replace('\u{2019}', "'");
            let bare = word.strip_suffix("'s").unwrap_or(&word);
            match self.of(bare) {
                [] => bare.contains('\'') || span.starts_with(|c: char| c.is_uppercase()),
                entries => entries.iter().any(|e| level_rank(&e.level) <= level),
            }
        })
    }

    /// A learner of `level` may know `form` as another part of speech, so a
    /// sentence with it may not show the word meant.
    fn ambiguous(&self, form: &str, pos: LexemePos, level: usize) -> bool {
        let pos = pos_name(pos);
        self.of(form)
            .iter()
            .any(|e| e.pos != pos && level_rank(&e.level) <= level)
    }
}

/// Has the sentence one of the `forms` as the part of speech of the card? A
/// form that is also another part of speech counts only for an adjective
/// right before a noun: `a new blue bicycle`.
fn shows(
    known: &Forms<'_>,
    sentence: &str,
    forms: &BTreeSet<String>,
    pos: LexemePos,
    level: usize,
) -> bool {
    let words: Vec<String> = crate::words(sentence).collect();
    (0..words.len()).any(|i| {
        let before_noun = || {
            words
                .get(i + 1)
                .is_some_and(|next| known.of(next).iter().any(|e| e.pos == "noun"))
        };
        forms.contains(&words[i])
            && (!known.ambiguous(&words[i], pos, level) || (pos == LexemePos::Adj && before_noun()))
    })
}

/// `Where do your parents shop?`: a noun right after a subject or `to` is a
/// verb there.
fn is_verb_here(known: &Forms<'_>, sentence: &str, forms: &BTreeSet<String>) -> bool {
    const BEFORE_VERBS: [&str; 9] = [
        "i", "you", "we", "they", "to", "don't", "can", "let's", "please",
    ];
    let words: Vec<String> = crate::words(sentence).collect();
    words.windows(2).any(|pair| {
        let plural_noun = known
            .of(&pair[0])
            .iter()
            .any(|e| e.pos == "noun" && e.word != pair[0] && pair[0].ends_with('s'));
        forms.contains(&pair[1])
            && (plural_noun || BEFORE_VERBS.contains(&pair[0].as_str()))
            && known.of(&pair[1]).iter().any(|e| e.pos == "verb")
    })
}

/// The finished sentences of a task; none if its text is wrong on purpose or
/// not made of plain sentences.
fn finished(item: &Item) -> Vec<String> {
    if item.status != ItemStatus::Live
        || !matches!(item.body, ItemBody::Choice(_) | ItemBody::GapFill(_))
    {
        return Vec::new();
    }
    let text = item.body.stimulus().text.as_str();
    let slots = item.body.slots();
    if text.matches(GAP).count() != slots.len() || text.contains(['\n', '"', '“', '—', ':']) {
        return Vec::new();
    }
    let mut parts = text.split(GAP);
    let mut out = parts.next().unwrap_or_default().to_owned();
    for (part, slot) in parts.zip(slots) {
        out.push_str(&slot.answer);
        // The base form after the gap: `___ (be / cold)`.
        let rest = part
            .strip_prefix(" (")
            .and_then(|r| r.split_once(')'))
            .map_or(part, |(_, rest)| rest);
        out.push_str(rest);
    }
    if out.contains(['(', '/']) {
        return Vec::new();
    }
    split(&out)
        .into_iter()
        .filter(|s| {
            WORDS.contains(&crate::word_spans(s).count())
                && s.starts_with(|c: char| c.is_uppercase())
                && s.ends_with(['.', '!', '?'])
        })
        .map(str::to_owned)
        .collect()
}

/// Cuts after `.`, `!` or `?` followed by a space.
fn split(text: &str) -> Vec<&str> {
    let mut out = Vec::new();
    let mut start = 0;
    for (i, _) in text.match_indices(['.', '!', '?']) {
        if text[i + 1..].starts_with(' ') || i + 1 == text.len() {
            out.push(text[start..=i].trim());
            start = i + 1;
        }
    }
    out
}

/// Sense id → sentences, at most twelve, none of them the sense's own
/// example. Families take turns, so that the first ones differ in more than
/// a word.
///
/// # Errors
/// A skipped sentence that no task has: the task was edited, and the line
/// has to be looked at again.
pub fn from_tasks(
    content: &Content,
    catalogue: &[Entry],
    skip: &Skip,
) -> Result<BTreeMap<LexemeId, Vec<String>>, String> {
    let known = Forms::new(catalogue);
    let mut by_family: BTreeMap<&str, Vec<String>> = BTreeMap::new();
    for entry in &content.items {
        let item = &entry.value;
        by_family
            .entry(item.family.as_str())
            .or_default()
            .extend(finished(item));
    }
    let rounds = by_family.values().map(Vec::len).max().unwrap_or(0);
    let pool: Vec<&String> = (0..rounds)
        .flat_map(|i| by_family.values().filter_map(move |s| s.get(i)))
        .collect();

    if let Some((sense, text)) = skip.0.iter().find(|(_, text)| !pool.contains(&text)) {
        return Err(format!(
            "{SKIP_FILE}: no task has the sentence `{text}` ({sense})"
        ));
    }

    // A form that two words of the bank share says nothing about which.
    let mut owners: BTreeMap<String, usize> = BTreeMap::new();
    for e in &content.lexemes {
        for form in forms(&e.value) {
            *owners.entry(form).or_default() += e.value.senses.len();
        }
    }

    let mut out = BTreeMap::new();
    for e in &content.lexemes {
        let lexeme = &e.value;
        let level = level_rank(lexeme.level.as_str());
        let forms: BTreeSet<String> = forms(lexeme)
            .into_iter()
            .filter(|f| owners[f] == 1)
            .collect();
        let [sense] = lexeme.senses.as_slice() else {
            continue;
        };
        let mut seen: BTreeSet<&str> = sense.examples.iter().map(|x| x.text.as_str()).collect();
        let sentences: Vec<String> = pool
            .iter()
            .filter(|s| known.fits(s, level) && shows(&known, s, &forms, lexeme.pos, level))
            .filter(|s| {
                let pair = (sense.id.as_str().to_owned(), (**s).clone());
                !skip.0.contains(&pair)
            })
            .filter(|s| lexeme.pos != LexemePos::Noun || !is_verb_here(&known, s, &forms))
            .filter(|s| seen.insert(s.as_str()))
            .take(MAX)
            .map(|s| (*s).clone())
            .collect();
        if !sentences.is_empty() {
            out.insert(sense.id.clone(), sentences);
        }
    }
    Ok(out)
}

fn forms(lexeme: &Lexeme) -> BTreeSet<String> {
    std::iter::once(&lexeme.lemma)
        .chain(&lexeme.forms)
        .map(|f| f.to_lowercase())
        .collect()
}
