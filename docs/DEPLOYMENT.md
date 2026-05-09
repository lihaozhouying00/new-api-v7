# Deployment

## Environments

Use three environments:

| Environment | Purpose | Database |
|---|---|---|
| local | developer validation | local or disposable |
| staging | canary and migration rehearsal | isolated staging DB |
| production | real users and billing | production DB |

Never connect staging or local v7 to the v6 production database.

## Production Topology

```text
Tencent Cloud CLB
  -> node-01 Nginx -> sub2api
  -> node-02 Nginx -> sub2api
  -> node-03 Nginx -> sub2api

sub2api nodes
  -> shared PostgreSQL
  -> shared Redis
```

## Shared Services

For development or a small staging environment, `deploy/docker-compose-shared.yml` can start PostgreSQL and Redis.

For production, prefer managed PostgreSQL and Redis, or run them on dedicated private-network machines with backup and monitoring.

## Node Services

Each API node runs:

- Nginx
- Sub2API container

Each node reads:

- `deploy/env/env.shared`
- `deploy/env/env.node`

Create local copies from:

```powershell
Copy-Item deploy/env/env.shared.example deploy/env/env.shared
Copy-Item deploy/env/env.node.example deploy/env/env.node
```

Then fill secrets and node-specific values.

## Image Policy

Production must pin the Sub2API image.

Allowed:

```text
SUB2API_IMAGE=weishaw/sub2api@sha256:<digest>
```

Temporary staging only:

```text
SUB2API_IMAGE=weishaw/sub2api:latest
```

Do not use `latest` for production traffic.

## Nginx Requirement

Sub2API sticky sessions can rely on headers such as `session_id`. Nginx must allow underscore headers:

```nginx
underscores_in_headers on;
```

Codex/OpenAI Responses can use WebSocket paths. Nginx must also forward `Upgrade` and `Connection` headers for those routes.

Use `deploy/nginx/sub2api.conf` as the starting point.

## Startup Order

1. Prepare PostgreSQL and Redis.
2. Generate secrets with `deploy/scripts/generate-secrets.ps1`.
3. Fill `deploy/env/env.shared`.
4. Fill `deploy/env/env.node` on each node.
5. Run config audit.
6. Start Sub2API on one staging node.
7. Verify `/health` as liveness only.
8. Run authenticated API smoke tests against the first node.
9. Add a second staging node.
10. Run the same smoke tests through CLB.
11. Only then attach production CLB.

## Health Checks

Base liveness:

```text
GET /health
```

`/health` only proves the process can respond. It does not prove PostgreSQL, Redis, migrations, account scheduling, or billing writes are ready.

Staging and production readiness smoke tests must also cover:

- `/v1/models`
- `/v1/messages`
- `/v1/responses`
- `/v1/chat/completions`
- `/backend-api/codex/responses`

For CLB, use `/health` only as a cheap liveness probe. Keep a separate deployment gate that runs the authenticated smoke tests before a node receives real traffic.

## Rollback

Before every production upgrade:

- record current Sub2API image digest
- backup PostgreSQL
- snapshot Redis if persistence is used
- save env files
- save Nginx config
- run smoke tests on staging

Rollback means returning traffic to the previous image and database state. Billing migrations need a separate rollback plan because financial writes may not be safely reversible.
