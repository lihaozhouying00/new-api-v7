# Billing Rules

## Goal

v7 billing must be auditable enough for commercial operation at 5000+ users.

## Source Of Truth

The financial source of truth is not the request log alone. It is the combination of:

- balance or subscription state
- usage billing records
- payment records
- manual adjustment records
- migration records

Every balance change must be explainable.

## Required Invariants

1. A stable request id should not be charged twice.
2. A usage log without billing effect must be marked as non-billable or failed.
3. A billing effect without a usage log must be detectable by reconciliation.
4. Pricing changes must not mutate historical cost interpretation.
5. Manual admin changes must create operator-visible records.

## Timeout Policy

Define policy before production launch:

| Case | Default policy |
|---|---|
| Upstream returns normal usage | charge by returned usage |
| Upstream returns error before processing | do not charge |
| Upstream timeout after request accepted | require product decision |
| Client disconnect during stream | charge only if upstream usage is known, otherwise follow configured policy |
| Gateway retry after timeout | avoid double charge by stable request key |

## Pricing Policy

Maintain a pricing version. A usage record should keep enough fields to explain the price that was applied at request time.

At minimum record:

- requested model
- upstream model
- group or plan
- input tokens
- output tokens
- cache tokens if available
- image/audio/video dimensions if billed
- rate multiplier
- final cost
- pricing version

## Reconciliation

Daily reconciliation should answer:

- total usage cost by user
- total balance deltas by user
- total payments by user
- negative balances
- users with usage but no billing
- users with billing but no usage
- duplicate request ids

The `migration/reconcile` directory is reserved for these reports.
