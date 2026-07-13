# Stacks

An open, community-run archive of AI deep-research documents (from Claude, ChatGPT,
Gemini, Perplexity, …) that anyone can **search and reuse**. Free and public.

> Repo name is `deep-research-pages`; the product's working name is **Stacks**.
> See [`PLAN.md`](PLAN.md) for the roadmap and [`docs/design-spec.md`](docs/design-spec.md)
> for the frontend design.

## Stack

- **Backend/Frontend:** Swift 6 + [Vapor 4](https://vapor.codes), server-rendered
  [Leaf](https://docs.vapor.codes/leaf/getting-started/) templates (HTMX + Alpine later).
- **Database:** PostgreSQL via [Fluent](https://docs.vapor.codes/fluent/overview/).
- **Hosting:** [Fly.io](https://fly.io) — separate `dev` and `prod` apps.

One Swift codebase, no npm/build step. Designed to be maintainable by coding agents.

## Local development

Requires the Swift 6.3 toolchain, Docker (for Postgres), and `docker-compose`.

```sh
# 1. Start Postgres
docker-compose up -d

# 2. Configure environment
cp .env.example .env        # defaults match docker-compose.yml

# 3. Run (auto-migrates on boot outside production)
swift run App serve
```

Open http://localhost:8080 — the Phase 0 page confirms Vapor + Leaf + Postgres are wired up.

- Run tests: `swift test` (needs the Postgres container running)
- Run migrations manually: `swift run App migrate`

## Deployment

Two Fly.io apps share one Dockerfile:

```sh
fly deploy -c fly.dev.toml     # dev
fly deploy -c fly.prod.toml    # prod
```

Migrations run automatically as the Fly `release_command`. Secrets
(`DATABASE_URL`, OAuth creds, `SESSION_SECRET`) are set per app via `fly secrets set`.

## License

Code: see [`LICENSE`](LICENSE). Submitted research documents are shared under CC BY 4.0.
