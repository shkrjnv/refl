//! End to end: the real content and the fixture readers compile to stable
//! bytes, their tokens link to the lexical bank, and a missing license record
//! stops the build (`docs/16-vocabulary-library-notes-graph.md`, §2).

use std::collections::BTreeSet;
use std::path::{Path, PathBuf};

use book_build::{Options, build, write, write_lock};
use refl_core::book::Book;
use refl_core::ids::LexemeId;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn unique(tag: &str) -> PathBuf {
    use std::sync::atomic::{AtomicU32, Ordering};
    static NEXT: AtomicU32 = AtomicU32::new(0);
    let n = NEXT.fetch_add(1, Ordering::Relaxed);
    std::env::temp_dir().join(format!("refl-book-build-{}-{n}-{tag}", std::process::id()))
}

fn content_bundle(dir: &Path, tag: &str) -> PathBuf {
    let out = content_build::build(&content_build::Options::new(dir)).unwrap();
    assert!(!out.report.has_errors(), "{}", out.report);
    let bundle = out.bundle.expect("bundle");
    let path = unique(tag).with_extension("json");
    std::fs::write(&path, content_build::to_bytes(&bundle)).unwrap();
    path
}

/// A copy of the content with every word reviewed in English: which words
/// reach the real bundle follows the review state, which tests do not read
/// (docs/02).
fn content_with_words() -> PathBuf {
    fn copy(from: &Path, to: &Path) {
        std::fs::create_dir_all(to).unwrap();
        for entry in std::fs::read_dir(from).unwrap() {
            let entry = entry.unwrap();
            let target = to.join(entry.file_name());
            if entry.file_type().unwrap().is_dir() {
                copy(&entry.path(), &target);
            } else {
                std::fs::copy(entry.path(), target).unwrap();
            }
        }
    }
    let root = unique("content");
    copy(&repo().join("content"), &root);
    let opts = content_build::Options::new(&root);
    let (content, diags) = content_build::load::load(&opts.content, &opts.nickel).unwrap();
    assert!(diags.is_empty(), "{diags:?}");
    let words = content_build::review::covered(&content)
        .into_iter()
        .filter(|c| c.lang == refl_core::value::Lang::En && c.key.starts_with("sense:"))
        .map(|c| c.key)
        .collect();
    content_build::ledger::mark_reviewed(
        &content,
        &opts.reviews,
        "test",
        refl_core::value::Lang::En,
        &content_build::ledger::Selection::Records(words),
    )
    .unwrap();
    root
}

fn options(bundle: &Path, tag: &str) -> Options {
    let root = repo();
    let mut opts = Options::new(root.join("tools/book-build/tests/fixtures/books"));
    opts.bundle = bundle.to_path_buf();
    opts.third_party = root.join("THIRD_PARTY.md");
    opts.content_license = root.join("content/LICENSE");
    opts.out = unique(tag).with_extension("out");
    opts
}

#[allow(clippy::assert_is_empty)]
#[test]
fn the_graded_readers_are_deterministic_and_linked() {
    let content = content_with_words();
    let bundle_path = content_bundle(&content, "linked");
    std::fs::remove_dir_all(&content).unwrap();
    let bundle: refl_core::bundle::Bundle =
        serde_json::from_slice(&std::fs::read(&bundle_path).unwrap()).unwrap();
    let senses: BTreeSet<LexemeId> = bundle
        .content
        .lexemes
        .iter()
        .flat_map(|lexeme| lexeme.senses.iter().map(|sense| sense.id.clone()))
        .collect();
    let mut opts = options(&bundle_path, "linked");
    opts.lock = unique("linked-lock").with_extension("lock");
    let first = build(&opts).unwrap();
    assert!(first.diagnostics.is_empty(), "{:?}", first.diagnostics);
    assert_eq!(first.compiled.len(), 3, "three graded readers");
    let compiled = first
        .compiled
        .iter()
        .find(|item| item.book.id.as_str() == "book.aesop-lion-mouse")
        .expect("the A1 reader");
    assert_eq!(compiled.book.level.as_str(), "A1");
    assert_eq!(compiled.book.version.len(), 64);
    assert!(compiled.book.version.bytes().all(|b| b.is_ascii_hexdigit()));
    assert!(!compiled.book.chapters.is_empty());
    let mut linked = 0;
    for item in &first.compiled {
        let slug = item.book.id.as_str().trim_start_matches("book.");
        for chapter in &item.book.chapters {
            assert!(chapter.id.starts_with(&format!("chapter.{slug}.")));
            for paragraph in &chapter.paragraphs {
                assert!(paragraph.id.starts_with(&format!("para.{slug}.")));
                for sentence in &paragraph.sentences {
                    // Readers keep the original punctuation in the sentence.
                    assert!(sentence.text.chars().next().is_some());
                    assert!(sentence.id.starts_with(&format!("sentence.{slug}.")));
                    for token in &sentence.tokens {
                        assert!(token.id.starts_with(&format!("token.{slug}.")));
                        if let Some(lexeme) = &token.lexeme_id {
                            linked += 1;
                            assert!(senses.contains(lexeme), "{}", lexeme);
                        }
                        for lexeme in &token.sense_ids {
                            assert!(senses.contains(lexeme), "{}", lexeme);
                        }
                    }
                }
            }
        }
    }
    assert!(linked > 0, "the readers link words to the starter bank");
    // Rebuilding the same sources gives the same bytes and version.
    write_lock(
        &opts,
        first
            .lock_update
            .as_deref()
            .expect("new books update the lock"),
    )
    .unwrap();
    let second = build(&opts).unwrap();
    assert!(second.diagnostics.is_empty(), "{:?}", second.diagnostics);
    assert!(second.lock_update.is_none(), "the lock is current");
    let second_lion = second
        .compiled
        .iter()
        .find(|item| item.book.id.as_str() == "book.aesop-lion-mouse")
        .expect("the A1 reader after a rebuild");
    assert_eq!(second_lion.bytes, compiled.bytes);
    assert_eq!(second_lion.book.version, compiled.book.version);
    // The asset round-trips as a Book with the same version.
    let parsed: Book = serde_json::from_slice(&compiled.bytes).unwrap();
    assert_eq!(&parsed, &compiled.book);
    write(&opts, &first.compiled).unwrap();
    let index: serde_json::Value =
        serde_json::from_slice(&std::fs::read(opts.out.join("index.json")).unwrap()).unwrap();
    assert_eq!(index["books"].as_array().unwrap().len(), 3);
    assert!(
        index["books"]
            .as_array()
            .unwrap()
            .iter()
            .any(|book| book["id"] == serde_json::json!("book.aesop-lion-mouse"))
    );
    let _ = std::fs::remove_file(&bundle_path);
}

#[test]
fn a_book_without_a_license_record_fails() {
    let bundle_path = content_bundle(&repo().join("content"), "license");
    let mut opts = options(&bundle_path, "license");
    opts.lock = unique("license-lock").with_extension("lock");
    let empty = unique("empty-third-party").with_extension("md");
    std::fs::write(&empty, "# no records\n").unwrap();
    opts.third_party = empty.clone();
    let output = build(&opts).unwrap();
    assert!(output.compiled.is_empty());
    assert!(
        output
            .diagnostics
            .iter()
            .any(|d| d.message.contains("THIRD_PARTY.md")),
        "{:?}",
        output.diagnostics
    );
    let _ = std::fs::remove_file(&empty);
    let _ = std::fs::remove_file(&bundle_path);
}

/// The committed web assets and the version lock are exactly what the current
/// sources compile to (`just books` regenerates both).
#[test]
fn committed_web_assets_and_lock_are_current() {
    let bundle_path = content_bundle(&repo().join("content"), "web");
    let mut opts = options(&bundle_path, "web");
    opts.books = repo().join("content/books");
    opts.lock = repo().join("content/book-versions.lock");
    let output = build(&opts).unwrap();
    assert!(output.diagnostics.is_empty(), "{:?}", output.diagnostics);
    assert!(
        output.lock_update.is_none(),
        "content/book-versions.lock is stale; run `just books`"
    );
    let web = repo().join("web/src/generated/books");
    for item in &output.compiled {
        let committed = std::fs::read(web.join(format!("{}.json", item.book.id))).unwrap();
        assert_eq!(
            committed, item.bytes,
            "{} is stale; run `just books`",
            item.book.id
        );
    }
    let index = std::fs::read(web.join("index.json")).unwrap();
    assert_eq!(
        index,
        book_build::index_bytes(&output.compiled),
        "web book index is stale; run `just books`"
    );
    let _ = std::fs::remove_file(&bundle_path);
}

#[test]
fn a_token_index_shift_requires_an_explicit_relock() {
    let bundle_path = content_bundle(&repo().join("content"), "relock");
    let mut opts = options(&bundle_path, "relock");
    opts.lock = unique("relock-lock").with_extension("lock");
    let first = build(&opts).unwrap();
    assert!(first.diagnostics.is_empty(), "{:?}", first.diagnostics);
    write_lock(&opts, first.lock_update.as_deref().unwrap()).unwrap();
    let mut lock =
        book_build::book_lock::Lock::parse(&std::fs::read_to_string(&opts.lock).unwrap()).unwrap();
    let entry = lock.entries().next().unwrap().clone();
    lock.insert(book_build::book_lock::LockEntry {
        token_index: "0".repeat(64),
        ..entry
    });
    write_lock(&opts, &lock.render()).unwrap();
    let blocked = build(&opts).unwrap();
    assert_eq!(blocked.compiled.len(), 3);
    assert!(
        blocked
            .diagnostics
            .iter()
            .any(|d| d.message.contains("token index changed")),
        "{:?}",
        blocked.diagnostics
    );
    assert!(blocked.lock_update.is_none());
    opts.relock = true;
    let relocked = build(&opts).unwrap();
    assert!(
        relocked.diagnostics.is_empty(),
        "{:?}",
        relocked.diagnostics
    );
    assert!(relocked.lock_update.is_some());
    let _ = std::fs::remove_file(&bundle_path);
}
