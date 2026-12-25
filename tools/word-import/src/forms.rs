//! Inflected forms. Spelling rules give the candidates; a candidate counts
//! only if the word list has it, and the more frequent of two spellings wins
//! (`stopping`, not `stoping`).

/// Forms of `word`: the given irregular ones first, then the regular ones.
/// A regular form stands beside an irregular one of its kind only if it is
/// the more frequent (`buses` and `busses`, not `childs`). A phrase
/// (`ice cream`) has none.
pub fn inflected(
    word: &str,
    pos: &str,
    irregular: &[String],
    count: impl Fn(&str) -> u64,
) -> Vec<String> {
    let mut out: Vec<String> = irregular.to_vec();
    if !word.chars().all(|c| c.is_ascii_lowercase()) {
        return out;
    }
    let best = |candidates: Vec<String>| {
        candidates
            .into_iter()
            .map(|c| (count(&c), c))
            .filter(|(n, _)| *n > 0)
            .max_by(|a, b| a.0.cmp(&b.0).then_with(|| b.1.cmp(&a.1)))
            .map(|(_, c)| c)
    };
    let mut add = |candidates: Vec<String>, rivals: &dyn Fn(&str) -> bool| {
        if let Some(form) = best(candidates)
            && !out.contains(&form)
            && irregular
                .iter()
                .filter(|f| rivals(f))
                .all(|f| count(f) < count(&form))
        {
            out.push(form);
        }
    };
    match pos {
        "noun" => add(plural(word), &|_| true),
        "verb" if word.len() > 1 => {
            add(plural(word), &|f| f.ends_with('s'));
            add(ending(word, "ed"), &|f| {
                !f.ends_with('s') && !f.ends_with("ing")
            });
            add(ending(word, "ing"), &|f| f.ends_with("ing"));
        }
        "adj" if word.len() < 8 => {
            add(ending(word, "er"), &|_| true);
            add(ending(word, "est"), &|_| true);
        }
        _ => {}
    }
    out
}

fn is_vowel(c: u8) -> bool {
    matches!(c, b'a' | b'e' | b'i' | b'o' | b'u')
}

fn plural(word: &str) -> Vec<String> {
    // `women`, `policemen`, but `humans`: the word list knows.
    if let Some(stem) = word.strip_suffix("man") {
        return vec![format!("{word}s"), format!("{stem}men")];
    }
    let b = word.as_bytes();
    let last = b[b.len() - 1];
    let before = b.len().checked_sub(2).map(|i| b[i]);
    if last == b'y' && before.is_some_and(|c| !is_vowel(c)) {
        return vec![format!("{}ies", &word[..word.len() - 1])];
    }
    if ["s", "x", "z", "ch", "sh"]
        .iter()
        .any(|e| word.ends_with(e))
    {
        return vec![format!("{word}es")];
    }
    if last == b'o' {
        return vec![format!("{word}es"), format!("{word}s")];
    }
    vec![format!("{word}s")]
}

fn ending(word: &str, suffix: &str) -> Vec<String> {
    let b = word.as_bytes();
    let n = b.len();
    let stem = &word[..n - 1];
    let vowel_suffix = suffix.starts_with('i');
    if b[n - 1] == b'e' {
        if vowel_suffix {
            if word.ends_with("ie") {
                return vec![format!("{}y{suffix}", &word[..n - 2])];
            }
            return vec![format!("{stem}{suffix}"), format!("{word}{suffix}")];
        }
        return vec![format!("{stem}{suffix}")];
    }
    if b[n - 1] == b'y' && n > 1 && !is_vowel(b[n - 2]) && !vowel_suffix {
        return vec![format!("{stem}i{suffix}")];
    }
    let mut out = vec![format!("{word}{suffix}")];
    if n > 2 && !is_vowel(b[n - 1]) && is_vowel(b[n - 2]) && !is_vowel(b[n - 3]) {
        out.push(format!("{word}{}{suffix}", char::from(b[n - 1])));
    }
    out
}

#[cfg(test)]
mod tests {
    use super::inflected;

    fn forms(word: &str, pos: &str, irregular: &[&str], known: &[&str]) -> Vec<String> {
        let irregular: Vec<String> = irregular.iter().map(|s| (*s).to_owned()).collect();
        // Earlier in the list: more frequent.
        inflected(word, pos, &irregular, |w| {
            known
                .iter()
                .rev()
                .position(|k| *k == w)
                .map_or(0, |i| u64::try_from(i).unwrap() + 1)
        })
    }

    #[test]
    fn the_word_list_picks_the_spelling() {
        assert_eq!(
            forms(
                "stop",
                "verb",
                &[],
                &["stopped", "stops", "stopping", "stoping"]
            ),
            ["stops", "stopped", "stopping"]
        );
        assert_eq!(
            forms("open", "verb", &[], &["opened", "opening", "opens"]),
            ["opens", "opened", "opening"]
        );
        assert_eq!(
            forms("study", "verb", &[], &["studies", "studied", "studying"]),
            ["studies", "studied", "studying"]
        );
        assert_eq!(
            forms("lie", "verb", &[], &["lying", "lies", "lied"]).len(),
            3
        );
        assert_eq!(forms("woman", "noun", &[], &["women"]), ["women"]);
        assert_eq!(forms("human", "noun", &[], &["humans"]), ["humans"]);
        assert_eq!(forms("photo", "noun", &[], &["photos"]), ["photos"]);
        assert_eq!(
            forms("big", "adj", &[], &["bigger", "biggest"]),
            ["bigger", "biggest"]
        );
    }

    #[test]
    fn irregular_forms_replace_the_regular_ones() {
        assert_eq!(
            forms("child", "noun", &["children"], &["children", "childs"]),
            ["children"]
        );
        assert_eq!(
            forms(
                "write",
                "verb",
                &["written", "wrote"],
                &["writes", "writing"]
            ),
            ["written", "wrote", "writes", "writing"]
        );
        assert_eq!(
            forms("bus", "noun", &["busses"], &["buses", "busses"]),
            ["busses", "buses"]
        );
        assert_eq!(
            forms(
                "have",
                "verb",
                &["had", "has"],
                &["had", "has", "having", "haves"]
            ),
            ["had", "has", "having"]
        );
        assert_eq!(forms("beautiful", "adj", &[], &["beautifuler"]), [""; 0]);
        assert_eq!(forms("ice cream", "noun", &[], &["ice creams"]), [""; 0]);
    }
}
