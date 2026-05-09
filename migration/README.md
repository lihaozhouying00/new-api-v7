# Migration Workspace

This directory is reserved for v6-to-v7 migration tooling.

```text
export-v6/      scripts that read v6 data
import-v7/      scripts that write v7 data
reconcile/      reports comparing v6 and v7 financial state
```

Initial policy:

- migrate active users and balances carefully
- recreate account pools in v7
- archive historical logs instead of bulk importing all logs
- keep a migration ledger for every balance movement
