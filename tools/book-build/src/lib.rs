//! The graded-reader compiler (`docs/16-vocabulary-library-notes-graph.md`,
//! §2). It reads a canonical `source.md` (or a legacy Nickel manifest)
//! and its text files, checks the license, level and structure, and writes one
//! immutable JSON asset per book. The output depends only on the inputs: the
//! same sources give the same bytes and the same `version`.

pub mod book_lock;

use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Write as _;
use std::path::{Component, Path, PathBuf};
use std::process::Command;

use refl_core::book::{
    Book, BookChapter, BookParagraph, BookSentence, BookToken, ChapterCredit, ChapterQuestion,
};
use refl_core::bundle::Bundle;
use refl_core::content::Lexeme;
use refl_core::ids::{BookId, KcId, LexemeId};
use refl_core::subject::LevelKey;
use refl_core::value::{Lang, Localized};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};

/// Inputs of one build.
#[derive(Debug, Clone)]
pub struct Options {
    /// Directory with one subdirectory per book, each holding `book.ncl`.
    pub books: PathBuf,
    /// Output directory for `<book-id>.json` and `index.json`.
    pub out: PathBuf,
    /// The built content bundle, which supplies the lexeme bank.
    pub bundle: PathBuf,
    /// Repository `THIRD_PARTY.md` with a record for every book.
    pub third_party: PathBuf,
    /// `content/LICENSE` with the graded-reader terms.
    pub content_license: PathBuf,
    /// The `nickel` executable.
    pub nickel: PathBuf,
    /// `content/book-versions.lock`; a missing file is an empty lock.
    pub lock: PathBuf,
    /// The lock must not change; a build that would update it fails.
    pub locked: bool,
    /// Explicitly record token-index changes instead of failing.
    pub relock: bool,
    /// Optional generated-assets directory for the web client.
    pub web_out: Option<PathBuf>,
}

impl Options {
    pub fn new(books: impl Into<PathBuf>) -> Self {
        let books = books.into();
        let root = books
            .parent()
            .and_then(Path::parent)
            .unwrap_or(Path::new("."))
            .to_path_buf();
        Self {
            out: root.join("target/books"),
            bundle: root.join("target/bundle.json"),
            third_party: root.join("THIRD_PARTY.md"),
            content_license: root.join("content/LICENSE"),
            lock: root.join("content/book-versions.lock"),
            locked: false,
            relock: false,
            web_out: None,
            books,
            nickel: PathBuf::from("nickel"),
        }
    }
}

/// A book source as authored. Titles may be partial in the manifest; the
/// compiler requires uz, ru and en before publishing.
#[derive(Debug, Clone, Deserialize)]
pub struct BookSource {
    pub id: String,
    pub title: Localized,
    pub level: String,
    pub license: String,
    pub source: String,
    pub chapters: Vec<ChapterSource>,
}

#[derive(Debug, Clone, Deserialize)]
pub struct ChapterSource {
    #[serde(default)]
    pub id: Option<String>,
    pub title: Localized,
    #[serde(default)]
    pub text: Option<String>,
    #[serde(default)]
    pub file: Option<String>,
    #[serde(default)]
    pub questions: Vec<ChapterQuestion>,
    #[serde(default)]
    pub credit: Option<ChapterCredit>,
}

/// One compiled book plus its byte digest.
#[derive(Debug, Clone)]
pub struct Compiled {
    pub book: Book,
    pub bytes: Vec<u8>,
    pub digest: String,
}

/// A build problem; all problems are collected before anything is written.
#[derive(Debug, Clone)]
pub struct Diagnostic {
    pub book: Option<String>,
    pub message: String,
}

impl Diagnostic {
    fn book(id: &str, message: impl Into<String>) -> Self {
        Self {
            book: Some(id.to_owned()),
            message: message.into(),
        }
    }

    fn global(message: impl Into<String>) -> Self {
        Self {
            book: None,
            message: message.into(),
        }
    }
}

impl core::fmt::Display for Diagnostic {
    fn fmt(&self, f: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        match &self.book {
            Some(id) => write!(f, "{id}: {}", self.message),
            None => f.write_str(&self.message),
        }
    }
}

/// Metadata of one published asset, the shape the active bundle will carry
/// in stage 4.3.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct BookMeta {
    pub id: BookId,
    pub version: String,
    pub bytes: u64,
    pub digest: String,
    pub level: LevelKey,
    pub title: Localized,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct BookIndex {
    pub books: Vec<BookMeta>,
}

/// One build result. `lock_update` is the new lock text when the build added
/// a book or recorded a version change; the caller writes it unless locked.
#[derive(Debug)]
pub struct BuildOutput {
    pub compiled: Vec<Compiled>,
    pub diagnostics: Vec<Diagnostic>,
    pub lock_update: Option<String>,
}

impl BuildOutput {
    fn rejected(diagnostics: Vec<Diagnostic>) -> Self {
        Self {
            compiled: Vec::new(),
            diagnostics,
            lock_update: None,
        }
    }
}

/// Runs the whole build, writing nothing itself (the caller prints and
/// decides). Missing bundle or license files become diagnostics.
///
/// # Errors
/// The books directory cannot be read.
/// The build is one pass over the sources plus a lock check, kept together.
#[allow(clippy::too_many_lines)]
pub fn build(opts: &Options) -> std::io::Result<BuildOutput> {
    let bundle = match std::fs::read_to_string(&opts.bundle) {
        Ok(json) => match serde_json::from_str::<Bundle>(&json) {
            Ok(bundle) => bundle,
            Err(error) => {
                return Ok(BuildOutput::rejected(vec![Diagnostic::global(format!(
                    "{}: invalid bundle: {error}",
                    opts.bundle.display()
                ))]));
            }
        },
        Err(error) => {
            return Ok(BuildOutput::rejected(vec![Diagnostic::global(format!(
                "{}: {error}; run `just content` first",
                opts.bundle.display()
            ))]));
        }
    };
    let third_party = std::fs::read_to_string(&opts.third_party).unwrap_or_default();
    let content_license = std::fs::read_to_string(&opts.content_license).unwrap_or_default();
    let index = LexemeIndex::of(&bundle);
    let mut compiled = Vec::new();
    let mut diagnostics = Vec::new();
    let mut seen = BTreeSet::new();
    let mut dirs: Vec<PathBuf> = std::fs::read_dir(&opts.books)?
        .filter_map(Result::ok)
        .map(|entry| entry.path())
        .filter(|path| path.is_dir())
        .collect();
    dirs.sort();
    for dir in dirs {
        let markdown = dir.join("source.md");
        let manifest = dir.join("book.ncl");
        if !markdown.is_file() && !manifest.is_file() {
            continue;
        }
        if markdown.is_file() && manifest.is_file() {
            diagnostics.push(Diagnostic::global(format!(
                "{}: has both source.md and book.ncl; keep one source",
                dir.display()
            )));
            continue;
        }
        let (source, en_only) = if markdown.is_file() {
            let text = match std::fs::read_to_string(&markdown) {
                Ok(text) => text,
                Err(error) => {
                    diagnostics.push(Diagnostic::global(format!(
                        "{}: {error}",
                        markdown.display()
                    )));
                    continue;
                }
            };
            let id = frontmatter_id(&text).unwrap_or_else(|| {
                format!(
                    "book.{}",
                    dir.file_name()
                        .and_then(|name| name.to_str())
                        .unwrap_or("untitled")
                )
            });
            match parse_source_md(&id, &text) {
                Ok(source) => (source, true),
                Err(message) => {
                    diagnostics.push(Diagnostic::book(&id, message));
                    continue;
                }
            }
        } else {
            let json = match nickel_export(&opts.nickel, &manifest) {
                Ok(json) => json,
                Err(message) => {
                    diagnostics.push(Diagnostic::global(format!(
                        "{}: {message}",
                        manifest.display()
                    )));
                    continue;
                }
            };
            match serde_json::from_str::<BookSource>(&json) {
                Ok(source) => (source, false),
                Err(error) => {
                    diagnostics.push(Diagnostic::global(format!(
                        "{}: {error}",
                        manifest.display()
                    )));
                    continue;
                }
            }
        };
        if !seen.insert(source.id.clone()) {
            diagnostics.push(Diagnostic::book(
                &source.id,
                "book id is defined by more than one directory",
            ));
            continue;
        }
        if let Err(message) = check_license(
            &source.id,
            &source.license,
            &source.source,
            &third_party,
            &content_license,
        ) {
            diagnostics.push(Diagnostic::book(&source.id, message));
            continue;
        }
        match compile_book(&source, &dir, &index, en_only) {
            Ok(book) => {
                let bytes = book_bytes(&book);
                let digest = hex(&Sha256::digest(&bytes));
                compiled.push(Compiled {
                    book,
                    bytes,
                    digest,
                });
            }
            Err(messages) => {
                for message in messages {
                    diagnostics.push(Diagnostic::book(&source.id, message));
                }
            }
        }
    }
    let lock_update = if diagnostics.is_empty() {
        check_lock(opts, &compiled, &mut diagnostics)
    } else {
        None
    };
    Ok(BuildOutput {
        compiled,
        diagnostics,
        lock_update,
    })
}

fn check_lock(
    opts: &Options,
    compiled: &[Compiled],
    diagnostics: &mut Vec<Diagnostic>,
) -> Option<String> {
    let text = std::fs::read_to_string(&opts.lock).unwrap_or_default();
    let mut lock = match book_lock::Lock::parse(&text) {
        Ok(lock) => lock,
        Err(message) => {
            diagnostics.push(Diagnostic::global(format!(
                "{}: {message}",
                opts.lock.display()
            )));
            return None;
        }
    };
    let mut changed = false;
    for item in compiled {
        let token_index = book_lock::token_index(&item.book);
        match lock.get(&item.book.id) {
            None => {
                lock.insert(book_lock::LockEntry {
                    book: item.book.id.clone(),
                    version: item.book.version.clone(),
                    token_index,
                });
                changed = true;
            }
            Some(previous) if previous.token_index != token_index => {
                if opts.relock {
                    lock.insert(book_lock::LockEntry {
                        book: item.book.id.clone(),
                        version: item.book.version.clone(),
                        token_index,
                    });
                    changed = true;
                } else {
                    diagnostics.push(Diagnostic::book(
                        item.book.id.as_str(),
                        "token index changed; book marks would point at different words. Run `just book-relock` if this is intentional",
                    ));
                }
            }
            Some(previous) if previous.version != item.book.version => {
                lock.insert(book_lock::LockEntry {
                    book: item.book.id.clone(),
                    version: item.book.version.clone(),
                    token_index,
                });
                changed = true;
            }
            Some(_) => {}
        }
    }
    if !changed {
        return None;
    }
    let rendered = lock.render();
    if opts.locked {
        diagnostics.push(Diagnostic::global(format!(
            "{} is outdated; run `just books` and commit it",
            opts.lock.display()
        )));
        None
    } else {
        Some(rendered)
    }
}

/// The `id` in a Markdown frontmatter, for diagnostics before the whole
/// source parses.
fn split_frontmatter(text: &str) -> Result<(BTreeMap<String, String>, String), String> {
    let normalized = text.replace("\r\n", "\n");
    let rest = normalized
        .strip_prefix("---\n")
        .ok_or_else(|| "source.md must start with YAML frontmatter (`---`)".to_owned())?;
    let end = rest
        .find("\n---")
        .ok_or_else(|| "source.md frontmatter has no closing `---`".to_owned())?;
    let front = &rest[..end];
    let body = rest[end + 4..].trim_start_matches('\n');
    let mut fields = BTreeMap::new();
    for line in front.lines() {
        let line = line.trim();
        if line.is_empty() || line.starts_with('#') {
            continue;
        }
        let (key, value) = line
            .split_once(':')
            .ok_or_else(|| format!("frontmatter line `{line}` is not `key: value`"))?;
        fields.insert(key.trim().to_owned(), unquote(value.trim()));
    }
    Ok((fields, body.to_owned()))
}

fn unquote(value: &str) -> String {
    let value = value.trim();
    if value.len() >= 2 && value.starts_with('"') && value.ends_with('"') {
        let mut out = String::new();
        let mut escaped = false;
        for ch in value[1..value.len() - 1].chars() {
            if escaped {
                out.push(match ch {
                    'n' => '\n',
                    't' => '\t',
                    other => other,
                });
                escaped = false;
            } else if ch == '\\' {
                escaped = true;
            } else {
                out.push(ch);
            }
        }
        out
    } else {
        value.to_owned()
    }
}

fn parse_source_md(fallback_id: &str, text: &str) -> Result<BookSource, String> {
    let (fields, body) = split_frontmatter(text)?;
    let id = fields
        .get("id")
        .filter(|value| !value.is_empty())
        .cloned()
        .unwrap_or_else(|| fallback_id.to_owned());
    let title = fields
        .get("title")
        .filter(|value| !value.trim().is_empty())
        .cloned()
        .ok_or("source.md frontmatter has no title")?;
    let level = fields
        .get("level")
        .filter(|value| !value.trim().is_empty())
        .cloned()
        .ok_or("source.md frontmatter has no level")?;
    let license = fields
        .get("license")
        .filter(|value| !value.trim().is_empty())
        .cloned()
        .ok_or("source.md frontmatter has no license")?;
    let source = fields
        .get("source")
        .filter(|value| !value.trim().is_empty())
        .cloned()
        .ok_or("source.md frontmatter has no source")?;
    let author = fields.get("author").cloned().unwrap_or_default();
    let source_text = if author.trim().is_empty() {
        source
    } else {
        format!("{author} — {source}")
    };
    let chapters = markdown_chapters(&body, &title)?;
    Ok(BookSource {
        id,
        title: Localized {
            uz: None,
            ru: None,
            en: Some(title),
        },
        level,
        license,
        source: source_text,
        chapters,
    })
}

fn markdown_chapters(body: &str, book_title: &str) -> Result<Vec<ChapterSource>, String> {
    let mut chapters: Vec<(String, Vec<String>)> = Vec::new();
    let mut current: Option<(String, Vec<String>)> = None;
    let mut preamble: Vec<String> = Vec::new();
    let mut paragraph: Vec<String> = Vec::new();
    let flush_paragraph = |paragraph: &mut Vec<String>,
                           current: &mut Option<(String, Vec<String>)>,
                           preamble: &mut Vec<String>| {
        if paragraph.is_empty() {
            return;
        }
        let text = strip_markdown_inline(&paragraph.join(" "));
        paragraph.clear();
        if text.is_empty() {
            return;
        }
        if let Some((_, paragraphs)) = current {
            paragraphs.push(text);
        } else {
            preamble.push(text);
        }
    };
    for line in body.lines() {
        let trimmed = line.trim();
        if let Some(heading) = trimmed.strip_prefix('#') {
            flush_paragraph(&mut paragraph, &mut current, &mut preamble);
            if let Some(chapter) = current.take() {
                if chapter.1.is_empty() {
                    return Err(format!("chapter `{}` has no text", chapter.0));
                }
                chapters.push(chapter);
            }
            let heading = strip_markdown_inline(heading.trim_start_matches('#').trim());
            if heading.is_empty() {
                continue;
            }
            if chapters.is_empty() && current.is_none() && !preamble.is_empty() {
                chapters.push(("Beginning".into(), std::mem::take(&mut preamble)));
            }
            current = Some((heading, Vec::new()));
        } else if trimmed.is_empty() {
            flush_paragraph(&mut paragraph, &mut current, &mut preamble);
        } else {
            paragraph.push(trimmed.to_owned());
        }
    }
    flush_paragraph(&mut paragraph, &mut current, &mut preamble);
    if let Some(chapter) = current.take() {
        if chapter.1.is_empty() {
            return Err(format!("chapter `{}` has no text", chapter.0));
        }
        chapters.push(chapter);
    } else if chapters.is_empty() && !preamble.is_empty() {
        chapters.push((book_title.to_owned(), std::mem::take(&mut preamble)));
    }
    if chapters.is_empty() {
        return Err("source.md has no chapter text".into());
    }
    Ok(chapters
        .into_iter()
        .map(|(title, paragraphs)| ChapterSource {
            credit: None,
            id: None,
            title: Localized {
                uz: None,
                ru: None,
                en: Some(title),
            },
            text: Some(paragraphs.join("\n\n")),
            file: None,
            questions: Vec::new(),
        })
        .collect())
}
fn strip_markdown_inline(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    let mut chars = text.chars().peekable();
    let mut in_link_text = false;
    let mut skip_url = false;
    while let Some(ch) = chars.next() {
        match ch {
            '[' if !skip_url => in_link_text = true,
            ']' if in_link_text => {
                if chars.peek() == Some(&'(') {
                    skip_url = true;
                }
                in_link_text = false;
            }
            ')' if skip_url => skip_url = false,
            '*' | '_' | '`' | '#' if !in_link_text && !skip_url => {}
            '<' if !skip_url => {
                for next in chars.by_ref() {
                    if next == '>' {
                        break;
                    }
                }
            }
            other if !skip_url => out.push(other),
            _ => {}
        }
    }
    out.split_whitespace().collect::<Vec<_>>().join(" ")
}

fn frontmatter_id(text: &str) -> Option<String> {
    split_frontmatter(text).ok()?.0.get("id").cloned()
}

/// Writes the compiled books and `index.json`.
///
/// # Errors
/// The output directory or a file cannot be written.
///
/// # Panics
/// Never: the index always serializes.
pub fn write(opts: &Options, compiled: &[Compiled]) -> std::io::Result<()> {
    write_assets(&opts.out, compiled)?;
    if let Some(web_out) = &opts.web_out {
        write_assets(web_out, compiled)?;
    }
    Ok(())
}

fn write_assets(dir: &Path, compiled: &[Compiled]) -> std::io::Result<()> {
    std::fs::create_dir_all(dir)?;
    for item in compiled {
        std::fs::write(dir.join(format!("{}.json", item.book.id)), &item.bytes)?;
    }
    std::fs::write(dir.join("index.json"), index_bytes(compiled))
}

/// Writes the new `book-versions.lock`.
///
/// # Errors
/// The lock file cannot be written.
pub fn write_lock(opts: &Options, text: &str) -> std::io::Result<()> {
    if let Some(parent) = opts.lock.parent() {
        std::fs::create_dir_all(parent)?;
    }
    std::fs::write(&opts.lock, text)
}

/// The catalog bytes used by both the server asset and the web build.
///
/// # Panics
/// Never: the index always serializes.
#[must_use]
pub fn index_bytes(compiled: &[Compiled]) -> Vec<u8> {
    let index = BookIndex {
        books: compiled
            .iter()
            .map(|item| BookMeta {
                id: item.book.id.clone(),
                version: item.book.version.clone(),
                bytes: u64::try_from(item.bytes.len()).unwrap_or(u64::MAX),
                digest: item.digest.clone(),
                level: item.book.level.clone(),
                title: item.book.title.clone(),
            })
            .collect(),
    };
    let mut json = serde_json::to_vec(&index).expect("book index serializes");
    json.push(b'\n');
    json
}
/// The canonical asset bytes: compact JSON plus a trailing newline.
///
/// # Panics
/// Never: book types always serialize.
pub fn book_bytes(book: &Book) -> Vec<u8> {
    let mut bytes = serde_json::to_vec(book).expect("book serializes");
    bytes.push(b'\n');
    bytes
}

/// SHA-256 that goes into `version` and into every book-mark event. It is
/// computed over the book with an empty `version` field, so it cannot depend
/// on itself.
///
/// # Panics
/// Never: book types always serialize.
pub fn book_version(book: &Book) -> String {
    let mut copy = book.clone();
    copy.version = String::new();
    let json = serde_json::to_vec(&copy).expect("book serializes");
    hex(&Sha256::digest(json))
}

fn hex(bytes: &[u8]) -> String {
    bytes.iter().fold(String::new(), |mut out, byte| {
        let _ = write!(out, "{byte:02x}");
        out
    })
}

fn nickel_export(nickel: &Path, path: &Path) -> Result<String, String> {
    let out = Command::new(nickel)
        .arg("export")
        .arg("--format")
        .arg("json")
        .arg(path)
        .output()
        .map_err(|error| format!("cannot run {}: {error}", nickel.display()))?;
    if out.status.success() {
        String::from_utf8(out.stdout)
            .map_err(|error| format!("nickel output is not UTF-8: {error}"))
    } else {
        Err(String::from_utf8_lossy(&out.stderr).trim_end().to_owned())
    }
}

/// Licenses that may be mixed into the closed content set. Copyleft
/// licenses are deliberately absent: the spec forbids mixing them with
/// closed content without relicensing the whole derivative.
fn license_allowed(license: &str) -> bool {
    matches!(
        license.to_ascii_lowercase().as_str(),
        "original" | "public-domain" | "public domain" | "cc0" | "cc0-1.0" | "cc-by" | "cc-by-4.0"
    )
}

/// The name a book has in the license files. Issues of the magazine come out
/// every day and share one record (docs/16, «Журнал»).
fn record_id(id: &str) -> &str {
    if id.starts_with("book.magazine-") {
        "book.magazine-"
    } else {
        id
    }
}

/// A book is publishable only when its license is known, its source is
/// named, and both license files carry its record.
fn check_license(
    id: &str,
    license: &str,
    source: &str,
    third_party: &str,
    content_license: &str,
) -> Result<(), String> {
    if license.trim().is_empty() {
        return Err("license is required".into());
    }
    if !license_allowed(license) {
        return Err(format!(
            "license `{license}` is unknown or copyleft; use original, public-domain, cc0 or cc-by"
        ));
    }
    if source.trim().is_empty() {
        return Err("source is required".into());
    }
    let record = record_id(id);
    if !third_party.contains(record) {
        return Err(format!(
            "THIRD_PARTY.md has no record for `{record}`; add what the book is, where it comes from and its license"
        ));
    }
    if !content_license.contains(record) {
        return Err(format!(
            "content/LICENSE does not name `{record}`; add the graded-reader terms"
        ));
    }
    Ok(())
}

fn level_allowed(level: &str) -> bool {
    matches!(level, "A1" | "A2" | "B1" | "B2" | "C1")
}

fn require_localized(value: &Localized, what: &str, en_only: bool, out: &mut Vec<String>) {
    let languages: &[(Lang, &str)] = if en_only {
        &[(Lang::En, "en")]
    } else {
        &[(Lang::En, "en"), (Lang::Ru, "ru"), (Lang::Uz, "uz")]
    };
    for &(lang, key) in languages {
        if value.get(lang).is_none_or(str::is_empty) {
            out.push(format!("{what}: title in {key} is missing"));
        }
    }
}

/// The identifier stem inside deterministic ids: `book.first-day` becomes
/// `first-day`.
fn slug(id: &str) -> &str {
    id.strip_prefix("book.").unwrap_or(id)
}

/// Paragraphs are separated by blank lines; newlines inside a paragraph are
/// soft wraps, not sentence breaks.
pub fn paragraph_texts(text: &str) -> Vec<String> {
    let normalized = text.replace("\r\n", "\n").replace('\r', "\n");
    let mut out = Vec::new();
    let mut lines: Vec<&str> = Vec::new();
    let flush = |lines: &mut Vec<&str>, out: &mut Vec<String>| {
        if lines.is_empty() {
            return;
        }
        let paragraph = lines
            .iter()
            .flat_map(|line| line.split_whitespace())
            .collect::<Vec<_>>()
            .join(" ");
        lines.clear();
        if !paragraph.is_empty() {
            out.push(paragraph);
        }
    };
    for line in normalized.lines() {
        if line.trim().is_empty() {
            flush(&mut lines, &mut out);
        } else {
            lines.push(line);
        }
    }
    flush(&mut lines, &mut out);
    out
}

/// Sentences end at `.`, `!` or `?`, keeping closing quotes and repeated
/// terminators. Whitespace after the terminator is not part of the sentence.
pub fn sentence_texts(paragraph: &str) -> Vec<String> {
    let mut out = Vec::new();
    let mut chars = paragraph.char_indices().peekable();
    let mut start = 0;
    while let Some((i, c)) = chars.next() {
        if !matches!(c, '.' | '!' | '?') {
            continue;
        }
        let mut end = i + c.len_utf8();
        while let Some(&(j, next)) = chars.peek() {
            if matches!(next, '"' | '\'' | '”' | '’' | '!' | '?') {
                end = j + next.len_utf8();
                chars.next();
            } else {
                break;
            }
        }
        if chars.peek().is_some_and(|(_, next)| next.is_whitespace()) {
            let sentence = paragraph[start..end].trim();
            if !sentence.is_empty() {
                out.push(sentence.to_owned());
            }
            while chars.peek().is_some_and(|(_, next)| next.is_whitespace()) {
                chars.next();
            }
            start = chars.peek().map_or(paragraph.len(), |(j, _)| *j);
        }
    }
    let rest = paragraph[start..].trim();
    if !rest.is_empty() {
        out.push(rest.to_owned());
    }
    out
}

struct LexemeIndex {
    /// Form (lemma or inflection, lowercased) → candidate lexeme indices.
    by_form: BTreeMap<String, BTreeSet<usize>>,
    lexemes: Vec<Lexeme>,
}

impl LexemeIndex {
    fn of(bundle: &Bundle) -> Self {
        let mut lexemes = bundle.content.lexemes.clone();
        lexemes.sort_by(|left, right| left.id.cmp(&right.id));
        let mut by_form: BTreeMap<String, BTreeSet<usize>> = BTreeMap::new();
        for (index, lexeme) in lexemes.iter().enumerate() {
            let mut forms = BTreeSet::new();
            forms.insert(lexeme.lemma.to_ascii_lowercase());
            forms.extend(lexeme.forms.iter().map(|form| form.to_ascii_lowercase()));
            for form in forms {
                by_form.entry(form).or_default().insert(index);
            }
        }
        Self { by_form, lexemes }
    }

    fn link(&self, word: &str) -> (Option<LexemeId>, Vec<LexemeId>, Vec<KcId>, String) {
        let candidates = self.by_form.get(word).cloned().unwrap_or_default();
        let mut senses = BTreeSet::new();
        let mut kcs = BTreeSet::new();
        let mut lemma = None;
        for index in &candidates {
            let lexeme = &self.lexemes[*index];
            if candidates.len() == 1 {
                lemma = Some(lexeme.lemma.clone());
            }
            senses.extend(lexeme.senses.iter().map(|sense| sense.id.clone()));
            kcs.extend(lexeme.kc_ids.iter().cloned());
        }
        let senses: Vec<LexemeId> = senses.into_iter().collect();
        let (lexeme_id, sense_ids) = if senses.len() == 1 {
            (Some(senses[0].clone()), Vec::new())
        } else {
            (None, senses)
        };
        (
            lexeme_id,
            sense_ids,
            kcs.into_iter().collect(),
            lemma.unwrap_or_else(|| word.to_owned()),
        )
    }
}

fn safe_file(root: &Path, file: &str) -> Result<PathBuf, String> {
    let path = Path::new(file);
    if path.is_absolute()
        || path
            .components()
            .any(|c| !matches!(c, Component::Normal(_) | Component::CurDir))
    {
        return Err(format!(
            "chapter file `{file}` must stay inside the book directory"
        ));
    }
    Ok(root.join(path))
}

/// Compiles one parsed manifest with the bundle's lexeme bank. `root`
/// resolves chapter files.
///
/// # Errors
/// Every problem with the manifest, chapter files and token linking,
/// collected instead of stopping at the first.
pub fn compile_source(
    source: &BookSource,
    root: &Path,
    bundle: &Bundle,
) -> Result<Book, Vec<String>> {
    compile_book(source, root, &LexemeIndex::of(bundle), false)
}

fn compile_book(
    source: &BookSource,
    root: &Path,
    index: &LexemeIndex,
    en_only: bool,
) -> Result<Book, Vec<String>> {
    let mut errors = Vec::new();
    if !source.id.starts_with("book.") || BookId::new(&source.id).is_none() {
        errors.push(format!(
            "id `{}` must be a slug starting with `book.`",
            source.id
        ));
    }
    if !level_allowed(&source.level) {
        errors.push(format!(
            "level `{}` must be A1, A2, B1, B2 or C1",
            source.level
        ));
    }
    require_localized(&source.title, "book", en_only, &mut errors);
    if source.chapters.is_empty() {
        errors.push("a book needs at least one chapter".into());
    }
    let book_slug = slug(&source.id).to_owned();
    let mut chapters = Vec::new();
    for (c, chapter) in source.chapters.iter().enumerate() {
        let number = c + 1;
        let generated = format!("chapter.{book_slug}.{number}");
        if chapter.id.as_deref().is_some_and(|id| id != generated) {
            errors.push(format!(
                "chapter id `{}` must be `{generated}`",
                chapter.id.as_deref().unwrap_or_default()
            ));
        }
        require_localized(&chapter.title, &generated, en_only, &mut errors);
        let text = match (&chapter.text, &chapter.file) {
            (Some(text), None) if !text.trim().is_empty() => text.clone(),
            (None, Some(file)) => {
                let path = match safe_file(root, file) {
                    Ok(path) => path,
                    Err(message) => {
                        errors.push(message);
                        continue;
                    }
                };
                match std::fs::read_to_string(&path) {
                    Ok(text) => text,
                    Err(error) => {
                        errors.push(format!("chapter file `{file}`: {error}"));
                        continue;
                    }
                }
            }
            (Some(_), Some(_)) => {
                errors.push(format!("{generated}: give either text or file, not both"));
                continue;
            }
            _ => {
                errors.push(format!("{generated}: chapter text is empty"));
                continue;
            }
        };
        check_questions(&generated, &chapter.questions, &mut errors);
        check_credit(
            &generated,
            &source.license,
            chapter.credit.as_ref(),
            &mut errors,
        );
        let mut built = build_chapter(
            &book_slug,
            number,
            chapter.title.clone(),
            &text,
            index,
            &mut errors,
        );
        built.questions.clone_from(&chapter.questions);
        built.credit.clone_from(&chapter.credit);
        chapters.push(built);
    }
    if !errors.is_empty() {
        return Err(errors);
    }
    let mut book = Book {
        id: BookId::new(source.id.clone()).expect("validated slug"),
        version: String::new(),
        title: source.title.clone(),
        level: LevelKey::new(source.level.clone()).expect("validated level"),
        license: source.license.clone(),
        source: source.source.clone(),
        chapters,
    };
    book.version = book_version(&book);
    Ok(book)
}

fn build_chapter(
    book: &str,
    number: usize,
    title: Localized,
    text: &str,
    index: &LexemeIndex,
    errors: &mut Vec<String>,
) -> BookChapter {
    let chapter_id = format!("chapter.{book}.{number}");
    let paragraphs = paragraph_texts(text);
    if paragraphs.is_empty() {
        errors.push(format!("{chapter_id}: chapter text is empty"));
    }
    let mut built = Vec::with_capacity(paragraphs.len());
    for (p, paragraph) in paragraphs.iter().enumerate() {
        let paragraph_number = p + 1;
        let paragraph_id = format!("para.{book}.{number}.{paragraph_number}");
        let (heading, paragraph) = paragraph
            .strip_prefix("## ")
            .map_or((false, paragraph.as_str()), |title| (true, title));
        let sentences = sentence_texts(paragraph);
        if sentences.is_empty() {
            errors.push(format!("{paragraph_id}: paragraph has no sentences"));
        }
        let mut built_sentences = Vec::with_capacity(sentences.len());
        for (s, sentence) in sentences.iter().enumerate() {
            let sentence_number = s + 1;
            let sentence_id =
                format!("sentence.{book}.{number}.{paragraph_number}.{sentence_number}");
            let words: Vec<&str> = content_build::word_spans(sentence).collect();
            if words.is_empty() {
                errors.push(format!("{sentence_id}: sentence has no word tokens"));
                continue;
            }
            let mut tokens = Vec::with_capacity(words.len());
            for (t, word) in words.iter().enumerate() {
                let token_number = t + 1;
                let lookup = word.to_ascii_lowercase();
                let (lexeme_id, sense_ids, kc_ids, lemma) = index.link(&lookup);
                tokens.push(BookToken {
                    id: format!(
                        "token.{book}.{number}.{paragraph_number}.{sentence_number}.{token_number}"
                    ),
                    text: (*word).to_owned(),
                    lemma,
                    lexeme_id,
                    sense_ids,
                    kc_ids,
                });
            }
            built_sentences.push(BookSentence {
                id: sentence_id,
                text: sentence.clone(),
                tokens,
            });
        }
        built.push(BookParagraph {
            id: paragraph_id,
            heading,
            sentences: built_sentences,
        });
    }
    BookChapter {
        id: chapter_id,
        title,
        paragraphs: built,
        questions: Vec::new(),
        credit: None,
    }
}

/// A text under an attribution licence names its author, link, licence and
/// changes; a text of ours has nobody to credit.
fn check_credit(
    chapter: &str,
    license: &str,
    credit: Option<&ChapterCredit>,
    errors: &mut Vec<String>,
) {
    let needed = license.to_ascii_lowercase().starts_with("cc-by");
    match credit {
        None if needed => errors.push(format!("{chapter}: a {license} text needs `credit`")),
        Some(credit) => {
            for (field, value) in [
                ("text", &credit.text),
                ("license", &credit.license),
                ("changes", &credit.changes),
            ] {
                if value.trim().is_empty() {
                    errors.push(format!("{chapter}: credit.{field} is empty"));
                }
            }
            for (field, value) in [("url", &credit.url), ("license_url", &credit.license_url)] {
                if !value.starts_with("https://") {
                    errors.push(format!("{chapter}: credit.{field} must be an https link"));
                }
            }
        }
        None => {}
    }
}

/// Every question has an answer and two or three different wrong ones.
fn check_questions(chapter: &str, questions: &[ChapterQuestion], errors: &mut Vec<String>) {
    let mut prompts = BTreeSet::new();
    for question in questions {
        let prompt = question.prompt.trim();
        if prompt.is_empty() || !prompts.insert(prompt) {
            errors.push(format!(
                "{chapter}: question `{prompt}` is empty or repeated"
            ));
        }
        if !(2..=3).contains(&question.wrong.len()) {
            errors.push(format!(
                "{chapter}: question `{prompt}` needs 2 or 3 wrong answers"
            ));
        }
        let mut options = BTreeSet::new();
        for option in question.wrong.iter().chain([&question.answer]) {
            if option.trim().is_empty() || !options.insert(option.trim()) {
                errors.push(format!(
                    "{chapter}: question `{prompt}` has an empty or repeated answer"
                ));
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use refl_core::content::{LangReviews, LexemePos, LexemeSense};
    use std::collections::BTreeMap;

    fn localized(en: &str) -> Localized {
        Localized {
            uz: Some(en.into()),
            ru: Some(en.into()),
            en: Some(en.into()),
        }
    }

    fn lexeme(id: &str, sense: &str, form: &str) -> Lexeme {
        Lexeme {
            id: LexemeId::new(id).unwrap(),
            lemma: form.into(),
            pos: LexemePos::Noun,
            frequency_rank: 10,
            level: LevelKey::new("A1").unwrap(),
            forms: vec![format!("{form}s")],
            senses: vec![LexemeSense {
                id: LexemeId::new(sense).unwrap(),
                definition_en: "a test word".into(),
                gloss_uz: String::new(),
                gloss_ru: String::new(),
                examples: Vec::new(),
                collocations: Vec::new(),
                ipa_uk: String::new(),
                ipa_us: String::new(),
                sentences: Vec::new(),
                audio_key: None,
                review: LangReviews::default(),
            }],
            kc_ids: vec![KcId::new("en.gram.article.a-an-sound").unwrap()],
            source: "test".into(),
            license: "original".into(),
            review: LangReviews::default(),
        }
    }

    fn index() -> LexemeIndex {
        let lexemes = vec![lexeme("en.lex.cat", "en.lex.cat.animal", "cat")];
        let by_form = BTreeMap::from([
            ("cat".to_owned(), BTreeSet::from([0usize])),
            ("cats".to_owned(), BTreeSet::from([0usize])),
        ]);
        LexemeIndex { by_form, lexemes }
    }

    #[test]
    fn paragraphs_and_sentences_are_deterministic() {
        let paragraphs = paragraph_texts("One line\r\ncontinues here.\n\nSecond paragraph!\n");
        assert_eq!(
            paragraphs,
            vec!["One line continues here.", "Second paragraph!"]
        );
        assert_eq!(
            sentence_texts("He said, \"Come in.\" Then he left. Ok?"),
            vec!["He said, \"Come in.\"", "Then he left.", "Ok?"]
        );
    }

    #[test]
    fn a_cc_by_text_names_its_author() {
        assert_eq!(record_id("book.magazine-2026-12-26"), "book.magazine-");
        assert_eq!(record_id("book.big-ideas"), "book.big-ideas");
        let problems = |license: &str, credit: Option<&ChapterCredit>| {
            let mut errors = Vec::new();
            check_credit("chapter.x.1", license, credit, &mut errors);
            errors
        };
        let credit = ChapterCredit {
            text: "Author A (2020) Title.".into(),
            url: "https://doi.org/10.1/x".into(),
            license: "CC BY 4.0".into(),
            license_url: "https://creativecommons.org/licenses/by/4.0/".into(),
            changes: "Shortened.".into(),
        };
        assert_eq!(problems("original", None), [] as [String; 0]);
        assert_eq!(problems("cc-by-4.0", Some(&credit)), [] as [String; 0]);
        assert_eq!(problems("cc-by-4.0", None).len(), 1);
        let nameless = ChapterCredit {
            text: " ".into(),
            url: "doi.org/10.1/x".into(),
            ..credit
        };
        assert_eq!(problems("cc-by-4.0", Some(&nameless)).len(), 2);
    }

    #[test]
    fn allowed_and_rejected_licenses() {
        assert!(license_allowed("original"));
        assert!(license_allowed("Public-Domain"));
        assert!(license_allowed("cc-by"));
        assert!(!license_allowed("cc-by-sa"));
        assert!(!license_allowed("unknown"));
    }

    #[test]
    fn token_link_uses_sense_ids_and_inflections() {
        let (id, senses, kcs, lemma) = index().link("cats");
        assert_eq!(id, LexemeId::new("en.lex.cat.animal"));
        assert_eq!(senses, Vec::new());
        assert_eq!(kcs, vec![KcId::new("en.gram.article.a-an-sound").unwrap()]);
        assert_eq!(lemma, "cat");
        let (id, senses, _, lemma) = index().link("dog");
        assert!(id.is_none());
        assert_eq!(senses, Vec::new());
        assert_eq!(lemma, "dog");
    }

    #[test]
    fn parses_canonical_source_md() {
        let text = r#"---
id: "book.demo"
title: "A Demo"
author: "Writer"
level: "A1"
license: "original"
source: "Somewhere"
---

## One

A cat **sits** on a mat.

## Two

A dog naps.
"#;
        let source = parse_source_md("book.fallback", text).unwrap();
        assert_eq!(source.id, "book.demo");
        assert_eq!(source.title.en.as_deref(), Some("A Demo"));
        assert_eq!(source.source, "Writer — Somewhere");
        assert_eq!(source.chapters.len(), 2);
        assert_eq!(source.chapters[0].title.en.as_deref(), Some("One"));
        assert_eq!(
            source.chapters[0].text.as_deref(),
            Some("A cat sits on a mat.")
        );
    }

    #[test]
    fn token_index_ignores_text_but_not_structure() {
        let source = BookSource {
            id: "book.test".into(),
            title: localized("Test"),
            level: "A1".into(),
            license: "original".into(),
            source: "refl test".into(),
            chapters: vec![ChapterSource {
                credit: None,
                id: Some("chapter.test.1".into()),
                title: localized("One"),
                text: Some("A cat sits. A cat naps.".into()),
                file: None,
                questions: Vec::new(),
            }],
        };
        let mut book = compile_book(&source, Path::new("."), &index(), false).unwrap();
        let before = book_lock::token_index(&book);
        book.chapters[0].paragraphs[0].sentences[0].text = "A dog sits.".into();
        assert_eq!(book_lock::token_index(&book), before);
        book.chapters[0].paragraphs[0].sentences[0].tokens.pop();
        assert_ne!(book_lock::token_index(&book), before);
    }

    #[test]
    fn book_version_is_stable_and_matches_bytes() {
        let source = BookSource {
            id: "book.test".into(),
            title: localized("Test"),
            level: "A1".into(),
            license: "original".into(),
            source: "refl test".into(),
            chapters: vec![ChapterSource {
                credit: None,
                id: Some("chapter.test.1".into()),
                title: localized("One"),
                text: Some("A cat sits. A cat naps.".into()),
                file: None,
                questions: Vec::new(),
            }],
        };
        let book = compile_book(&source, Path::new("."), &index(), false).unwrap();
        assert_eq!(book.chapters[0].paragraphs[0].sentences.len(), 2);
        let sentence = &book.chapters[0].paragraphs[0].sentences[0];
        assert_eq!(sentence.tokens[0].text, "A");
        assert_eq!(sentence.tokens[1].text, "cat");
        assert_eq!(sentence.tokens[1].lemma, "cat");
        assert_eq!(
            book.chapters[0].paragraphs[0].sentences[0].tokens[1].id,
            "token.test.1.1.1.2"
        );
        let first = book_bytes(&book);
        let again = compile_book(&source, Path::new("."), &index(), false).unwrap();
        assert_eq!(book_bytes(&again), first);
        assert_eq!(again.version, book.version);
        assert_eq!(
            book.version,
            hex(&Sha256::digest({
                let mut copy = book.clone();
                copy.version = String::new();
                serde_json::to_vec(&copy).unwrap()
            }))
        );
    }
}
