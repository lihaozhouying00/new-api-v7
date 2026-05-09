# Image Build

## Production Policy

For early staging, a pinned upstream image digest is acceptable.

For commercial production, the preferred path is to build and publish a v7-owned image after the patch and verification process is stable.

## Upstream Build Shape

Sub2API builds the frontend first, then places the frontend artifact under:

```text
backend/internal/web/dist/
```

Use the upstream production Dockerfile:

```text
upstream/sub2api/deploy/Dockerfile
```

That Dockerfile builds the frontend, copies the frontend artifact into the backend tree, and compiles the Go binary with `-tags embed`.

Do not use `upstream/sub2api/backend/Dockerfile` for the commercial gateway image. That Dockerfile builds a backend-only binary without the embedded web UI.

The upstream release workflow uses Node 20, pnpm 9, and Go 1.26.3.

## Manual Build Outline

From `upstream/sub2api`:

```powershell
docker build -f deploy/Dockerfile -t new-api-v7-sub2api:<version> .
```

Then set:

```text
SUB2API_IMAGE=new-api-v7-sub2api:<version>
```

For production, publish the image to your private registry and deploy by digest:

```text
SUB2API_IMAGE=<registry>/new-api-v7-sub2api@sha256:<digest>
```

## CI Requirement

Before using a self-built image for production:

- record upstream commit
- record patch set
- run frontend tests
- run backend tests
- build image
- publish image digest
- deploy digest, not floating tag
