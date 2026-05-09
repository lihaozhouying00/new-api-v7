# new-api-v7 Architecture

## Positioning

v7 is a commercial API relay distribution based on Sub2API. It is designed to replace the v6 `new-api + CLIProxyAPI` stack for a 5000+ user target.

The key product decision is to collapse two separate scheduling and billing layers into one gateway layer:

```text
v6:
  new-api -> local CLIProxyAPI -> upstream accounts

v7:
  sub2api -> upstream accounts
```

This makes account scheduling, session affinity, concurrency, usage records, and billing visible in one system.

## Data Plane

```text
Client
  -> Tencent Cloud CLB
  -> Nginx on each node
  -> sub2api on each node
  -> shared PostgreSQL and Redis
  -> upstream AI providers or upstream relay accounts
```

Each API node should be disposable. Node-local state must not be required for business correctness.

## State Ownership

| State | Owner | Storage |
|---|---|---|
| Users | Sub2API | PostgreSQL |
| API keys | Sub2API | PostgreSQL and Redis cache |
| Balances and subscriptions | Sub2API | PostgreSQL |
| Usage logs | Sub2API | PostgreSQL |
| Account pool | Sub2API | PostgreSQL |
| Scheduler snapshots | Sub2API | Redis |
| Sticky sessions | Sub2API | Redis |
| Concurrency slots | Sub2API | Redis |
| Long-term financial records | v7 policy | PostgreSQL plus backups |

## Difference From v6

v6 uses a node-local worker model. Each node has a local `CLIProxyAPI` process and local auth files. CLB chooses the node; local `CLIProxyAPI` chooses the account.

v7 uses a global gateway model. Sub2API instances share PostgreSQL and Redis. The account pool is managed by Sub2API and can be scheduled from any healthy API node.

This is simpler and better aligned with unified billing, but it changes failure isolation:

- v6 local worker failure removes one node from CLB.
- v7 app node failure removes one app node from CLB.
- v7 upstream account failure is generally a shared account state, not a node-local state.

## 5000+ User Design Assumptions

5000 registered users does not mean 5000 concurrent requests. Capacity must be sized from real active concurrency and peak request rate.

Initial production target:

- API nodes: 3 nodes minimum after launch, 2 nodes minimum during early canary.
- API node size: start at 4 vCPU / 8 GB RAM or larger.
- PostgreSQL: managed or dedicated primary with automated backups, start at 8 vCPU / 32 GB RAM for serious launch traffic.
- Redis: managed or dedicated with persistence, start at 4 GB memory and monitor hit rate, evictions, latency.
- CLB: health checks against node-local Nginx or Sub2API health path.
- Nginx: must preserve underscore headers for `session_id`.

These are starting points, not guarantees. Real sizing must come from load tests and production metrics.

## Availability Model

Minimum production:

```text
CLB
  -> api-node-01
  -> api-node-02
  -> api-node-03
shared PostgreSQL
shared Redis
```

Recommended growth path:

- Add API nodes horizontally before increasing application complexity.
- Move PostgreSQL and Redis to managed services or dedicated machines.
- Add read-only reporting replicas only after billing correctness is proven.
- Use backup and restore drills before public launch.

## Billing Correctness Principle

Billing must be treated as financial state. Request logs are not enough.

Required invariants:

- One completed billable request produces at most one billable ledger effect.
- Retries must not double charge the same stable upstream/client request.
- Client disconnects, upstream timeouts, and stream failures need explicit charging policy.
- Balance changes and usage logs must be reconcilable.
- Pricing changes must not silently rewrite historical billing meaning.

See `docs/BILLING-RULES.md`.

## Upgrade Boundary

Sub2API is the upstream kernel. v7 owns:

- version pinning
- production compose files
- environment policy
- Nginx policy
- migration scripts
- business patches
- release notes
- rollback plan

Do not edit upstream files casually. Prefer a patch queue under `patches/` until a formal fork strategy is chosen.
