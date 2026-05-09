# Deployment Templates

Run commands from this `deploy` directory so compose paths and env files resolve predictably.

## Prepare Env Files

```powershell
Copy-Item env/env.shared.example env/env.shared
Copy-Item env/env.node.example env/env.node
.\scripts\generate-secrets.ps1
```

Fill the generated values into `env/env.shared`.

## Audit Config

```powershell
.\scripts\audit-config.ps1 -SharedEnv env/env.shared -NodeEnv env/env.node
```

Temporary staging with `SUB2API_IMAGE=weishaw/sub2api:latest` must be explicit:

```powershell
.\scripts\audit-config.ps1 -SharedEnv env/env.shared -NodeEnv env/env.node -AllowLatestForStaging
```

## Start Shared Services For Staging

Production should normally use managed PostgreSQL and Redis. For staging:

```powershell
docker compose --env-file env/env.shared -f docker-compose-shared.yml up -d
```

## Start One API Node

```powershell
docker compose --env-file env/env.shared --env-file env/env.node -f docker-compose-node.yml up -d
```

## Smoke Test

Health only:

```powershell
.\scripts\smoke-test.ps1 -BaseUrl http://127.0.0.1:8080 -SkipAuthenticated
```

Authenticated:

```powershell
.\scripts\smoke-test.ps1 -BaseUrl https://v7-test.example.com -ApiKey sk-...
```

If the selected staging key does not have access to the Responses API, keep the model and chat checks enabled and skip only the Responses check:

```powershell
.\scripts\smoke-test.ps1 -BaseUrl https://v7-test.example.com -ApiKey sk-... -SkipResponses
```

## Production Notes

- Pin `SUB2API_IMAGE` to a digest.
- Keep PostgreSQL and Redis on private network addresses.
- Put Nginx in front of Sub2API.
- Keep `underscores_in_headers on;` in Nginx.
- Keep WebSocket upgrade headers in Nginx for Responses routes.
