# D2 CSS split visual evidence

Branch: `review/d2-screenshots`, based on `refactor/d2-css-split` (`537e691`).
The PR branch does not contain these files.

11 screens × 360×800 / 1440×900 × light / dark = 44 states.
Each state has a `before` and an `after` PNG with the same file name.

- `before/` — the original `app.css` bytes (`web/scripts/fixtures/app.css.orig`)
  injected into the same live page after the split styles were disabled.
- `after/` — the split `@import` styles from the branch.
- `report.md` — the screen × width × theme table; every value is `0`.

`visual-diff.mjs` captures both states in one browser session, so DOM, data,
theme, and animation time are identical; only the app stylesheet differs.
