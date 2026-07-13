# Frontend Design Brief — Deep Research Pages

## What to produce
A **frontend design spec** for the web app described below. I want:
1. A **design system**: typography scale, color tokens (light + dark), spacing
   scale, radius/shadow, and the core UI components with their states.
2. **Page-by-page layouts** for every screen in §Pages, described as annotated
   wireframes (ASCII/markdown is fine) + notes on hierarchy, responsive behavior,
   and empty/loading/error states.
3. A short **art-direction rationale**: the intended feel and the 2–3 choices that
   make it not look like a generic template.

Deliver as a single Markdown document. Do NOT write application code — this is a
spec a developer/coding-agent will implement.

## Hard technical constraints (the spec MUST fit these)
- The site is **server-rendered HTML** (Swift/Vapor + Leaf templates).
- Interactivity is **HTMX** (partial page/fragment swaps) + a little **Alpine.js**.
- **No React/Vue/Svelte, no npm build step, no CSS framework required.** Assume
  hand-written CSS (custom properties for tokens) or, at most, a tiny classless
  base like Pico.css. Design components as **semantic HTML + CSS**.
- Must be **accessible** (WCAG AA: contrast, focus states, keyboard nav, reduced
  motion) and **responsive** (mobile-first, works down to ~360px).
- Support **light and dark mode** via CSS custom properties.
- Fast and lightweight — this is a public, SEO-important content site. Prefer
  system font stack or at most one self-hosted webfont. No heavy imagery.

## The product
A free, community-run site where people share the long "deep research" documents
they get out of AI tools (Claude, ChatGPT, Gemini, Perplexity), so others can
**search and reuse** that work. Content is long-form Markdown rendered to HTML.
Anyone can read/search; you log in (GitHub/Google) to submit. The reading
experience for long documents is the heart of the product — treat it like a
best-in-class long-form reader (think: clean, calm, generous typography,
great code blocks, easy scanning).

## Tone / feel
Trustworthy, calm, "library / research archive" — content-first, low chrome,
not a flashy startup landing page. Text and search are the product. Pick a
distinctive but restrained visual identity (one accent color, confident type).

## Pages / screens to spec
1. **Home / listing** — recent + notable docs as cards; prominent search entry;
   tool/tag filters. Show how the card conveys: title, summary, source tool
   (Claude/ChatGPT/etc.) + model, author, tags, upvotes, views, date.
2. **Search results** — HTMX-driven live results; query box, filter/sort controls
   (relevance / newest / most-viewed; filter by tool, tag, model); result cards;
   empty state; "no results" state.
3. **Document detail** — the long-form reader. Header (title, source tool+model,
   author, date, tags, upvote, copy-Markdown button, optional original prompt in a
   collapsible), then rendered Markdown body with excellent typographic treatment
   of headings, lists, tables, blockquotes, and code blocks. Consider a table of
   contents / reading affordances for long docs.
4. **Submit / edit doc** — Markdown editor (textarea + live preview via HTMX),
   metadata fields (title, source tool dropdown, model free-text, tags, summary,
   optional prompt). Include a submit-time notice to scrub private info/secrets.
5. **Auth / login** — minimal "Continue with GitHub / Google" screen.
6. **Profile** — a user's published docs + basic identity (avatar, name).
7. **Tag page** — docs for a tag (a filtered listing variant).
8. **Moderation (admin)** — simple queue of reported docs with approve/hide/remove.
9. **Global shell** — header (logo, search, submit CTA, auth state), footer,
   404/error page.

## Component inventory to define (with states: default/hover/focus/active/disabled,
plus loading + empty where relevant)
Buttons (primary/secondary/ghost), links, search input + filter chips, dropdown/
select, tag pill, document card, upvote control, avatar, badge (source tool),
form fields + validation, toast/flash message, pagination or infinite-scroll
sentinel, modal/collapsible, code block, table.

## Also address
- **Source-tool visual identity**: a consistent way to badge which AI a doc came
  from (Claude / ChatGPT / Gemini / Perplexity / Other) without using their
  trademarks in a misleading way.
- **Density**: cards vs. compact list toggle for browsing lots of docs.
- **SEO/social**: what the OpenGraph/share card should show.

## Constraints on the spec itself
Keep it implementable and specific: give real values (px/rem, hex/HSL tokens,
font sizes), not vague adjectives. Where you make a strong choice, say why in one
line. Flag anything that would require JS beyond HTMX/Alpine so we can decide.
