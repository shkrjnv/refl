//! The reference dictionary: Open English `WordNet` cut into small files, so
//! that a tap on a word loads a few dozen kilobytes and not the dictionary.
//!
//! A file is named by the first two characters of its words (see [`shard`])
//! and maps a lowercase word to its entry: the senses, and for an irregular
//! form (`went`) the words it belongs to. The client finds regular forms
//! itself. Nothing here is reviewed by the author of the course; the client
//! says so.
//!
//! Learners start at eight, so obscene words, slurs and sexually explicit
//! senses are left out (see [`unfit`]). Not a perfect filter: it drops what
//! the source marks or says in plain words.

use std::collections::{BTreeMap, BTreeSet};

use serde::{Deserialize, Serialize};

/// Senses kept per part of speech: the source lists the usual ones first.
const SENSES: usize = 5;
const EXAMPLES: usize = 2;

/// Usage labels of the source, as synset ids: `obscenity`, `ethnic slur`.
/// Its label `disparagement` is not one of them: it also marks `kill`.
const OBSCENE: [&str; 2] = ["07139048-n", "06731706-n"];

/// The label `slang`: half of it is about drugs and insults.
const SLANG: &str = "07171981-n";

/// Parts of a definition that make a sense unfit for children.
const EXPLICIT: [&str; 37] = [
    "stimulate sexually",
    "sexual feeling",
    "sex organ",
    "sexual intercourse",
    "sexual pleasure",
    "sexual desire",
    "sexual arousal",
    "sexual activit",
    "sexual relation",
    "sexual act",
    "sexual gratification",
    "sexual excitement",
    "sexually excit",
    "sexually arous",
    "sexual organ",
    "sexual stimulation",
    "sexual partner",
    "sexual service",
    "have sex",
    "anal sex",
    "oral sex",
    "genital",
    "penis",
    "vagina",
    "vulva",
    "masturbat",
    "orgasm",
    "erotic",
    "pornograph",
    "prostitut",
    "coitus",
    "ejaculat",
    "semen",
    "copulat",
    "brothel",
    "obscene",
    "vulgar term",
];
/// Words for insulting terms in definitions.
const INSULTING: [&str; 6] = [
    "offensive term",
    "offensive name",
    "insulting term",
    "derogatory",
    "disparaging",
    "slur)",
];

#[derive(Debug, Deserialize)]
struct Lexical {
    #[serde(default)]
    form: Vec<String>,
    #[serde(default)]
    sense: Vec<SenseRef>,
}

#[derive(Debug, Deserialize)]
struct SenseRef {
    synset: String,
}

#[derive(Debug, Deserialize)]
struct Synset {
    #[serde(default)]
    definition: Vec<String>,
    #[serde(default)]
    example: Vec<Example>,
    #[serde(default)]
    exemplifies: Vec<String>,
}

impl Synset {
    fn obscene(&self) -> bool {
        self.exemplifies
            .iter()
            .any(|label| OBSCENE.contains(&label.as_str()))
    }

    /// Not for a dictionary that an eight-year-old opens.
    fn unfit(&self) -> bool {
        let text = self.definition.join(" ").to_lowercase();
        self.obscene()
            || EXPLICIT.iter().any(|part| text.contains(part))
            || self.exemplifies.iter().any(|label| label == SLANG)
            || text.contains("street name")
            || INSULTING.iter().any(|part| text.contains(part))
    }
}

/// Most examples are plain text; some carry their source.
#[derive(Debug, Deserialize)]
#[serde(untagged)]
enum Example {
    Text(String),
    Sourced { text: String },
}

/// One sense as the client reads it.
#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
pub struct Sense {
    pos: &'static str,
    def: String,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    ex: Vec<String>,
}

#[derive(Debug, Default, Serialize)]
struct Entry {
    /// The spelling to show: `London`, not `london`.
    #[serde(skip_serializing_if = "String::is_empty")]
    word: String,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    senses: Vec<Sense>,
    /// The words this is an irregular form of, with the part of speech:
    /// `went` leads to the verb `go`, not to the noun.
    #[serde(skip_serializing_if = "BTreeSet::is_empty")]
    of: BTreeSet<(String, &'static str)>,
}

#[derive(Debug, Default)]
pub struct Source {
    entries: BTreeMap<String, Vec<(&'static str, Lexical)>>,
    synsets: BTreeMap<String, Synset>,
    /// Level of a word and part of speech in the word catalogue: the part of
    /// speech a learner meets first is shown first.
    levels: BTreeMap<(String, String), String>,
}

impl Source {
    /// # Errors
    /// The text is not YAML of the entry files.
    pub fn add_entries(&mut self, yaml: &str) -> Result<(), String> {
        let parsed: BTreeMap<String, BTreeMap<String, Lexical>> =
            serde_yaml_ng::from_str(yaml).map_err(|e| e.to_string())?;
        for (word, by_pos) in parsed {
            for (pos, lexical) in by_pos {
                self.entries
                    .entry(word.clone())
                    .or_default()
                    .push((pos_name(&pos), lexical));
            }
        }
        Ok(())
    }

    /// # Errors
    /// The text is not YAML of the synset files.
    pub fn add_synsets(&mut self, yaml: &str) -> Result<(), String> {
        let parsed: BTreeMap<String, Synset> =
            serde_yaml_ng::from_str(yaml).map_err(|e| e.to_string())?;
        self.synsets.extend(parsed);
        Ok(())
    }

    /// Reads `data/words.tsv`.
    pub fn add_catalogue(&mut self, tsv: &str) {
        for line in tsv.lines().filter(|l| !l.starts_with('#')).skip(1) {
            let mut fields = line.split('\t');
            if let (Some(word), Some(pos), Some(level)) =
                (fields.next(), fields.next(), fields.next())
            {
                self.levels
                    .insert((word.to_lowercase(), pos.to_owned()), level.to_owned());
            }
        }
    }

    /// Senses come by part of speech: the lowest level in the catalogue
    /// first, those it lacks last, nouns before verbs before the rest.
    fn sort_senses(&self, word: &str, senses: &mut [Sense]) {
        senses.sort_by_key(|s| {
            let level = self.levels.get(&(word.to_owned(), s.pos.to_owned()));
            let place = ["noun", "verb", "adj", "adv"]
                .iter()
                .position(|p| *p == s.pos);
            (level.is_none(), level, place)
        });
    }

    /// Words at least half of whose senses are obscene or a slur: they are
    /// left out whole, with the senses the source does not mark.
    fn hidden(&self) -> BTreeSet<String> {
        let mut senses: BTreeMap<String, (usize, usize)> = BTreeMap::new();
        for (word, lexicals) in &self.entries {
            let count = senses.entry(word.to_lowercase()).or_default();
            for sense in lexicals.iter().flat_map(|(_, l)| &l.sense) {
                let Some(synset) = self.synsets.get(&sense.synset) else {
                    continue;
                };
                count.0 += usize::from(synset.obscene());
                count.1 += 1;
            }
        }
        senses
            .into_iter()
            .filter(|(_, (marked, all))| *marked > 0 && marked * 2 >= *all)
            .map(|(word, _)| word)
            .collect()
    }

    /// File name → JSON body, and the number of words with a definition.
    pub fn files(&self) -> (BTreeMap<String, String>, usize) {
        let hidden = self.hidden();
        let clean = |example: &str| {
            !example
                .to_lowercase()
                .split(|c: char| !c.is_alphabetic())
                .any(|word| hidden.contains(word))
        };
        let mut out: BTreeMap<String, BTreeMap<String, Entry>> = BTreeMap::new();
        // `lion` the animal before `Lion` the sign of the zodiac.
        let mut entries: Vec<_> = self.entries.iter().collect();
        entries.sort_by_key(|(word, _)| **word != word.to_lowercase());
        for (word, lexicals) in entries {
            let key = word.to_lowercase();
            // Each part of a phrase counts: `bull shit` goes with `shit`.
            if !clean(&key) || hidden.contains(&key) {
                continue;
            }
            for (pos, lexical) in lexicals {
                let entry = out
                    .entry(shard(&key))
                    .or_default()
                    .entry(key.clone())
                    .or_default();
                if entry.word.is_empty() {
                    entry.word.clone_from(word);
                }
                for synset in lexical
                    .sense
                    .iter()
                    .filter_map(|s| self.synsets.get(&s.synset))
                    .filter(|s| !s.unfit())
                {
                    let same = entry.senses.iter().filter(|s| s.pos == *pos).count();
                    let Some(def) = synset.definition.first() else {
                        continue;
                    };
                    if same < SENSES {
                        entry.senses.push(Sense {
                            pos,
                            def: def.clone(),
                            ex: synset
                                .example
                                .iter()
                                .map(text)
                                .filter(|e| clean(e))
                                .take(EXAMPLES)
                                .collect(),
                        });
                    }
                }
                for form in &lexical.form {
                    let form = form.to_lowercase();
                    if form != key {
                        out.entry(shard(&form))
                            .or_default()
                            .entry(form)
                            .or_default()
                            .of
                            .insert((key.clone(), pos));
                    }
                }
            }
        }
        // A word may lose every sense above; then it is not in the dictionary.
        for words in out.values_mut() {
            for (word, entry) in words.iter_mut() {
                self.sort_senses(word, &mut entry.senses);
            }
            words.retain(|_, e| !e.senses.is_empty() || !e.of.is_empty());
        }
        let defined = out
            .values()
            .flat_map(BTreeMap::values)
            .filter(|e| !e.senses.is_empty())
            .count();
        let files = out
            .into_iter()
            .filter(|(_, words)| !words.is_empty())
            .map(|(name, words)| {
                let body = serde_json::to_string(&words).expect("strings serialize");
                (name, body)
            })
            .collect();
        (files, defined)
    }
}

fn text(example: &Example) -> String {
    match example {
        Example::Text(text) | Example::Sourced { text } => text.clone(),
    }
}

fn pos_name(pos: &str) -> &'static str {
    match pos.chars().next() {
        Some('n') => "noun",
        Some('v') => "verb",
        Some('r') => "adv",
        // `s` is an adjective satellite.
        _ => "adj",
    }
}

/// The file of a word: its first two characters, `_` for anything but a–z
/// and 0–9 and for a missing one. `web/src/reference/dictionary.ts` has the
/// same rule.
fn shard(word: &str) -> String {
    let mut chars = word.chars();
    (0..2)
        .map(|_| match chars.next() {
            Some(c) if c.is_ascii_lowercase() || c.is_ascii_digit() => c,
            _ => '_',
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn cuts_the_dictionary_by_the_first_letters() {
        let mut source = Source::default();
        source
            .add_entries(
                "go:\n  v:\n    form:\n    - went\n    sense:\n    - id: a\n      synset: 1-v\n\
                 'I':\n  n:\n    sense:\n    - id: b\n      synset: 2-n\n",
            )
            .unwrap();
        source
            .add_synsets(
                "1-v:\n  definition:\n  - move from one\n    place to another\n  example:\n  \
                 - go home\n  - source: X\n    text: go on\n  - three\n2-n:\n  definition:\n  - iodine\n",
            )
            .unwrap();
        let (files, _) = source.files();
        assert_eq!(
            files.keys().map(String::as_str).collect::<Vec<_>>(),
            ["go", "i_", "we"]
        );
        assert_eq!(
            files["go"],
            r#"{"go":{"word":"go","senses":[{"pos":"verb","def":"move from one place to another","ex":["go home","go on"]}]}}"#
        );
        assert_eq!(files["we"], r#"{"went":{"of":[["go","verb"]]}}"#);
        assert!(files["i_"].contains(r#""word":"I""#));
    }

    #[test]
    fn the_part_of_speech_a_learner_meets_first_comes_first() {
        let mut source = Source::default();
        source
            .add_entries(
                "run:\n  a:\n    sense:\n    - synset: 1\n  n:\n    sense:\n    - synset: 1\n  \
                 v:\n    sense:\n    - synset: 1\n",
            )
            .unwrap();
        source.add_synsets("'1':\n  definition:\n  - x\n").unwrap();
        source.add_catalogue("# note\nword\tpos\tlevel\nrun\tnoun\tB1\nrun\tverb\tA1\n");
        let body = &source.files().0["ru"];
        let at = |pos: &str| body.find(pos).unwrap();
        assert!(at("verb") < at("noun") && at("noun") < at("adj"), "{body}");
    }

    #[test]
    fn a_common_word_comes_before_the_name() {
        let mut source = Source::default();
        source
            .add_entries("Lion:\n  n:\n    sense:\n    - synset: 1\nlion:\n  n:\n    sense:\n    - synset: 2\n")
            .unwrap();
        source
            .add_synsets("'1':\n  definition:\n  - a sign\n'2':\n  definition:\n  - a big cat\n")
            .unwrap();
        assert_eq!(
            source.files().0["li"],
            r#"{"lion":{"word":"lion","senses":[{"pos":"noun","def":"a big cat"},{"pos":"noun","def":"a sign"}]}}"#
        );
    }

    #[test]
    fn leaves_out_what_is_unfit_for_children() {
        let mut source = Source::default();
        source
            .add_entries(
                "rude:\n  n:\n    sense:\n    - synset: 1-n\n    - synset: 2-n\n\
                 rude word:\n  n:\n    sense:\n    - synset: 2-n\n\
                 act:\n  n:\n    sense:\n    - synset: 3-n\n    - synset: 4-n\n",
            )
            .unwrap();
        source
            .add_synsets(
                "1-n:\n  definition:\n  - bad\n  exemplifies:\n  - 07139048-n\n\
                 2-n:\n  definition:\n  - not marked\n\
                 3-n:\n  definition:\n  - Sexual intercourse\n\
                 4-n:\n  definition:\n  - a thing done\n  example:\n  - a rude act\n  - a kind act\n",
            )
            .unwrap();
        let (files, _) = source.files();
        assert_eq!(files.keys().collect::<Vec<_>>(), ["ac"]);
        assert_eq!(
            files["ac"],
            r#"{"act":{"word":"act","senses":[{"pos":"noun","def":"a thing done","ex":["a kind act"]}]}}"#
        );
    }

    #[test]
    fn a_broken_file_is_an_error() {
        assert!(Source::default().add_synsets("- a\n- b\n").is_err());
    }
}
