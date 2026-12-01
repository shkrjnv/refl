# Intro (first run) — motion and layout spec

Approved by Hara on 2026-12-01. Source of truth for the look: `intro-prototype.dc.html` in this folder (a Claude Design canvas file: `{{…}}`, `<sc-if>`, `<sc-for>` are its template syntax; the SVG, keyframes, colours and copy inside are what to port). Copy for uz / ru / en is the `C` object in its script, verbatim; uz and ru go to Hara for review (`review = draft`).

## Flow

1. **Language** (before sign-in, only when the device has no stored locale): three buttons Oʻzbekcha / Русский / English. The choice sets the UI locale immediately.
2. **Sign-in** (existing `AuthScreen`).
3. **Intro**, 4 pages: Iella → session → memory → mistakes. Buttons «Назад» and «Продолжить» (last page «Начать»), «Пропустить» top right, swipe left/right = continue/back.
4. **«С чего начнём?»** (existing `EntryScreen`), then the first task.

Replaces the spotlight tour (`IellaTour`, `tour-*` keys, `05-iella-tour.css`). Steps are logged with the existing `recordTourStep` / `completeTour` (`page-1`…`page-4`, `skip-<n>`, `finish`). «Show the intro again» in Settings replays it.

## Style (from the code's tokens, no new literals except the new `--iella-*`)

- Buttons: `.ui-button-lg` — no border, `--radius-md`, bottom depth `0 7px 0 var(--action-primary-depth)` (secondary: 5 px, `--border-strong`), press = translate by the depth in 70 ms.
- Illustration card: `.ui-card` look — 1 px `--border`, radius 20, height 340 px (280 px when the viewport is under 700 px tall; text never clips, the card shrinks first).
- Title 25/1.2 700; body 16/1.5 `--text-muted`. Page padding 20 px. Works 360–430 px; desktop shows the same column centred, max-width 430 px.

## Curves and durations

| name | value | use |
|---|---|---|
| ease-out | `cubic-bezier(.23,1,.32,1)` | every entrance |
| ease-in-out | `cubic-bezier(.77,0,.175,1)` | movement on screen, line drawing |
| exit | `cubic-bezier(.4,0,1,1)`, 150 ms | page leaving |
| small overshoot | `cubic-bezier(.34,1.4,.64,1)` | only route stops and review marks |

Never `ease-in` on an entrance, never `scale(0)` (start at 0.9). Animate only `transform`, `opacity`, `offset-distance`, `stroke-dashoffset`.

## Tools

- Page changes and swipe: **Motion** (`motion` package, `LazyMotion` + `m` + `domAnimation`), `AnimatePresence mode="wait"`, direction passed with `custom`. Report the gzip JS size before and after; docs/15 budget is 300 KB without WASM.
- Scenes inside illustrations: CSS `@keyframes` (compositor; smooth while the app loads).
- Flights: CSS `offset-path` + `offset-distance`, `offset-rotate: 0deg`, `offset-anchor: 50% 100%`.
- Iella frames: swap whole frames by opacity, never stretch the sprite.

## Choreography

- One entrance per page container: title and body travel with the page, no separate stagger.
- Buttons and the step indicator never animate in and are tappable at once. The indicator is a 20 px pill moving with `transform` (260 ms ease-out) over four 8 px dots.
- Forward: new page from the right (x 32→0, 320 ms ease-out), old one leaves left (x 0→−20, opacity →0, 150 ms exit). Back: mirrored. A second tap during the 150 ms exit is ignored.

## Timelines (ms from page mount)

| page | element | motion | start | duration | curve |
|---|---|---|---|---|---|
| 1 | Iella | flight along the curve from top-left to the island, ends horizontal | 0 | 1300 | `cubic-bezier(.33,0,.2,1)` |
| 1 | wings | frames up/down, 100 ms each, 4 cycles, then glide frame | 0 / 800 | 800 / 500 | steps |
| 1 | shadow on the island | scale .3→1, opacity | 0 | 1300 | ease-in-out |
| 1 | landing | Iella squash 1.08×.88 → 1 (origin bottom); island dips 5 px and back | 1300 / 1250 | 260 / 420 | ease-out |
| 1 | speech bubble | scale .9→1 + fade, origin bottom-left | 1550 | 240 | ease-out |
| 1 | idle | breathe −1 sprite px (2.6 s), blink every 4.2 s, island bob 5 s | 1600+ | loops | ease-in-out |
| 2 | Iella on the route | offset-path along the route, flapping | 200 | 1800 | ease-in-out |
| 2 | route line | solid line drawn under her (dashed line ahead is static) | 200 | 1800 | same, in sync |
| 2 | stops 1, 2, 3, flag | pop .9→1 as she passes | 200 / 1000 / 1400 / 1950 | 220 | small overshoot |
| 2 | stop labels / 10·15·25 chips | fade only / rise 10 px | with stop / 2100 | 240 / 280 | ease-out |
| 3 | three forgetting curves | drawn, each flatter than the last | 250 / 1250 / 2300 | 650 / 700 / 800 | ease-in-out |
| 3 | review marks | pop where a curve meets «пора повторить» | 900 / 1950 | 220 | small overshoot |
| 3 | conclusion card | rise 10 px | 3150 | 280 | ease-out |
| 4 | strike through «cat» | line scaleX 0→1 (no shake, no red flash) | 500 | 220 | ease-out |
| 4 | «a cat» | from the right, x 32→0 | 760 | 280 | ease-out |
| 4 | L1 note / topic card / bar | rise 10 px / rise / scaleX 0→.62 | 1150 / 1550 / 1700 | 280 / 280 / 700 | ease-out |

Ambient (sky): clouds drift ±26 px (11–14 s), far islands bob 3 px (7–9 s), birds cross (26 s), two wind gusts every 3.6 s, mailbox sways 4°. Loops pause when the tab is hidden.

## Reduced motion

`prefers-reduced-motion: reduce` or the in-app setting: everything that slides only fades (same timing, no translate); flights, wings, bobbing, breathing, wind and birds are off; Iella is perched from the start; page changes are a 150 ms fade. Base styles equal the final frame, so nothing is hidden without animation.
