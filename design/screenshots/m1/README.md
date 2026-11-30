# M1 mobile-first sign-in evidence

Branch: `web/mobile-first-m1`. Baseline for the `before` images: `16f572b`
(`gh/main` after #52).

Screenshots are Playwright captures in Chromium at 360×740 and 1440×900,
with the `cream-paper` (light) theme. The invite banner is visible in both
sets because `just screens` signs in through an invite on a development
account.

`sign-in-<width>-before.jpg` and `sign-in-<width>-after.jpg` are the same
state, so each pair can be compared directly. The 360 px pair shows the
form-first compact layout; the 1440 px pair keeps the two-column studio
split.

The full before/after inventory (every screen at 360×740, 390×844,
768×1024 and 1440×900 in light and dark) is produced by `just screens` and
stays in the git-ignored `web/scripts/screens-output/`:

| File | What it is |
| --- | --- |
| `before-screens.tar.gz` | The complete 128-capture before set and its `report.json` / `report.md` |
| `screens/` | The after captures |
| `report.json` | The after report: horizontal scroll and clickable elements below 44×44 px |

The measured geometry at 1440 px (panel, title, invite banner, field,
buttons, visual and headline) is identical to the before run; the only
pixel differences are the intended button depth and the language control's
44 px touch target.
