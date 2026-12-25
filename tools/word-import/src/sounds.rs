//! What to record for the reference dictionary, and in what order.
//!
//! A word is read from its transcription. A phrase is read from its spelling,
//! which gives it the stress of a phrase, and that is safe while every word of
//! it is known. The rest, mostly Latin names and rare terms, is a guess of the
//! speech model, and is marked as one.

use std::collections::BTreeSet;
use std::fmt::Write as _;

use crate::{Voice, reference::shard};

#[derive(Debug, PartialEq, Eq)]
pub struct Row {
    word: String,
    ipa: String,
    /// Path under `/audio/` without the extension.
    key: String,
    /// Empty when the word sounds the same as every part of speech.
    pos: String,
    guess: bool,
}

/// Known words by frequency, then phrases, then guesses.
pub fn list(
    words: &[(String, Vec<&'static str>)],
    voice: &Voice,
    rank: impl Fn(&str) -> Option<usize>,
) -> Vec<Row> {
    let known = |word: &str| !voice.of(word, "").is_empty();
    let mut taken = BTreeSet::new();
    let mut rows = Vec::new();
    for (word, parts) in words {
        let phrase = word.contains([' ', '-']);
        let mut sounds: Vec<(String, Vec<&str>)> = Vec::new();
        // `DE` is two letters, not the word `de`.
        let letters = word.len() > 1 && word.chars().all(|c| c.is_ascii_uppercase());
        for pos in parts {
            let ipa = if letters {
                String::new()
            } else {
                voice.of(word, pos)
            };
            match sounds.iter_mut().find(|(other, _)| *other == ipa) {
                Some((_, parts)) => parts.push(pos),
                None => sounds.push((ipa, vec![pos])),
            }
        }
        let differ = sounds.len() > 1;
        for (ipa, parts) in sounds {
            let all_known = phrase && word.split([' ', '-']).filter(|w| !w.is_empty()).all(known);
            rows.push(Row {
                word: word.clone(),
                key: free_key(word, &mut taken),
                pos: if differ {
                    parts.join(",")
                } else {
                    String::new()
                },
                guess: ipa.is_empty() && !all_known && !letters,
                ipa,
            });
        }
    }
    rows.sort_by_key(|r| {
        let rank = rank(&r.word.to_lowercase()).unwrap_or(usize::MAX);
        (r.guess, r.ipa.is_empty(), rank)
    });
    rows
}

/// `dictionary/ab/abacus`, `dictionary/an/annex-2`: a folder of a hundred
/// thousand files is slow to list.
fn free_key(word: &str, taken: &mut BTreeSet<String>) -> String {
    let low = word.to_lowercase();
    let mut slug = String::new();
    for c in low.chars() {
        if c.is_ascii_alphanumeric() {
            slug.push(c);
        } else if !slug.ends_with('-') {
            slug.push('-');
        }
    }
    let base = format!("dictionary/{}/{}", shard(&low), slug.trim_matches('-'));
    let mut key = base.clone();
    let mut n = 2;
    while !taken.insert(key.clone()) {
        key = format!("{base}-{n}");
        n += 1;
    }
    key
}

pub fn tsv(rows: &[Row]) -> String {
    let mut out = String::from("lemma\tipa_us\tfile\tpos\tguess\n");
    for r in rows {
        let guess = if r.guess { "guess" } else { "" };
        let _ = writeln!(out, "{}\t{}\t{}\t{}\t{guess}", r.word, r.ipa, r.key, r.pos);
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{parse_cmudict, parse_pronunciation};

    #[test]
    fn known_words_come_first_and_guesses_last() {
        let voice = Voice {
            sounds: parse_cmudict(
                "annex AE1 N EH2 K S\ncavalry K AE1 V AH0 L R IY0\nsword S AO1 R D\n\
                 delegate D EH1 L AH0 G EY2 T\ndelegate(2) D EH1 L AH0 G AH0 T\n",
            ),
            chosen: parse_pronunciation("word\tpos\tipa_us\nannex\tverb\tV\n").unwrap(),
        };
        let words = [
            ("Bryum".to_owned(), vec!["noun"]),
            ("DE".to_owned(), vec!["noun"]),
            ("cavalry sword".to_owned(), vec!["noun"]),
            ("annex".to_owned(), vec!["noun", "verb"]),
            ("sword".to_owned(), vec!["noun"]),
            ("delegate".to_owned(), vec!["noun", "verb"]),
        ];
        let rows = list(&words, &voice, |w| (w == "sword").then_some(1));
        assert_eq!(
            tsv(&rows),
            "lemma\tipa_us\tfile\tpos\tguess\n\
             sword\tsɔːrd\tdictionary/sw/sword\t\t\n\
             annex\tˈæ.neks\tdictionary/an/annex\tnoun\t\n\
             annex\tV\tdictionary/an/annex-2\tverb\t\n\
             delegate\tˈdel.ə.ɡət\tdictionary/de/delegate\tnoun\t\n\
             delegate\tˈdel.ə.ɡeɪt\tdictionary/de/delegate-2\tverb\t\n\
             DE\t\tdictionary/de/de\t\t\n\
             cavalry sword\t\tdictionary/ca/cavalry-sword\t\t\n\
             Bryum\t\tdictionary/br/bryum\t\tguess\n"
        );
    }
}
