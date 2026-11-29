# D2.2 dead-selector audit

## Method

The production corpus is every `web/src/**/*.tsx` and `web/src/**/*.ts` file
except `*.test.tsx` and `*.test.ts`. The scan extracts class tokens from string
and template literals, plus dynamic class prefixes (`foo-${state}` and
`"foo-" + state`), so `graph-node-${status}` keeps every `graph-node-*` rule.
Rules under `[data-skin]`, `[data-palette]`, and `[data-theme]` are excluded
from removal: skin and palette selectors are deliberately left untouched.

The first pass used a conservative substring check, which left classes whose
names only appeared inside another id, translation key, or test query. The
second pass matched class tokens instead. The lists are in
`dead-classes-first-pass.txt` (226) and `dead-classes-second-pass.txt` (24).

The two passes removed:

| Pass | Rules removed | Selectors trimmed |
| --- | ---: | ---: |
| First | 465 | 21 |
| Second | 113 | 11 |

## Second-pass classes and the substring that hid them

| Class | Why the first pass kept it | Proof |
| --- | --- | --- |
| `auth-card` | live `.auth-card-head` / `.auth-card-subtitle` | `grep -rn 'auth-card' web/src --include='*.tsx' --include='*.ts'` shows only `auth-card-head`, `auth-card-subtitle` |
| `auth-success` | no production token | `grep -rn 'auth-success' web/src --include='*.tsx' --include='*.ts'` has no match |
| `auth-thermal` | live `.auth-thermal-canvas` | only `AuthBackdrop.tsx: className="auth-thermal-canvas"` |
| `dashboard-widget` | test-only query in `Today.test.tsx` | `grep -rn 'dashboard-widget' web/src --include='*.tsx'` has no production match |
| `iella-note` | `companion-iella-note` translation key | no `iella-note` class token |
| `kc-card` | live `progress-kc-card` | only `ProgressScreen.tsx: className="kc-table progress-kc-card"` |
| `learner-settings-button` | no production token | no production match |
| `mastery-status` | no production token | no production match |
| `palette-choice` | tests assert it is absent | `AuthGate.test.tsx` and `AppShell.test.tsx` query it and expect 0 |
| `placed` | `replaced` variable in `noteFormat.ts` | no class application; only `.iella-companion.placed` CSS |
| `reader-sentence-action` | no production token | no production match |
| `segment` | live `.reader-segment` | only `reader-segment` in `BookReader.tsx` |
| `skin-option` | live `.skin-option-copy` | only `skin-option-copy` in `SettingsScreen.tsx` |
| `stat-card`, `stat-label`, `stat-note`, `stat-value` | live `profile-stat-*` | `ProfileScreen.tsx` uses only the `profile-stat-*` names |
| `streak-badge` | no production token | no production match |
| `sync-cue` | no production token | no production match |
| `today-hero` | live `today-hero-banner` and other `today-hero-*` names | no bare `today-hero` class |
| `today-route` | ids and i18n keys such as `today-route-title` | no `className="today-route"`; Today uses `today-hero-banner` |
| `widget-resize-handle` | test-only assertion that it is absent | `Today.test.tsx` expects `querySelector(".widget-resize-handle")` to be null |
| `word-card` | `reader-word-card` i18n keys | no `word-card` class token |
| `word-popover` | live `.reader-word-popover` | only `reader-word-popover` in `ReaderWordPopover.tsx` |

## Reproduce the first-pass list

The first pass worked from CSS class names and a production TS/TSX corpus:

```sh
# 1. Collect every class name used in a CSS selector (skin/palette rules excluded).
# 2. Collect class tokens and dynamic prefixes from production TS/TSX.
# 3. Keep only CSS classes with no token and no matching dynamic prefix.
```

The full class list is in `dead-classes-first-pass.txt`; the class list added by
the second pass is in `dead-classes-second-pass.txt`.
