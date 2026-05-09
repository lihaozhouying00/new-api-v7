# Upgrade Policy

## Rule

Never upgrade production by pulling latest.

Every upgrade must pin:

- upstream commit
- image digest
- database migration state
- local patches

## Process

1. Fetch upstream into a separate branch or workspace.
2. Review release notes and changed files.
3. Apply local patches.
4. Run backend tests if tooling is available.
5. Build or pin a staging image.
6. Run staging migration.
7. Run smoke tests.
8. Run billing reconciliation tests.
9. Canary with internal users.
10. Promote to production.

## Patch Policy

Local changes should live in `patches/` until a long-term fork strategy is chosen.

Patch names should be ordered:

```text
0001-branding.patch
0002-production-defaults.patch
0003-billing-policy.patch
```

## Rollback

Application rollback is allowed only when database migrations are backward compatible.

Billing-related migrations require explicit rollback notes and reconciliation.
