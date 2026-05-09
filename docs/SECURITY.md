# Security

## Network Boundaries

Only CLB/Nginx should be public.

Private only:

- PostgreSQL
- Redis
- admin-only maintenance endpoints
- backup storage

Sub2API should bind to private or loopback addresses behind Nginx where possible.

## Secrets

Required production secrets:

- database password
- Redis password
- JWT secret
- TOTP encryption key
- admin password
- OAuth client secrets
- payment provider secrets

Never commit real values. Use `deploy/env/env.shared.example` and `deploy/env/env.node.example` as templates only.

## Nginx

Keep:

```nginx
underscores_in_headers on;
```

Forward:

- `Authorization`
- `X-Request-ID`
- `X-Forwarded-For`
- `X-Forwarded-Proto`
- `session_id`
- `X-Session-ID`

## Upstream Allowlist

For production, prefer enabling Sub2API URL allowlist controls. Only allow expected upstream hosts.

Private hosts should be disabled unless a trusted internal upstream relay is deliberately used.

## Admin Surface

Admin accounts must use strong passwords and 2FA. Restrict admin access by IP at Nginx or CLB if feasible.

## License

Sub2API is licensed under LGPL-3.0 in the upstream repository. Keep notices and license terms intact when distributing images, binaries, or modified source.
