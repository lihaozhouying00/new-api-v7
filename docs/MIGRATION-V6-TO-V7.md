# Migration From v6 To v7

## Strategy

Do not do a direct in-place database upgrade. v6 and v7 have different product models.

Use parallel operation:

```text
api.example.com        -> v6 production
v7-test.example.com    -> v7 staging
v7-canary.example.com  -> v7 limited production canary
```

## Mapping

| v6 concept | v7 concept | Migration rule |
|---|---|---|
| user | user | migrate or recreate |
| token | API key | migrate if compatible, otherwise regenerate |
| quota | balance or subscription quota | reconcile and import |
| group | group / plan | map manually first |
| channel | account / upstream account | rebuild in v7 |
| local-cliproxy | none | remove in v7 |
| CLIProxyAPI auth files | Sub2API accounts | re-import as v7 accounts if supported |
| logs | usage logs | archive v6, start new v7 logs |
| orders | financial records | archive and import balance only after reconciliation |
| model ratio | pricing rules | rebuild and test |

## Recommended Phases

### Phase 1: Inventory

Export from v6:

- users
- tokens
- balances
- subscriptions
- active plans
- model prices
- active channels
- recent billing logs
- orders and top-ups

### Phase 2: Dry Import

Import into an isolated v7 database:

- users
- API keys
- balances
- plans
- accounts

Run reconciliation reports before any user traffic.

### Phase 3: Internal Canary

Use internal users only:

- Codex CLI
- Claude Code
- Gemini CLI
- OpenAI-compatible SDKs

Check request success, stream stability, sticky session behavior, and billing.

### Phase 4: Limited External Canary

Move a small user cohort to v7 by issuing new v7 keys.

Keep v6 keys active until v7 billing has been reconciled.

### Phase 5: Cutover

Only cut over the main domain after:

- v7 billing matches expected results
- account scheduling is stable
- Redis and PostgreSQL metrics are normal
- rollback has been rehearsed

## Historical Logs

Do not import all v6 request logs by default. Keep v6 as a read-only archive and start v7 logs from the migration date.

Financial history should be handled separately:

- total paid
- balance before migration
- balance imported to v7
- operator
- import timestamp
- reconciliation checksum

## Rollback Rules

If a user is moved to v7 and then rolled back to v6, avoid double credit or double charge. Keep a migration ledger with:

- user id
- old token id
- new API key id
- balance moved
- migration time
- rollback time, if any
