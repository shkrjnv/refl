//! `CMUdict` phones to the American transcription style of the bank:
//! `ˈsɪs.tɚ`, `ˈsɪt̬.i`, `bʌs`.

/// Clusters that may start an English syllable.
const ONSETS: [&str; 48] = [
    "P L", "P R", "P Y", "B L", "B R", "B Y", "T R", "T W", "T Y", "D R", "D W", "D Y", "K L",
    "K R", "K W", "K Y", "G L", "G R", "G W", "F L", "F R", "F Y", "V Y", "TH R", "TH W", "SH R",
    "S P", "S T", "S K", "S M", "S N", "S F", "S L", "S W", "HH Y", "HH W", "M Y", "N Y", "S P L",
    "S P R", "S P Y", "S T R", "S T Y", "S K R", "S K W", "S K Y", "S K L", "Z Y",
];

/// `interact` and `overeat` keep the `ɚ` of the prefix before a vowel;
/// `arrive` and `decoration` are split as `əˈraɪv`.
const PREFIXES: [&str; 4] = ["ɪn.t", "oʊ.v", "ʌn.d", "suː.p"];

struct Syllable<'a> {
    onset: Vec<&'a str>,
    vowel: &'a str,
    stress: u8,
    coda: Vec<&'a str>,
}

/// A phone without its stress digit, and the digit of a vowel.
fn split(phone: &str) -> (&str, Option<u8>) {
    match phone.as_bytes().last() {
        Some(d @ b'0'..=b'2') => (&phone[..phone.len() - 1], Some(d - b'0')),
        _ => (phone, None),
    }
}

fn syllables(phones: &[String]) -> Vec<Syllable<'_>> {
    let mut out: Vec<Syllable<'_>> = Vec::new();
    let mut pending: Vec<&str> = Vec::new();
    for phone in phones {
        let (name, stress) = split(phone);
        let Some(stress) = stress else {
            pending.push(name);
            continue;
        };
        // Between two vowels the longest legal onset goes to the second.
        let mut cut = 0;
        if let Some(last) = out.last_mut() {
            cut = (0..=pending.len())
                .find(|&i| {
                    let onset = &pending[i..];
                    match onset {
                        [] => true,
                        [one] => *one != "NG",
                        many => ONSETS.contains(&many.join(" ").as_str()),
                    }
                })
                .unwrap_or(pending.len());
            // A stressed short vowel keeps a consonant: `ˈsɪs.tɚ`.
            let short = matches!(last.vowel, "AE" | "EH" | "IH" | "AH" | "UH");
            if cut == 0 && short && last.stress > 0 && !pending.is_empty() && stress == 0 {
                cut = 1;
            }
            // So does the vowel of `story`, or it would sound like `starry`.
            if cut == 0 && last.vowel == "AO" && pending == ["R"] {
                cut = 1;
            }
            last.coda.extend(&pending[..cut]);
        }
        out.push(Syllable {
            onset: pending.split_off(cut),
            vowel: name,
            stress,
            coda: Vec::new(),
        });
        pending.clear();
    }
    if let Some(last) = out.last_mut() {
        last.coda.append(&mut pending);
    }
    out
}

fn vowel(name: &str, stressed: bool, next: Option<&str>) -> &'static str {
    match name {
        "AE" => "æ",
        "AH" if stressed => "ʌ",
        "AO" if next == Some("R") => "ɔː",
        // Most Americans say `cot` and `caught` alike; so does the bank.
        "AA" | "AO" => "ɑː",
        "AW" => "aʊ",
        "AY" => "aɪ",
        "EH" => "e",
        "ER" if stressed => "ɝː",
        "ER" => "ɚ",
        "EY" => "eɪ",
        "IH" => "ɪ",
        "IY" if stressed => "iː",
        "IY" => "i",
        "OW" => "oʊ",
        "OY" => "ɔɪ",
        "UH" => "ʊ",
        "UW" => "uː",
        _ => "ə",
    }
}

fn consonant(name: &str) -> &'static str {
    match name {
        "B" => "b",
        "CH" => "tʃ",
        "D" => "d",
        "DH" => "ð",
        "F" => "f",
        "G" => "ɡ",
        "HH" => "h",
        "JH" => "dʒ",
        "K" => "k",
        "L" => "l",
        "M" => "m",
        "N" => "n",
        "NG" => "ŋ",
        "P" => "p",
        "R" => "r",
        "S" => "s",
        "SH" => "ʃ",
        "T" => "t",
        "TH" => "θ",
        "V" => "v",
        "W" => "w",
        "Y" => "j",
        "Z" => "z",
        "ZH" => "ʒ",
        _ => "",
    }
}

/// The transcription, or an empty string if the phones hold no vowel.
pub fn american(phones: &[String]) -> String {
    let parts = syllables(phones);
    let mut out = String::new();
    let mut primary_seen = false;
    let mut moved = false;
    for (i, s) in parts.iter().enumerate() {
        // A secondary stress after the main one is not written.
        let mark = match s.stress {
            1 => "ˈ",
            // Nor on `im-` and `in-` right before the main one: `important`.
            2 if s.vowel == "IH" && parts.get(i + 1).is_some_and(|n| n.stress == 1) => "",
            2 if !primary_seen => "ˌ",
            _ => "",
        };
        primary_seen |= s.stress == 1;
        if parts.len() > 1 {
            out.push_str(if mark.is_empty() && i > 0 { "." } else { mark });
        }
        // A voiced t between a vowel (or r) and an unstressed vowel, but not
        // before `ən`: `button` has no d in it.
        let before_n = |s: &Syllable<'_>| s.vowel == "AH" && s.coda.first() == Some(&"N");
        let after_vowel = i > 0 && {
            let p = &parts[i - 1];
            p.coda.is_empty() || p.coda == ["R"]
        };
        if moved {
            out.push('r');
        }
        for (k, c) in s.onset.iter().enumerate() {
            let flap = *c == "T"
                && k == 0
                && s.onset.len() == 1
                && s.stress == 0
                && after_vowel
                && !before_n(s);
            out.push_str(if flap { "t̬" } else { consonant(c) });
        }
        let next = s.coda.first().copied();
        let r_moves = s.vowel == "ER"
            && s.stress == 0
            && next.is_none()
            && parts
                .get(i + 1)
                .is_some_and(|n| n.onset.is_empty() && n.stress > 0)
            && !PREFIXES.iter().any(|p| out.ends_with(p));
        moved = r_moves;
        out.push_str(if r_moves {
            "ə"
        } else {
            vowel(s.vowel, s.stress > 0, next)
        });
        for c in &s.coda {
            let flap = s.coda == ["T"]
                && parts
                    .get(i + 1)
                    .is_some_and(|n| n.onset.is_empty() && n.stress == 0 && !before_n(n));
            out.push_str(if flap { "t̬" } else { consonant(c) });
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::american;

    fn ipa(phones: &str) -> String {
        american(&phones.split(' ').map(str::to_owned).collect::<Vec<_>>())
    }

    /// Transcriptions of the bank written by hand before the importer.
    #[test]
    fn matches_the_style_of_the_bank() {
        for (phones, expected) in [
            ("B AH1 S", "bʌs"),
            ("S IH1 S T ER0", "ˈsɪs.tɚ"),
            ("S IH1 T IY0", "ˈsɪt̬.i"),
            ("W AO1 T ER0", "ˈwɑː.t̬ɚ"),
            ("F UH1 T B AO2 L", "ˈfʊt.bɑːl"),
            ("M AO1 R N IH0 NG", "ˈmɔːr.nɪŋ"),
            ("AH0 M B R EH1 L AH0", "əmˈbrel.ə"),
            ("Y UW2 N AH0 V ER1 S AH0 T IY0", "ˌjuː.nəˈvɝː.sə.t̬i"),
            ("T IY1 CH ER0", "ˈtiː.tʃɚ"),
            ("K L AE1 S R UW2 M", "ˈklæs.ruːm"),
            ("AH0 B AW1 T", "əˈbaʊt"),
            ("S T AO1 R IY0", "ˈstɔːr.i"),
            ("ER0 AY1 V", "əˈraɪv"),
            ("IH2 N T ER0 AE1 K T", "ˌɪn.tɚˈækt"),
            ("M EH1 M ER0 IY0", "ˈmem.ɚ.i"),
            ("IH2 M P AO1 R T AH0 N T", "ɪmˈpɔːr.tənt"),
            ("S AA1 R IY0", "ˈsɑː.ri"),
            ("B AH1 T AH0 N", "ˈbʌt.ən"),
            ("T AY1 T AH0 N", "ˈtaɪ.tən"),
        ] {
            assert_eq!(ipa(phones), expected, "{phones}");
        }
        assert_eq!(ipa("S T"), "");
    }
}
