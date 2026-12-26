# Third-party data and models

Every dataset, dictionary, voice or model that refl uses but did not write is listed here before it is used: what it is, where it comes from, its license and what that license requires ([docs/14](docs/14-privacy-license.md), «Чужие данные и модели»).

## Fonts

| | |
| --- | --- |
| What | Geologica by Monokrom (variable weight), Pixelify Sans by the Pixelify Sans Project Authors, and a Noto Sans subset for IPA and the Uzbek `ʻ` (U+02BB) |
| Used for | the interface text (Geologica), pixel display accents (Pixelify Sans), and IPA transcriptions served under the Geologica family so a transcript never falls back to an arbitrary system font |
| Where from | Google Fonts / upstream projects; the exact `.woff2` files are committed under `web/public/fonts/`; no runtime CDN request is made |
| License | SIL Open Font License 1.1 for all three; full notices: [`licenses`](web/public/fonts/) in the client assets |
| What it requires | the copyright and OFL notices travel with the font files; a modified version may not use a Reserved Font Name. We do not modify the font programs; the Noto subset is served under the `Geologica` CSS family name only as a distinct IPA face |
| How we comply | the OFL text and attribution are shipped with the PWA; `web/src/theme/fonts.test.ts` checks glyph coverage and that no external font URL is referenced |

## SCOWL word lists

| | |
| --- | --- |
| What | Spell Checker Oriented Word Lists by Kevin Atkinson: the `en_US` and `en_GB` (‑ise) lists at size 60, the size of the standard Hunspell dictionaries |
| Used for | the checker's lexicon: a 1–2 character difference counts as a typo only if the result is not a dictionary word ([docs/02](docs/02-layer1-content.md), «Проверка ответов на ввод») |
| Where from | nixpkgs package `scowl` (version 2020.12.07, pinned by `flake.lock`), files `share/dict/wamerican.60` and `share/dict/wbritish.60`; upstream <http://wordlist.aspell.net/> |
| How it is changed | content-build lowercases the words, merges both lists, sorts them and writes one file per lexicon version (SHA-256 of the contents) next to the content bundle |
| License | SCOWL copyright: permissive, MIT-like; it collects notices of its sources (Moby, UKACD, WordNet, Ispell and others). Full text: [`licenses/SCOWL.txt`](licenses/SCOWL.txt), copied verbatim from the package |
| What it requires | the copyright and permission notices appear with every copy of the word list and in supporting documentation; the UKACD notice must be displayed prominently with the text of its license. Nothing restricts commercial use, and the lexicon does not make our content a derivative work |
| How we comply | `licenses/SCOWL.txt` lives in the repository; the server serves it next to every lexicon file, and the client shows it on its licenses screen (both from stage 1, when the lexicon is first shipped to devices) |

## Word frequency ranks

| | |
| --- | --- |
| What | `frequency_dictionary_en_82_765.txt` from SymSpell by Wolf Garbe, as shipped in the Python package `symspellpy` 6.10.2: English words with counts from Google Books Ngram, cut to the words of SCOWL |
| Used for | the number `frequency_rank` of the words in `content/lexemes/a1-1.ncl`: the position of the word in that list |
| How it is changed | only the position is taken; neither the list nor its counts are in the repository |
| License | the package is MIT; Google Books Ngram data is CC BY 3.0 |
| What it requires | attribution, given here |

## Word catalogue

`data/words.tsv` joins four lists; `tools/word-import` builds it, and [docs/16](docs/16-vocabulary-library-notes-graph.md), «Каталог слов», says what it is for. It is an author's tool: it is not in the content bundle and learners do not see it.

| Source | What is taken | License and what it requires |
| --- | --- | --- |
| *The CEFR-J Wordlist Version 1.5*, compiled by Yukio Tono, Tokyo University of Foreign Studies, retrieved from <http://www.cefr-j.org/download.html>; the CSV of [Open Language Profiles](https://github.com/openlanguageprofiles/olp-en-cefrj) | the words, parts of speech and levels A1–B2 | free for research and commercial use if cited as here; © Tono Laboratory, TUFS |
| The frequency list described above | the rank, and whether a regular form exists | as above |
| [Open English WordNet](https://github.com/globalwordnet/english-wordnet) | irregular forms | CC BY 4.0: attribution, given here; it is derived from Princeton WordNet, © Princeton University |
| [CMUdict](https://github.com/cmusphinx/cmudict) | American pronunciation, rewritten as IPA | BSD-style: the copyright notice stays with copies; full text in [`licenses/CMUdict.txt`](licenses/CMUdict.txt) |

The Octanove C1/C2 list published beside CEFR-J is CC BY-SA 4.0 and is not used.

## Reference dictionary

| | |
| --- | --- |
| What | [Open English WordNet](https://github.com/globalwordnet/english-wordnet), the revision pinned in `flake.lock` |
| Used for | definitions and examples of words outside the lexical bank, shown when a learner taps a word in the reader ([docs/16](docs/16-vocabulary-library-notes-graph.md), «Справочник») |
| How it is changed | `tools/word-import reference` keeps up to five senses per part of speech and two examples, reorders the parts of speech, leaves out obscene, insulting, slang and sexually explicit senses, and cuts the result into small JSON files |
| License | CC BY 4.0; derived from Princeton WordNet, © Princeton University |
| What it requires | attribution, a link to the license and a note of changes |
| How we comply | this record, and the source and license under every list of definitions in the client |

## Graded readers

| | |
| --- | --- |
| What | Three public-domain graded readers: “The Lion and the Mouse” (`book.aesop-lion-mouse`, A1), “The North Wind and the Sun” (`book.aesop-north-wind-sun`, A2), and “The Gift of the Magi” (`book.ohenry-gift-magi`, B1) |
| Used for | the offline reader and personalized lexical coverage ([docs/16](docs/16-vocabulary-library-notes-graph.md), «Компилятор книг») |
| Where from | Aesop's fables from *Three Hundred Æsop's Fables*, translated by George Fyler Townsend (1867) — [The Lion and the Mouse](https://en.wikisource.org/wiki/Three_Hundred_%C3%86sop%27s_Fables/The_Lion_and_the_Mouse), [The North Wind and the Sun](https://en.wikisource.org/wiki/Three_Hundred_%C3%86sop%27s_Fables/The_North_Wind_and_the_Sun) — and O. Henry's *The Gift of the Magi* (1905), [Wikisource](https://en.wikisource.org/wiki/The_Gift_of_the_Magi). The A1 and A2 readers are simplified retellings of the Townsend fables |
| License | Public domain in the United States. The A1/A2 retellings remain derivative works of public-domain sources and carry no additional restriction |
| What it requires | no permission or payment; attribution is kept here and in `content/LICENSE` as a provenance record |
| How we comply | `book-build` refuses a book whose id has no record here and in `content/LICENSE`; `just books` compiles only checked manifests |

### Texts written for refl

“Short Stories for the Evening” (`book.story-evenings`, A2), “How the World Works” (`book.how-the-world-works`, B1), “People and Places” (`book.people-and-places`, B1), “Big Ideas in Small Pieces” (`book.big-ideas`, B2), “Everyday Questions” (`book.everyday-questions`, B1): 25 original texts. No sentence is taken from the sources below; they were used to check facts and to choose subjects.

| Text | Facts checked against |
| --- | --- |
| How Old Is the Earth?, The Year Without a Summer | Bill Bryson, *A Short History of Nearly Everything* |
| Everything Is Moving | Richard Feynman, *Six Easy Pieces* |
| The Stone That Keeps Tigers Away | Carl Sagan, *The Demon-Haunted World* (the approach to claims; the example is a folk one) |
| A Theatre and Its Builders | Sherzod Muminov, *Eleven Winters of Discontent*; the city of Tashkent and Kun.uz pages on the Navoi theatre |
| The King Who Counted Stars | MacTutor and the *Biographical Encyclopedia of Astronomers* on Ulugh Beg |
| Paper from Samarkand | historyofinformation.com on the Talas story; National Geographic, *Out of Eden Walk* |
| One City, Two Lives | Daron Acemoglu, James Robinson, *Why Nations Fail* |
| The Ship That Was Replaced, Shadows on the Wall | Jonny Thomson, *Mini Philosophy*; Plato, *Republic*, book VII |
| This Sentence Is False | Douglas Hofstadter, *Gödel, Escher, Bach* |
| The Shape That Stays the Same | Edward Frenkel, *Love and Math* |

The other texts rest on general knowledge and have not been checked against a named source.

### Articles of Frontiers for Young Minds

36 articles in five collections, B2: `book.how-the-mind-works`, `book.living-world`, `book.from-earth-to-stars`, `book.our-planet`, `book.choices-and-machines`. Scientists write them for readers of 8–15, and children of that age review them.

- Source: <https://kids.frontiersin.org>, downloaded on 25 December 2026. The list with DOIs is `tools/articles-import/frontiers.tsv`.
- Licence: Creative Commons Attribution 4.0. The importer stops if a page does not name it.
- Changes: the abstract, figures, footnotes and references are left out, and so are sentences that only point to a figure. The other words are the authors'.
- Credit: the reader shows the citation, the link, the licence and the changes after each text. `book-build` refuses a CC BY text without them.

### The daily magazine

Issues `book.magazine-<date>` are made every day by `tools/magazine` and live in the branch `magazine`, not in the code.

| Source | Licence | Terms |
| --- | --- | --- |
| [Frontiers for Young Minds](https://kids.frontiersin.org), new articles | CC BY 4.0, checked on every page | as above |
| [VOA Learning English](https://learningenglish.voanews.com/p/6861.html), the articles of `tools/magazine/voa.tsv` | public domain | credit to learningenglish.voanews.com; texts of news agencies are not VOA's, so an article that names one is left out |
| [Global Voices](https://globalvoices.org/about/global-voices-attribution-policy/), twelve subjects without politics | CC BY 3.0 | the author, a link to the original and the licence; pictures have other owners and are left out |

- Changes: pictures, captions, lists and editors' notes are left out. The other words are the authors'.
- Credit: shown by the reader after each text; `book-build` refuses a text without it.
- Nobody at refl reads an issue before learners do. The filters are in `tools/magazine/magazine.py`, and the app says that the text is not reviewed.

## Word recordings

`content/audio/words/*.mp3` and the release `dictionary-audio-1` are spoken by [Kokoro v1.0](https://huggingface.co/hexgrad/Kokoro-82M) (weights: Apache-2.0), voice `af_heart`, through [kokoro-onnx](https://github.com/thewh1teagle/kokoro-onnx) (MIT). They are checked with [Whisper](https://github.com/openai/whisper) base.en and small.en (MIT) through [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) (Apache-2.0). None of these is shipped; only the recordings are.
