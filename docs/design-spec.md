# Stacks — Frontend Design Spec

**Product name (proposal):** **Stacks** — as in library stacks, where the archive lives.
Wordmark set in the mono face: `stacks·` (lowercase + middle-dot cursor). Alternates if
the domain is taken: *Deepstacks*, *Openstacks*, *The Reading Room*. Everything below
uses "Stacks"; it's a find-and-replace if the name changes.

**Deliverable scope:** design system → all nine screens → components with states →
art direction rationale. Targets the locked stack: Vapor/Leaf server-rendered HTML,
HTMX fragments, a little Alpine, hand-written CSS with custom properties, no build step.

---

## 1. Art direction — why it looks the way it does

**Feel:** a research archive you trust — ink on paper, inverted. Dark mode is the
default identity (warm near-black "darkroom paper", not blue-gray dev-tool dark);
light mode is the same design printed on warm paper.

The three choices that keep it from looking like a template:

1. **Ruled lines instead of boxes.** Almost no filled cards or drop shadows. Content
   is separated by 1px hairlines (like a ledger or index card), full-bleed to the
   container edge. Elevation (shadow + fill) is reserved for things that actually
   float: dropdowns, modals, toasts. This reads "archive", not "SaaS dashboard".
2. **Mono as the voice of metadata.** All *apparatus* — labels, dates, tool badges,
   counts, filenames, the wordmark — is set in one self-hosted mono face at small
   sizes with letterspacing. All *content* — titles, summaries, the document body —
   is set in humanist system faces. The eye learns instantly: mono = machinery,
   proportional = the research itself.
3. **One ember accent, used scarcely.** A single rust/ember color for links, focus,
   the upvote-active state, and the primary button. Everything else is warm neutral.
   Scarcity is what makes it legible as "interactive".

**Intuitive for non-technical users:** every icon has a text label, actions are
verbs ("Share a doc", "Copy as Markdown"), the search box is the biggest thing on
the home page, and nothing important hides behind hover.

---

## 2. Design system

### 2.1 Color tokens

CSS custom properties on `:root` (dark default) and `[data-theme="light"]`.
Honor `prefers-color-scheme` on first visit; persist the toggle in a cookie so the
server renders the right theme (no flash). Values given as hex; oklch noted where
it explains the relationship.

**Dark (default) — "darkroom"**

```css
:root {
  --bg:          #131211;  /* page. warm near-black, oklch(0.17 0.004 60) */
  --surface:     #1b1917;  /* header, code blocks, form fields */
  --raised:      #24211e;  /* dropdowns, modals, toasts */
  --line:        #2c2925;  /* hairline rules */
  --line-strong: #3d3831;  /* input borders, hover rules */

  --text:        #e9e4dc;  /* primary. warm off-white, 13.5:1 on --bg */
  --text-2:      #a49d91;  /* secondary: summaries, bylines. 6.3:1 */
  --text-3:      #757066;  /* faint: timestamps, counts. 4.6:1 — AA at 14px+ */

  --accent:      #e5825d;  /* ember. oklch(0.70 0.13 40). links, active states */
  --accent-down: #c9663f;  /* pressed */
  --accent-ink:  #1b0f08;  /* text on accent fills, 8.9:1 */

  --ok:          #8fbf8f;  --warn: #d9b45c;  --danger: #d97c72;
  --focus-ring:  #e5825d;  /* 2px outline, 2px offset, everywhere */
}
```

**Light — "paper"**

```css
[data-theme="light"] {
  --bg:          #faf8f4;  /* warm paper, not pure white */
  --surface:     #f2efe9;
  --raised:      #ffffff;
  --line:        #e5e0d6;
  --line-strong: #cfc8ba;

  --text:        #1e1b17;  /* 15.4:1 */
  --text-2:      #5d574c;  /* 6.9:1 */
  --text-3:      #877f70;  /* 4.5:1 */

  --accent:      #a8501f;  /* same hue, oklch(0.52 0.13 40). 5.1:1 on --bg */
  --accent-down: #8a3f15;
  --accent-ink:  #ffffff;

  --ok:          #3e7a3e;  --warn: #8a6a1d;  --danger: #b0453a;
  --focus-ring:  #a8501f;
}
```

**Source-tool colors** (dots only — see §5.1). Same lightness/chroma family,
oklch(0.68 0.10 h) dark / oklch(0.55 0.10 h) light:

```css
--tool-claude:     #d08862;  /* h=45  warm clay   (light: #a05a35) */
--tool-chatgpt:    #6cb295;  /* h=160 sage        (light: #3d7f63) */
--tool-gemini:     #7f97d9;  /* h=270 periwinkle  (light: #4f66a8) */
--tool-perplexity: #64aec0;  /* h=210 slate cyan  (light: #35798c) */
--tool-other:      #9a938a;  /* neutral           (light: #6f685e) */
```

Dots are never the sole signal — the tool name is always written out (color-blind safe).

### 2.2 Typography

Three roles, one webfont:

- **Mono (apparatus + code):** `"iA Writer Mono", ui-monospace, "SF Mono", Menlo, Consolas, monospace`
  — self-host **iA Writer Mono** (SIL OFL, woff2, 400 + 700, ~2×30 KB, `font-display: swap`).
  Why: it's warmer and more legible than default monos and is the identity font.
  (If zero webfonts is preferred, the stack degrades gracefully to ui-monospace.)
- **UI sans (chrome, forms, cards):** `system-ui, -apple-system, "Segoe UI", sans-serif`.
- **Reader serif (document body only):** `Charter, "Iowan Old Style", Georgia, "Times New Roman", serif`.
  Why: long-form reading is the product; a book serif at 17–18px beats any sans for it,
  and this stack is free and instant.

**Scale** (rem; base 16px):

| token | size | use |
|---|---|---|
| `--fs-xs`  | 0.75rem / 12px  | mono labels, badges, counts (never body text) |
| `--fs-sm`  | 0.8125rem / 13px | mono metadata rows, captions |
| `--fs-base`| 0.9375rem / 15px | UI text, forms, card summaries |
| `--fs-md`  | 1.0625rem / 17px | **reader body** (serif), line-height 1.75 |
| `--fs-lg`  | 1.25rem / 20px  | card titles, h3 |
| `--fs-xl`  | 1.5rem / 24px   | h2, page titles on small pages |
| `--fs-2xl` | 1.875rem / 30px | doc title (reader), h1 |
| `--fs-3xl` | 2.5rem / 40px   | home hero line only |

Mono labels are always: `--fs-xs`/`--fs-sm`, `letter-spacing: 0.05em`,
`text-transform: uppercase` for section labels, none for values.
Reader measure: `max-width: 42rem` (~68ch at 17px). UI line-height 1.5; headings 1.2.

### 2.3 Spacing, radius, elevation, motion

- **Space scale (px):** 4, 8, 12, 16, 24, 32, 48, 64 → `--sp-1…--sp-8`.
  Page gutter: 16px mobile, 24px ≥768px. Max content width: 1080px (listing), 42rem (reader).
- **Radius:** `--r-sm: 3px` (inputs, buttons, chips), `--r-md: 6px` (dropdowns, modals,
  code blocks, toasts). Cards have **no radius and no fill** — they're ruled rows.
- **Elevation:** only `--raised` surfaces get `box-shadow: 0 8px 24px rgb(0 0 0 / 0.35)`
  (dark) / `0 8px 24px rgb(30 20 5 / 0.12)` (light) + 1px `--line-strong` border.
- **Hairline rule recipe:** `border-top: 1px solid var(--line)` — the core visual unit.
- **Motion:** 120ms ease-out for hover/press, 200ms for dropdown/modal enter.
  Everything inside `@media (prefers-reduced-motion: no-preference)`; otherwise instant.

### 2.4 Focus & accessibility baseline

- Every interactive element: `outline: 2px solid var(--focus-ring); outline-offset: 2px`
  on `:focus-visible`. Never `outline: none` without replacement.
- Hit targets ≥ 44×44px on touch (pad small controls with pseudo-elements).
- Skip link ("Skip to content") as first focusable element.
- HTMX swaps: set `aria-live="polite"` on the results region; move focus only on
  full navigations, never on fragment swaps.
- All contrast pairs above meet AA at their used sizes (spot-check flagged inline).

---

## 3. Global shell

### 3.1 Header (sticky, `--surface`, 1px bottom rule; 56px tall)

```
┌──────────────────────────────────────────────────────────────────────┐
│ stacks·     [ 🔍 Search 12,408 research docs…        ]   + Share a doc   ◐  (av) │
└──────────────────────────────────────────────────────────────────────┘
```

- **Wordmark** `stacks·` — mono 700, --fs-lg, the `·` in `--accent`. Links home.
- **Search input** — flexes to fill; on Home it's duplicated as the hero (header one
  hides on Home ≥768px to avoid two boxes). Pressing `/` focuses it (Alpine one-liner;
  documented for keyboard users in the placeholder: `Search… ( / )`).
- **"+ Share a doc"** — primary button. Logged out → routes to /login with a
  `?then=/submit` redirect.
- **◐** theme toggle (labelled "Theme" for screen readers; sets cookie, no reload flash).
- **Auth state:** avatar (24px, 1px `--line-strong` ring) opening a dropdown
  (Profile, My docs, Sign out) — Alpine. Logged out: mono text link `Sign in`.
- **Mobile (<768px):** wordmark + search icon (expands input full-width below header)
  + avatar. "Share" moves into the avatar/menu sheet.

### 3.2 Footer

Single ruled line, then one mono row, `--text-3`:
`stacks· — an open archive of AI deep research · About · Content policy · RSS · API · CC BY 4.0`

### 3.3 404 / error page

Centered, mono: huge `404` in `--line-strong` (decorative), then serif
"This page isn't in the archive." + two links: *Go home* / *Search instead*.
Error (500): same layout, "Something broke on our end — it's been logged."

---

## 4. Pages

### 4.1 Home / listing

```
┌──────────────────────── header ────────────────────────┐
│                                                        │
│   THE OPEN ARCHIVE OF AI DEEP RESEARCH        ← mono --fs-xs, --text-3
│   Research once. Reuse everywhere.            ← serif --fs-3xl
│                                                        │
│   [ 🔍  Search 12,408 docs — try “rust async runtimes” ]   ← 56px tall
│                                                        │
│   [All] [● Claude] [● ChatGPT] [● Gemini] [● Perplexity]  [tag ▾]  ← chips
│  ────────────────────────────────────────────────────  │
│   RECENT                                    Cards ▤ | List ☰  ← density toggle
│  ────────────────────────────────────────────────────  │
│   ┌ doc card ┐  (stacked rows, ruled — see §5.2)       │
│  ────────────────────────────────────────────────────  │
│   ┌ doc card ┐                                         │
│  ────────────────────────────────────────────────────  │
│   NOTABLE THIS MONTH        ← second mono section label │
│   …3 cards…                                            │
│   [ Load more ]  ← or infinite-scroll sentinel (§5.10)  │
└────────────────────── footer ──────────────────────────┘
```

- Hero is text + search only; no imagery. Doc count is live (social proof, zero cost).
- Tool chips + tag select are HTMX GETs that swap the list region (`hx-get="/docs?tool=claude"`,
  `hx-target="#doc-list"`, `hx-push-url="true"` so URLs stay shareable/SEO-real).
- Density toggle (§5.2) is an Alpine class switch + cookie; both densities are pure CSS.
- **Empty state** (new install): "The archive is empty — be the first."
  + primary button. **Loading:** skeleton rows (3 gray bars per card, `--line` fill,
  pulse only if motion allowed).
- Responsive: single column throughout; chips scroll horizontally on mobile
  (`overflow-x: auto`, no wrap, edge fade).

### 4.2 Search results (`/search?q=…`)

Same shell; the page IS the listing page with controls promoted:

```
│ [ 🔍 rust async runtimes                × ]                        │
│ 41 results · 0.03s        Sort: [Relevance ▾]                     │
│ Tool: [All ▾]  Tag: [All ▾]  Model: [ free text ]                 │
│ ─────────────────────────────────────────────────────────────────│
│ result cards (title terms <mark>highlighted</mark>)               │
```

- Input: `hx-get="/search" hx-trigger="input changed delay:300ms" hx-target="#results"
  hx-indicator="#spin" hx-push-url="true"`. A tiny mono `searching…` indicator sits in
  the results header (no spinners jumping the layout).
- `<mark>` styling: no fill; `border-bottom: 2px solid var(--accent)` — highlighter
  underline, calmer than yellow blocks.
- Sort/filters are `<select>`s (native, keyboard-free wins) that re-trigger the same swap.
- **Empty query state** (visiting /search directly): recent searches? No — just the
  filter bar + "Type to search the archive" in `--text-3`, plus 10 most-viewed docs.
- **No results:** mono `NO MATCHES for “quantum basket weaving”` + suggestions list:
  fewer words, browse tags (links to top 8 tags), share your own research (button).
- Works without JS: the input is inside a `<form action="/search">`; HTMX enhances it.

### 4.3 Document detail — the reader (heart of the product)

```
┌ header ┐
│ ← All docs                                    ← mono breadcrumb, --text-3
│                                                 
│ A survey of Rust async runtimes in 2026        ← serif --fs-2xl, 42rem measure
│                                                 
│ ● CLAUDE · Claude Opus 4.5   by @mara   Jan 12, 2026   4,203 views  ← mono --fs-sm row
│ [rust] [async] [systems]                        ← tag pills
│                                                 
│ ▲ 128   [ ⧉ Copy as Markdown ]  [ ▾ Original prompt ]  ⚑    ← action row
│ ───────────────────────────────────────────────
│ CONTENTS                    │  ## Executive summary      ← two-col ≥1100px
│ Executive summary           │  Body serif 17px/1.75,     │
│ Runtime landscape           │  42rem measure…            │
│ › Tokio                     │                            │
│ Benchmarks                  │  ```rust                   │
│ Recommendations             │  code block                │
│ (sticky, mono --fs-sm)      │  ```                       │
```

- **TOC:** desktop (≥1100px) sticky left rail, mono `--fs-sm`, built server-side from
  h2/h3; current section marked with a 2px `--accent` left rule (scroll-spy is a
  10-line Alpine `IntersectionObserver` — *flagged: slightly beyond stock Alpine,
  but degrades to a plain link list*). Below 1100px: `<details>` "Contents" collapsible
  under the action row. Native anchor links; no scroll hijacking.
- **Original prompt:** `<details>` under actions; body in `--surface` panel, mono
  `--fs-sm`, with its own small copy button. Why collapsible: prompts are long and
  secondary, but their presence builds trust.
- **Copy as Markdown:** Alpine `navigator.clipboard.writeText` from an embedded
  `<template>`; button text flips to `✓ Copied` for 1.5s. This is the "reuse" action —
  it sits at both top and bottom of the doc.
- **Upvote ▲:** see §5.3. **⚑ Report:** ghost icon button (labelled), opens modal (§5.11).
- **Markdown body treatment** (`.prose`):
  - h2: serif --fs-xl, 48px top margin, hairline rule above (the ruled-line identity
    carries into the content); h3: serif --fs-lg; h4+: sans 600 --fs-base.
  - Links: `--accent`, underline `text-decoration-thickness: 1px`, offset 2px.
  - Blockquote: 2px `--line-strong` left rule, `--text-2`, no italics, no fill.
  - Table: hairline rules, header row mono --fs-xs uppercase `--text-3`; wrapper div
    `overflow-x: auto` for mobile.
  - **Code blocks:** `--surface` fill, `--r-md`, 1px `--line` border, mono --fs-sm/1.6,
    16px padding; language label top-right mono --fs-xs `--text-3`; copy button appears
    on hover/focus-within (always visible on touch). Server-side syntax highlighting
    (Splash or highlight.js at render time — cache in `contentHTML`; *no client JS*).
    Long lines scroll horizontally, never wrap-break code.
  - Inline code: `--surface` fill, 2px 5px padding, `--r-sm`.
  - `img { max-width: 100%; }`; loading="lazy".
- **End of doc:** action row repeats (upvote, copy), then hairline, then
  "More like this" — 3 compact rows sharing a tag (server-side query, no JS).
- **Reading progress:** none. Progress bars are chrome; the TOC already orients.

### 4.4 Submit / edit (`/submit`, `/docs/:slug/edit`)

Single column, 42rem, generous spacing. Labelled steps as mono section rules:

```
│ ── 1 · THE DOCUMENT ─────────────────────────────
│ Title                    [___________________________]
│ Summary (1–2 sentences)  [___________________________]  ← helper: “what will
│                                                            searchers see?”
│ Markdown  ─────────────── [Write | Preview] ← tab toggle
│ ┌──────────────────────────────────────────────┐
│ │ (textarea, mono --fs-sm, min-height 480px,   │
│ │  resizable)                                  │
│ └──────────────────────────────────────────────┘
│ ⚠ Before you paste: remove API keys, emails, names, and anything
│   private. Published docs are public and licensed CC BY 4.0.   ← --warn rule panel
│
│ ── 2 · WHERE IT CAME FROM ───────────────────────
│ Source tool  [Claude ▾]     Model  [Claude Opus 4.5     ]  ← free text + datalist
│ Original prompt (optional)  [textarea, 3 rows]
│
│ ── 3 · DISCOVERY ────────────────────────────────
│ Tags (up to 5)  [rust ×] [async ×] [ add tag…    ]
│
│ [ Publish ]   [ Save draft ]        Cancel
```

- **Write | Preview** tabs: `hx-post="/preview"` renders the Markdown server-side into
  the preview pane (same `.prose` styles as the reader — true WYSIWYG). Tab state is
  Alpine. Why tabs, not side-by-side: side-by-side halves the editor width and is
  cramped below 1200px; tabs keep the textarea full-measure everywhere.
- Privacy notice is always visible (not dismissible) between editor and metadata.
- Tag input: chips + text field; suggestions via `hx-get="/tags?starts=…"` into a
  `<datalist>`-style dropdown. Enter/comma commits a chip; ×/Backspace removes (Alpine).
- **Validation:** server-side; on error the form re-renders with a `--danger` summary
  panel at top ("2 things need fixing", links to fields) + inline messages under fields
  (`--danger` text, --fs-sm, field border → `--danger`). Never clear the textarea.
- Edit mode = same form, prefilled, header "Editing: {title}", plus a
  ghost-danger "Delete doc" at the very bottom behind a confirm modal.

### 4.5 Auth (`/login`)

Centered card-less column, 22rem:

```
│        stacks·
│  Sign in to share your research.
│  Reading and searching never require an account.   ← --text-2
│
│  [  Continue with GitHub  ]      ← secondary button, mono glyph 
│  [  Continue with Google  ]
│
│  By continuing you agree to the content policy.
│  Docs you publish are licensed CC BY 4.0.          ← mono --fs-xs --text-3
```

The reassurance line ("never require an account") is the intuitive-for-everyone touch.

### 4.6 Profile (`/@username`)

```
│ (avatar 64px)  Mara Ilves        ← sans --fs-xl
│ @mara · joined Mar 2026 · 14 docs · 891 upvotes   ← mono --fs-sm --text-3
│ ────────────────────────────────────────────
│ PUBLISHED                                   
│ …doc cards (owner sees extra: Edit · status badge for hidden docs)…
```

Own profile adds a "+ Share a doc" empty state: "You haven't published anything yet."

### 4.7 Tag page (`/tags/rust`)

Listing variant: mono label `TAG`, then `#rust` as serif --fs-2xl, doc count,
then the standard filter bar (minus tag) + card list. Related tags as a chip row.

### 4.8 Moderation (`/admin/reports`)

Utilitarian, same system, denser (13px base). Table of open reports:

```
│ REPORTS · 4 open                       [Open ▾]
│ ─────────────────────────────────────────────────────────
│ Doc (link) · reporter · reason (truncated) · age │ [Approve] [Hide] [Remove]
```

- Row actions are HTMX POSTs swapping the row out with a one-line mono confirmation
  (`hidden by you · Undo` — 10s undo link).
- "Remove" (destructive) → confirm modal. Approve = dismiss report.
- Empty: `NO OPEN REPORTS ✓` mono, `--ok`.

---

## 5. Component inventory

All states listed as: default / hover / focus / active / disabled (+ loading/empty).

### 5.1 Source-tool badge

`● CLAUDE` — 8px dot in `--tool-*` + mono --fs-xs uppercase `--text-2`, 6px gap.
Never the vendor's logo or wordmark styling; always our mono, always with a dot.
On cards and doc headers; links to `/docs?tool=claude`. Hover: text → `--text`.
"Other" shows the free-text model if no tool matches.

### 5.2 Document card (the workhorse)

**Cards density (default):**

```
│ ● CLAUDE · Opus 4.5          Jan 12 · 4.2k views · ▲128   ← mono --fs-xs --text-3
│ A survey of Rust async runtimes in 2026                   ← sans 600 --fs-lg
│ Compares Tokio, smol and Embassy across latency,          ← --text-2, 2-line clamp
│ ecosystem and maturity; benchmarks included.
│ [rust] [async] [systems]        by @mara                  
├───────────────────────────────────────────────────────────┤  ← hairline between rows
```

No box: full-width row, 20px vertical padding, hairline rule after. Whole row is a
link (single `<a>` wrapping; tags/author are separate nested links via
`position:relative` z-index trick — standard pattern). Hover: title → `--accent`,
background → `--surface` (subtle). Focus: ring on the row.

**Compact density (toggle):** one line —
`● C · A survey of Rust async runtimes… · rust,async · ▲128 · Jan 12` at --fs-sm,
10px padding. Toggle is two icon+label buttons (`Cards ▤ / List ☰`), Alpine +
cookie, `aria-pressed`.

**Skeleton:** 3 bars (40%/90%/60% width) in `--line`, same padding.

### 5.3 Upvote control

`▲ 128` — secondary-button styling, mono. States: default (`--text-2` triangle) /
hover (border `--line-strong`) / **active-voted** (triangle + count `--accent`,
1px accent border) / disabled-logged-out (normal look; POST redirects to /login
with return — never a dead control). HTMX POST `/docs/:id/vote` swaps just the
button (optimistic feel without JS state). Min 44px tall.

### 5.4 Buttons

- **Primary:** `--accent` fill, `--accent-ink` text, --r-sm, 10px 16px, sans 600
  --fs-base. Hover: `--accent-down`. Active: translateY(1px). Focus: ring.
  Disabled: 40% opacity + `not-allowed`. Loading: text → `Publishing…` + inline
  mono ellipsis animation (HTMX `hx-indicator`); button disabled during request.
- **Secondary:** transparent, 1px `--line-strong` border, `--text`. Hover: border
  `--text-3`, bg `--surface`.
- **Ghost:** no border, `--text-2`; hover: `--text` + bg `--surface`. Icon-only
  ghosts always get `aria-label` + tooltip-as-title.
- **Danger variants:** secondary/ghost with `--danger` text; fill-danger only inside
  confirm modals.

### 5.5 Links

Body links: `--accent`, 1px underline, offset 2px. Hover: `--accent-down` +
2px underline. Visited: same (archive, not Wikipedia). Chrome links (footer, breadcrumbs):
`--text-3` no underline; hover `--text` underline. Focus: ring.

### 5.6 Search input

56px hero / 40px header. `--surface` fill, 1px `--line-strong` border, --r-sm,
mono placeholder `--text-3`. Leading 🔍 icon (decorative). Focus: border `--accent`
+ ring. With text: trailing × clear button (44px target). Loading: `searching…`
mono indicator external to the box (layout never shifts).

### 5.7 Filter chip

Pill (999px radius — the one rounded element, so chips read as removable/toggleable):
mono --fs-sm, 6px 12px, 1px `--line` border. Hover: border `--line-strong`.
Selected: `--text` border + text, dot stays colored. Focus: ring. It's a real link
(`/docs?tool=…`) enhanced by HTMX. Tag chips on cards: same but `--text-2`, no border,
`--surface` fill; hover accent.

### 5.8 Select / dropdown

Native `<select>` restyled: `--surface`, 1px `--line-strong`, --r-sm, mono --fs-sm,
custom chevron (CSS bg). Focus ring. For the avatar menu: Alpine dropdown on
`--raised` + shadow, --r-md, items 40px tall, hover `--surface`, arrow-key nav +
Esc (Alpine `x-trap`-lite; *flagged: keyboard-loop code is ~15 lines of Alpine*).

### 5.9 Form fields + validation

Label: sans 600 --fs-sm, 6px below it optional helper `--text-3` --fs-xs.
Input/textarea: `--surface`, 1px `--line-strong`, --r-sm, 10px 12px, `--text`.
Placeholder `--text-3`. Focus: `--accent` border + ring. Error: `--danger` border +
message below (mono --fs-sm, `--danger`, prefixed `↳`). Disabled: 50% opacity.
Required marked in the label text ("Title *"), `aria-describedby` wiring for helpers/errors.

### 5.10 Pagination / infinite scroll

Default: **"Load more" button** (secondary, full-width, mono `LOAD 20 MORE`) with an
HTMX sentinel upgrade: `hx-get="/docs?page=2" hx-trigger="revealed" hx-swap="afterend"`.
Button remains for no-JS + as the focusable fallback. Footer stays reachable (button
pauses auto-load every 5 pages). Loading state: button text → `loading…` disabled.

### 5.11 Modal / collapsible

- Collapsible: native `<details>/<summary>` (prompt, mobile TOC). Summary row: mono
  --fs-sm with `▸/▾`, 44px tall, hairline above+below.
- Modal (report, delete confirm): native `<dialog>` opened by Alpine. `--raised`,
  --r-md, shadow, 24rem, backdrop `rgb(0 0 0 / 0.5)`. Title sans 600 --fs-lg, body
  `--text-2`, actions right-aligned (ghost Cancel + danger/primary confirm).
  Esc + backdrop click close; focus returns to opener (native dialog handles most).

### 5.12 Toast / flash

Server flash (post-redirect) rendered top-center under header: `--raised` + shadow,
--r-md, mono --fs-sm, colored 3px left rule (`--ok`/`--danger`/`--warn`), auto-dismiss
6s (Alpine) + × button, `role="status"`. E.g. `✓ Published — your doc is live.`

### 5.13 Avatar & badge

Avatar: img, circle, 1px `--line-strong` ring; sizes 24/32/64. Fallback: `--surface`
circle + mono initial. Status badge (moderation, drafts): mono --fs-xs uppercase,
1px border pill — `HIDDEN` (`--warn`), `REMOVED` (`--danger`), `DRAFT` (`--text-3`).

---

## 6. Cross-cutting answers

- **Density:** §5.2 — cookie-persisted, CSS-only variants, default Cards.
- **SEO / social:** every doc page emits `og:title` (doc title), `og:description`
  (summary), `og:type=article`, `article:author`, and a **generated OG image**:
  1200×630, `--bg` dark, wordmark top-left, doc title in serif ≤3 lines, bottom mono
  row `● CLAUDE · Opus 4.5 · @mara`. Render server-side with a tiny SVG→PNG template
  (*flagged: needs one server dependency, e.g. resvg; ship text-only OG first if
  it's friction*). Canonical URLs, `sitemap.xml`, RSS at `/feed.xml`.
- **JS-beyond-HTMX flags (decide list):** ① TOC scroll-spy (IntersectionObserver,
  ~10 lines, graceful without) ② clipboard copy (required for the core "reuse"
  action; 3 lines) ③ `/` search hotkey (2 lines) ④ dropdown keyboard loop (~15
  lines) ⑤ OG image rendering (server-side dep). Nothing else exceeds stock
  HTMX + Alpine.
- **Performance budget:** CSS ≤ 20 KB, htmx 14 KB + Alpine 15 KB (gz), one font
  ≤ 60 KB, zero images on listing pages. First paint is real server HTML always.

---

## 7. Token sheet (copy-paste starting point)

```css
:root {
  /* see §2.1 for dark values, §2.2–2.3 for type/space */
  --font-mono: "iA Writer Mono", ui-monospace, "SF Mono", Menlo, Consolas, monospace;
  --font-ui: system-ui, -apple-system, "Segoe UI", sans-serif;
  --font-reader: Charter, "Iowan Old Style", Georgia, "Times New Roman", serif;
  --sp-1: 4px; --sp-2: 8px; --sp-3: 12px; --sp-4: 16px;
  --sp-5: 24px; --sp-6: 32px; --sp-7: 48px; --sp-8: 64px;
  --r-sm: 3px; --r-md: 6px;
  --w-content: 1080px; --w-reader: 42rem;
}
```

