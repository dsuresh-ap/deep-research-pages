# Deep Research Pages — Project Plan

> **Working product name: Stacks** (as in library stacks). Repo stays
> `deep-research-pages`. Name is pending a domain check; it's a find-and-replace if
> it changes. Full UI design lives in [`docs/design-spec.md`](docs/design-spec.md);
> this plan and that spec are kept in sync.

A free, community-run service where people share the deep-research documents they
get out of AI tools (Claude, ChatGPT, Gemini, Perplexity, etc.) and others can
**search and reuse** that work.

Guiding principles:

- **Simple and boring on purpose.** One language, one deploy artifact, minimal
  moving parts — so that coding agents (and humans) can maintain it confidently.
- **Public-first.** Everything published is meant to be read, indexed, and reused.
- **Cheap to run.** Should sit comfortably in free/near-free tiers while small.

---

## 1. Decisions (locked)

| Area | Choice | Why |
|------|--------|-----|
| Backend language | **Swift 6 + Vapor 4** | User preference; type-safe, single binary, good Docker story. Swift 6.3 already installed. |
| Rendering | **Server-side (Vapor + Leaf)** with light HTMX/Alpine for interactivity | One codebase, great SEO for a public searchable doc site, least to maintain. |
| Database | **PostgreSQL** (via Fluent ORM) | Rock-solid, and its built-in full-text search covers launch needs. |
| Search | **Postgres full-text search** (`tsvector`) at launch; **pgvector** semantic search deferred to Phase 4 | Zero extra infra now; upgrade path preserved. |
| Auth | **OAuth (GitHub + Google)**, login required to submit, anonymous to browse/search | Spam-resistant, real attribution, one integration pattern. |
| Hosting | **Fly.io** | First-class Docker/Swift support, managed Postgres, easy dev/prod app separation. |
| Environments | **dev** and **prod** (separate Fly apps + separate Postgres) | Required minimum; see §6. |

Everything is **one Swift/Vapor repository**. No separate frontend codebase.

---

## 2. Architecture Overview

```
                ┌─────────────────────────────────────────┐
   Browser ───► │  Vapor app (Swift)                        │
  (HTML +       │                                           │
   HTMX)        │  Routes ──► Controllers ──► Services       │
                │     │            │             │           │
                │   Leaf        Fluent        Auth (OAuth)   │
                │  templates      ORM         + Sessions     │
                └──────┬────────────┬───────────────┬────────┘
                       │            │               │
                       ▼            ▼               ▼
                    HTML page   PostgreSQL     GitHub / Google
                                (docs + FTS)      OAuth
```

- **No separate API tier or SPA.** Pages are rendered by Leaf. Interactive bits
  (live search box, tag filtering, "copy markdown" button) use HTMX + a few lines
  of Alpine.js — no build step, no npm.
- A minimal **JSON API** (`/api/v1/...`) is added later (Phase 5) once the HTML
  app is stable, so third parties / agents can query the corpus programmatically.

### Request flow example (search)

1. User types in the search box → HTMX GET `/search?q=...`.
2. `SearchController` runs a Postgres FTS query, ranks by `ts_rank`.
3. Returns an HTML fragment (list of result cards) swapped into the page.

---

## 3. Data Model (initial)

Fluent models / migrations:

- **User**
  - `id` (UUID), `provider` (github|google), `providerUserID`, `username`,
    `displayName`, `avatarURL`, `role` (member|moderator|admin), `createdAt`.
- **Document** — one shared research doc.
  - `id`, `authorID` → User, `title`, `slug` (unique, URL-safe),
    `sourceModel` (e.g. "Claude Opus", "ChatGPT o3" — free text + suggestions),
    `sourceTool` (claude|chatgpt|gemini|perplexity|other),
    `originalPrompt` (optional), `contentMarkdown`, `contentHTML` (rendered cache),
    `summary` (short, author- or auto-generated),
    `status` (draft|published|hidden|removed),
    `searchVector` (tsvector, generated column / trigger),
    `views` (int), `createdAt`, `updatedAt`.
    - `draft` supports the spec's "Save draft" action (§4.4); drafts are visible
      only to their author.
- **Tag** — `id`, `name`, `slug`.
- **DocumentTag** — pivot (`documentID`, `tagID`).
- **Vote** (Phase 3) — `userID`, `documentID`, one row = one upvote.
- **Report** (Phase 3) — moderation: `reporterID`, `documentID`, `reason`, `status`.

Notes:
- Store **Markdown as source of truth**; render to sanitized HTML on save and
  cache it (`contentHTML`) to keep page loads cheap. Re-render on edit.
- `searchVector` is maintained by a Postgres trigger over `title`, `summary`,
  `sourceModel`, tags, and `contentMarkdown` (weighted A/B/C/D).
- **Sanitize rendered HTML** (no raw script/iframe) — content is user-submitted.

---

## 4. Tech Stack Detail

**Backend**
- Swift 6.3, Vapor 4
- Fluent + `fluent-postgres-driver`
- Leaf (templating)
- `vapor/leaf` + a Markdown lib (e.g. **swift-markdown** by Apple, or `Ink`) →
  render Markdown to HTML; sanitize with an allowlist.
- **Server-side syntax highlighting** at render time (Splash, or highlight.js run
  once and cached in `contentHTML`) — no client-side highlighter. See spec §4.3.
- OAuth via `vapor/jwt` + `imperial` (or hand-rolled OAuth2 flow — small, well-understood).
- Sessions for logged-in state (Fluent session driver or Redis later).

**Frontend (no build step)** — full design in [`docs/design-spec.md`](docs/design-spec.md)
- Leaf templates + one hand-written CSS file driven by custom-property tokens
  (spec §7). Dark-default "darkroom" theme + light "paper"; theme persisted in a
  cookie so the server renders the right one (no flash).
- **Fonts:** self-hosted **iA Writer Mono** (OFL, apparatus + code) + system sans
  (UI/chrome) + system serif stack `Charter/Georgia` (reader body). Degrades
  gracefully if the one webfont is dropped.
- **HTMX** for partial updates (search, filters, infinite scroll, Markdown preview).
- **Alpine.js** for tiny interactions (dropdowns, copy button, theme toggle).
- **Approved client-JS beyond HTMX/Alpine** (spec §6, all graceful-degrading):
  TOC scroll-spy, clipboard copy, `/` search hotkey, dropdown keyboard nav.
- Served as static assets from `Public/`.

**Data / infra**
- PostgreSQL 16 (Fly Postgres in cloud; Docker Compose locally).
- Migrations via Fluent (`swift run App migrate`).

**Tooling**
- Docker (multi-stage build → slim runtime image).
- `docker-compose.yml` for local dev (app + Postgres).
- GitHub Actions for CI (build + test) and deploy.

---

## 5. Repository Layout

```
deep-research-pages/
├── Package.swift
├── Sources/
│   └── App/
│       ├── configure.swift          # DB, middleware, sessions, routes wiring
│       ├── entrypoint.swift
│       ├── Models/                  # User, Document, Tag, ...
│       ├── Migrations/              # Fluent migrations
│       ├── Controllers/            # Home, Documents, Search, Auth, Moderation
│       ├── Services/               # MarkdownRenderer, Search, OAuth
│       ├── DTOs/                   # request/response + Leaf contexts
│       └── Middleware/             # auth, error, security headers
├── Resources/Views/                # Leaf templates (.leaf)
├── Public/                         # css, htmx.min.js, alpine.min.js, favicon
├── Tests/AppTests/
├── docker-compose.yml              # local: app + postgres
├── Dockerfile                      # multi-stage prod build
├── fly.dev.toml                    # Fly config — dev app
├── fly.prod.toml                   # Fly config — prod app
├── .github/workflows/ci.yml
├── .github/workflows/deploy.yml
└── PLAN.md
```

---

## 6. Environments & Deployment (Fly.io)

Two fully separate stacks:

| | dev | prod |
|-|-----|------|
| Fly app | `deep-research-pages-dev` | `deep-research-pages` |
| Postgres | `drp-db-dev` | `drp-db-prod` |
| URL | `dev.<domain>` (or `*.fly.dev`) | `<domain>` |
| Config | `fly.dev.toml` | `fly.prod.toml` |
| Secrets | `flyctl secrets ... -a ...-dev` | `...-a` prod app |

**Secrets** (set via `flyctl secrets set`, never committed):
`DATABASE_URL`, `GITHUB_CLIENT_ID/SECRET`, `GOOGLE_CLIENT_ID/SECRET`,
`SESSION_SECRET`, `APP_ENV`.

**Local dev** = `docker-compose up` (Postgres) + `swift run` (or app in compose).
Local uses a `.env` file (gitignored). Provide `.env.example`.

**Deploy flow**
- Push to `main` → CI builds + tests → deploy to **dev** automatically.
- Deploy to **prod** on a tagged release (e.g. `v*`) or manual workflow dispatch
  (approval gate). Migrations run as a Fly release command.

---

## 7. Build Phases

Each phase is independently shippable. Coding agents can pick up a phase at a time.

**Phase 0 — Scaffold & Hello World** ✅ target first
- `swift package init` Vapor app, Fluent + Postgres, Leaf.
- `docker-compose.yml`, `Dockerfile`, `.env.example`.
- One Leaf page renders "it works" with data from Postgres.
- Deploy dev app to Fly; confirm dev URL is live. CI green.
- *Done when:* dev site is publicly reachable and CI passes.

**Phase 1 — Core content (read + write)**
- User, Document, Tag models + migrations.
- Submit form (Markdown textarea + metadata) → render + sanitize → store.
- Document detail page (rendered HTML, metadata, "copy Markdown" button).
- Home/listing page (recent docs), tag pages.
- *Done when:* a logged-out visitor can read docs; seed data renders.

**Phase 2 — Auth**
- GitHub + Google OAuth, sessions, `@currentUser` in templates.
- Gate submit/edit behind login; author owns their docs.
- Basic profile page (a user's docs).
- *Done when:* login works in dev; only logged-in users can submit.

**Phase 3 — Search & discovery**
- Postgres FTS: `searchVector` trigger + weighted ranking.
- Search page + HTMX live results; filter by tool/tag/model.
- Sort by relevance / newest / most-viewed. Upvotes + report/moderation basics.
- *Done when:* search returns ranked, filterable results.

**Phase 4 — Polish & prod launch**
- Security headers, rate limiting on submit, spam heuristics.
- SEO: sitemap.xml, OpenGraph tags (text-first; generated share images optional,
  see §8), RSS feed of new docs at `/feed.xml`.
- Prod Fly app + prod Postgres + custom domain + TLS.
- Backups configured; basic uptime/health check.
- *Done when:* prod is live on the real domain.

**Phase 5 — Community & API (post-launch)**
- Public JSON API (`/api/v1/documents`, `/api/v1/search`) for agents/tools.
- pgvector semantic search (embeddings) alongside FTS.
- Collections/folders, comments, contributor leaderboard, "import from share link".

---

## 8. Open Questions / To Decide Later

1. **Domain.** Working product name is **Stacks** (design spec §top). Still need to
   confirm a domain is available before we commit — alternates the spec suggests:
   *Deepstacks*, *Openstacks*, *The Reading Room*. Repo stays `deep-research-pages`.
2. **Content policy / moderation depth.** How strict at launch? Start with
   report-and-remove + admin review; revisit if abuse appears.
3. **PII / secrets scrubbing.** Deep-research docs sometimes contain private info.
   Spec ships an always-visible submit-time warning (§4.4); still open whether to
   add lightweight secret/email detection.
4. **OG image rendering.** Spec §6 wants generated 1200×630 share images, which
   needs one server dependency (e.g. resvg for SVG→PNG). Ship **text-only OG tags
   first**; add generated images in Phase 4/5 if worth the dependency.

**Resolved by the design spec:**
- **Content license** — contributors publish under **CC BY 4.0**; surfaced on the
  submit form, login, and footer. (Repo code license is separate, in `LICENSE`.)
- **AI attribution** — `sourceTool` dropdown (claude|chatgpt|gemini|perplexity|other)
  + free-text `sourceModel`; badged as a colored dot + written-out name, never the
  vendor's logo (spec §5.1).

---

## 9. Immediate Next Steps

1. **Execute Phase 0** (scaffold → dev deploy → CI green) — in progress.
2. Check domain availability for **Stacks** (or an alternate) before prod.
3. Register OAuth apps (GitHub + Google) for dev callback URLs.
4. Install `flyctl`, create the two Fly apps + two Postgres clusters.
