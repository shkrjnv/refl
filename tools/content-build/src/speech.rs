//! Recordings of the words of the bank: `audio/words.tsv`, written by
//! `tools/speech/words.py` (docs/05, «Озвучка»). A recording belongs to a word
//! only together with the transcription it was spoken from, so a card whose
//! transcription changes loses its button until the word is spoken again.

use std::collections::{BTreeMap, BTreeSet};
use std::path::Path;

use crate::load::Content;
use crate::words::Entry;

/// Relative to the audio root.
pub const FILE: &str = "words.tsv";

/// (lemma, American transcription) → audio key, the path without `.mp3`.
#[derive(Debug, Default)]
pub struct Recordings(BTreeMap<(String, String), String>);

impl Recordings {
    /// A missing file means no recordings.
    ///
    /// # Errors
    /// A line without three columns, or one whose file does not exist.
    pub fn load(audio_root: &Path) -> Result<Self, String> {
        let Ok(text) = std::fs::read_to_string(audio_root.join(FILE)) else {
            return Ok(Self::default());
        };
        let mut out = BTreeMap::new();
        for (i, line) in text.lines().enumerate().skip(1) {
            let [lemma, ipa, key] = line.split('\t').collect::<Vec<_>>()[..] else {
                return Err(format!("{FILE} line {}: expected 3 columns", i + 1));
            };
            if !audio_root.join(format!("{key}.mp3")).is_file() {
                return Err(format!("{FILE} line {}: no file {key}.mp3", i + 1));
            }
            out.insert((lemma.to_owned(), ipa.to_owned()), key.to_owned());
        }
        Ok(Self(out))
    }

    #[must_use]
    pub fn key(&self, lemma: &str, ipa_us: &str) -> Option<&str> {
        self.0
            .get(&(lemma.to_owned(), ipa_us.to_owned()))
            .map(String::as_str)
    }
}

/// Words of the bank and of the catalogue that have no recording of their
/// transcription. A catalogue phrase may have no transcription: the voice
/// then reads its spelling.
#[must_use]
pub fn missing(
    content: &Content,
    catalogue: &[Entry],
    recordings: &Recordings,
) -> BTreeSet<(String, String)> {
    let bank = content
        .lexemes
        .iter()
        .flat_map(|e| {
            let lemma = &e.value.lemma;
            e.value.senses.iter().map(move |s| (lemma, &s.ipa_us))
        })
        .filter(|(_, ipa)| !ipa.is_empty());
    catalogue
        .iter()
        .map(|e| (&e.word, &e.ipa_us))
        .chain(bank)
        .filter(|(lemma, ipa)| recordings.key(lemma, ipa).is_none())
        .map(|(lemma, ipa)| (lemma.clone(), ipa.clone()))
        .collect()
}
