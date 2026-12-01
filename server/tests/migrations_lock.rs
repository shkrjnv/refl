//! `server/migrations.lock`: the SHA-256 of every migration file, one line
//! per file, append-only (docs/13, «Миграции»). sqlx refuses to start when
//! an applied migration's checksum changed (`VersionMismatch`), which is what
//! an in-place edit of 0020 did to refl.uz; this test catches the edit
//! before it ships. An applied migration never changes; a fix is a new one.

use std::collections::BTreeMap;
use std::path::PathBuf;

use sha2::{Digest, Sha256};

fn server_dir() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn sha256(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

#[test]
fn migrations_match_the_lock() {
    let lock_path = server_dir().join("migrations.lock");
    let lock = std::fs::read_to_string(&lock_path)
        .unwrap_or_else(|e| panic!("{}: {e}", lock_path.display()));
    let mut problems = Vec::new();
    let mut locked: BTreeMap<String, String> = BTreeMap::new();
    let mut previous: Option<String> = None;
    for (n, line) in lock.lines().enumerate() {
        let Some((name, hash)) = line.split_once(' ') else {
            problems.push(format!(
                "line {}: expected `<file> <sha256>`: {line:?}",
                n + 1
            ));
            continue;
        };
        if previous.as_deref().is_some_and(|p| p >= name) {
            problems.push(format!(
                "line {}: `{name}` is out of order or repeated: entries are only appended, in file-name order",
                n + 1
            ));
        }
        previous = Some(name.to_owned());
        locked.insert(name.to_owned(), hash.to_owned());
    }

    let dir = server_dir().join("migrations");
    let mut files: BTreeMap<String, String> = BTreeMap::new();
    for entry in std::fs::read_dir(&dir).unwrap() {
        let path = entry.unwrap().path();
        let name = path.file_name().unwrap().to_string_lossy().into_owned();
        files.insert(name, sha256(&std::fs::read(&path).unwrap()));
    }

    for (name, hash) in &locked {
        match files.get(name) {
            None => problems.push(format!(
                "`{name}` is in migrations.lock but gone from migrations/: an applied migration is never removed"
            )),
            Some(actual) if actual != hash => problems.push(format!(
                "`{name}` changed (locked {hash}, now {actual}): an applied migration never changes; restore it and put the change in a new migration"
            )),
            Some(_) => {}
        }
    }
    for (name, hash) in &files {
        if !locked.contains_key(name) {
            problems.push(format!(
                "`{name}` is a new migration not yet in migrations.lock: append the line `{name} {hash}`"
            ));
        }
    }
    assert!(problems.is_empty(), "{}", problems.join("\n"));
}
