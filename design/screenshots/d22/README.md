# D2.2 CSS cleanup visual evidence

This branch holds the before/after evidence for the D2.2 cleanup. It is not part
of the feature branch or its pull request diff.

## What was compared

The captures compare the pre-D2.2 stylesheet (`baseline.css`, the byte-exact
concatenation of the D2 split at 15,682 lines) with the cleaned stylesheet in
the same live browser session. `visual-diff.mjs` toggles the Vite-inlined
`app.css` and the baseline style tag, then compares RGBA screenshots.

- 13 states: auth, Today, Vocabulary, Library, Library empty shelf, Notes,
  Graph, Graph with a selected node, Progress, Profile, Settings, Lesson,
  Summary.
- 2 viewports: 360x800 and 1440x900.
- 2 themes: Cream Paper (light) and Deep Umber (dark).
- 52 state pairs in total, all with 0 differing pixels.

The Telegram sign-in widget is third-party and loads asynchronously; the run
blocks `*.telegram.org` requests and waits for the form to settle so both
captures see the same auth state. At 360 the before capture also maps the
shared `.empty-card` back to `.vocab-empty-card` for the Library shelf.

## Reproduce

```sh
env -u LD_LIBRARY_PATH \
  REFL_CHROMIUM=/path/to/chromium \
  node web/scripts/visual-diff.mjs \
    --url http://127.0.0.1:5173 \
    --email test@example.com \
    --out /tmp/d22-visual \
    --before-css design/screenshots/d22/baseline.css \
    --before-empty-card-class vocab-empty-card
```

## Source CSS size

| Stage | Lines | Bytes | gzip -9 bytes |
| --- | ---: | ---: | ---: |
| D2 split baseline | 15,682 | 285,763 | 45,710 |
| After dead selectors and shared empty card | 12,683 | 231,100 | 37,739 |
| After component consolidation | 12,135 | 216,660 | 35,900 |
| Final (last dead selectors removed) | 11,371 | 203,665 | 34,091 |

The production build reports `181.99 kB` CSS, `33.02 kB` gzip.

## Dead-class audit

`dead-classes-first-pass.txt` is the 226-class list removed by the first
mechanical pass. `dead-classes-second-pass.txt` is the 24-class list that the
first pass missed because a name also appeared as a substring of a live id,
translation key, or test-only query. See `dead-selectors.md` for the method and
the grep evidence.

## CI

`nix develop -c just ci` passes on the feature branch:

```
Test Files  62 passed (62)
Tests       261 passed (261)
✓ built in 1.89s
```
