# Patch Queue

Keep local Sub2API changes here until the long-term fork strategy is finalized.

Recommended format:

```text
0001-branding.patch
0002-production-defaults.patch
0003-billing-policy.patch
```

Rules:

- Do not edit upstream source without documenting the change here.
- Keep each patch focused.
- Reapply patches in staging after every upstream upgrade.
- Any billing patch requires a test and reconciliation note.
