# Roadmap

## Milestone 1: Production Skeleton

- Pin upstream Sub2API.
- Create v7 architecture and deployment templates.
- Run one local or staging node.
- Verify `/health`.

## Milestone 2: Staging Gateway

- Start shared PostgreSQL and Redis.
- Run two Sub2API nodes.
- Put Nginx in front.
- Run authenticated smoke tests.
- Verify `session_id` and `X-Session-ID` behavior.

## Milestone 3: Commercial Configuration

- Define plans and user groups.
- Define model pricing.
- Configure API key policy.
- Configure payment provider.
- Configure account groups and upstream accounts.

## Milestone 4: Billing Verification

- Create a billing fixture set.
- Test success, error, timeout, retry, and client disconnect cases.
- Generate daily reconciliation reports.
- Compare with expected business pricing.

## Milestone 5: v6 Migration Rehearsal

- Export v6 users and balances.
- Dry import into v7 staging.
- Reconcile imported balances.
- Issue test v7 keys to internal users.

## Milestone 6: Canary

- Move a small external user group.
- Keep v6 rollback available.
- Compare support tickets, success rate, latency, and billing.

## Milestone 7: Production Cutover

- Freeze v6 migration window.
- Backup v6 and v7 databases.
- Move main traffic gradually.
- Keep v6 read-only archive.
