# Operations

## Daily Checks

- Sub2API node health
- PostgreSQL CPU, locks, slow queries, disk, connection count
- Redis memory, evictions, latency, connected clients
- error rate by endpoint
- upstream 401/403/429/5xx rate
- billing reconciliation summary
- payment callback failures

## Metrics To Add Before Launch

- request rate by endpoint
- latency p50/p95/p99
- stream duration
- upstream account selection count
- account cooldown count
- API key auth cache hit rate
- Redis command latency
- PostgreSQL query latency
- usage billing failures
- duplicate request id count

## Logs

Production logs must not contain request bodies, OAuth tokens, API keys, or full upstream credentials.

Keep:

- request id
- user id
- API key id prefix or id
- account id
- endpoint
- model
- status code
- upstream status code
- cost
- duration

Mask:

- Authorization
- API keys
- cookies
- OAuth tokens
- refresh tokens
- payment secrets

## Backups

PostgreSQL:

- daily full backup
- point-in-time recovery if available
- restore drill before public launch

Redis:

- persistence enabled if session and scheduler recovery are required
- memory alerts
- eviction disabled or heavily monitored

## Incident Priorities

| Priority | Example |
|---|---|
| P0 | double charging, data loss, all API traffic down |
| P1 | payment broken, major provider unavailable, large user cohort failing |
| P2 | admin UI issue, partial model outage, delayed reports |
| P3 | minor display issue or documentation gap |

## Scale Playbook

When traffic grows:

1. Add API nodes first.
2. Tune PostgreSQL connections.
3. Tune Redis pool and latency.
4. Split reporting queries away from hot request paths.
5. Add read replicas only after write-side billing correctness is stable.
