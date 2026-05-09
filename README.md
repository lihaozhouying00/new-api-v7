# new-api-v7

`new-api-v7` is the commercial distribution layer for a Sub2API-based API relay platform. It is intended to replace the v6 `new-api + CLIProxyAPI` stack with a simpler multi-instance gateway architecture for 5000+ users.

The upstream gateway source is kept under `upstream/sub2api` and pinned in `UPSTREAM.lock`. This repository owns production deployment, configuration policy, migration, operations, security, and future business patches.

## Goal

- Replace the v6 two-layer relay stack with `sub2api` as the unified gateway.
- Remove the mandatory `CLIProxyAPI` runtime from the main production path.
- Run multiple stateless API nodes behind Tencent Cloud CLB.
- Use shared PostgreSQL and Redis as the cluster state layer.
- Make billing, usage records, scheduling, sticky sessions, API keys, and account pools visible in one system.
- Keep the upstream project upgradeable by pinning versions and isolating local patches.

## Target Topology

```text
Client / Claude Code / Codex CLI / Gemini CLI / OpenAI SDK
  -> Tencent Cloud CLB
  -> node-local Nginx
  -> node-local sub2api
  -> shared PostgreSQL
  -> shared Redis
  -> upstream AI accounts and APIs
```

There is no `local-cliproxy` channel and no required node-local `CLIProxyAPI` worker in the v7 target architecture.

## Repository Layout

```text
upstream/sub2api/          pinned upstream source
patches/                  local patch queue, applied only after review
deploy/                   production compose, nginx, env, and scripts
docs/                     architecture, deployment, migration, security, ops
migration/                v6 export, v7 import, and reconciliation workspace
ci/                       future image build and test workflows
```

## First Milestone

The first milestone is not a full rewrite. It is a controlled production skeleton:

1. Pin Sub2API upstream.
2. Define v7 architecture and deployment boundaries.
3. Provide shared PostgreSQL/Redis and per-node app deployment templates.
4. Provide Nginx config that preserves `session_id` style headers.
5. Define v6-to-v7 migration and billing verification rules.
6. Run a separate test domain before any production cutover.

## Important Constraints

- Do not use `weishaw/sub2api:latest` directly in production.
- Do not attach v7 to the v6 production database.
- Do not try to preserve the v6 `local-cliproxy` rule in v7 unless a separate compatibility bridge is explicitly designed.
- Keep PostgreSQL, Redis, admin secrets, OAuth secrets, and payment secrets private.
- Treat usage billing as a financial ledger, not only a request log.

## Current Upstream

See `UPSTREAM.lock` for the pinned source, commit, and license notes.

## Key Documents

- `docs/ARCHITECTURE.md`
- `docs/CAPACITY-PLAN.md`
- `docs/DEPLOYMENT.md`
- `docs/IMAGE-BUILD.md`
- `docs/MIGRATION-V6-TO-V7.md`
- `docs/BILLING-RULES.md`
- `docs/ROADMAP.md`
- `docs/PROJECT-PROGRESS.md`
