# Capacity Plan

## Target

The business target is 5000+ users. System capacity should be planned from peak active users and request concurrency, not only registered users.

## Launch Profile

Recommended starting profile for production launch:

| Component | Starting point |
|---|---|
| API nodes | 3 nodes |
| API node size | 4 vCPU / 8 GB RAM minimum |
| PostgreSQL | 8 vCPU / 32 GB RAM, SSD, automated backup |
| Redis | 4 GB memory minimum, persistence enabled |
| CLB | health check to Nginx or `/health` |
| Nginx | streaming timeouts tuned, buffering off |

For the first staging cluster, keep connection pools conservative. The effective PostgreSQL app connection ceiling is:

```text
api_node_count * DATABASE_MAX_OPEN_CONNS
```

Leave room for migrations, admin tools, backups, dashboards, and emergency shells. Do not size PostgreSQL only for the app pool.

## Growth Profile

When usage grows:

1. Add API nodes.
2. Increase PostgreSQL connection capacity carefully.
3. Tune Redis pool size and max memory policy.
4. Split dashboards and reports away from hot request paths.
5. Add read replicas for analytics only after billing writes are stable.

## Load Test Scenarios

Before public migration, test:

- 50 concurrent streaming requests
- 100 concurrent streaming requests
- 200 concurrent mixed requests
- Codex `/v1/responses`
- Claude `/v1/messages`
- OpenAI `/v1/chat/completions`
- Redis restart behavior
- one API node killed during streams
- one upstream account forced into 429/403

## Metrics For Scaling Decisions

Scale API nodes when:

- CPU p95 exceeds 70 percent for sustained periods
- p95 latency degrades under normal upstream conditions
- connection count approaches Nginx or container limits

Scale PostgreSQL when:

- CPU p95 exceeds 70 percent
- lock wait rises
- slow query count rises
- connection saturation appears

Scale Redis when:

- memory exceeds 70 percent
- evictions occur
- command latency rises
- connection count approaches limits

## Billing And Usage Records

During staging billing verification, prefer:

```text
GATEWAY_USAGE_RECORD_OVERFLOW_POLICY=sync
```

This protects usage logs from being sampled away while you compare gateway usage, user balance changes, subscription usage, and upstream bills. After load testing, decide whether to keep `sync` or tune workers, queue size, and sampling based on measured p95 latency and dropped-task counters.
