# new-api-v7 Project Progress

更新日期：2026-05-09

## 当前定位

`new-api-v7` 是基于 Sub2API 的商业 API 中转项目骨架，用来替代 v6 的 `new-api + CLIProxyAPI` 两层架构。

目标不是直接把上游 Sub2API 原样上线，而是把它作为统一网关核心，外层由本项目负责生产部署、配置策略、迁移、计费核对、安全边界、运维文档和后续商业补丁。

## 当前架构结论

- v7 目标架构仍然支持分布式节点。
- 多个 Sub2API 实例可以挂在腾讯云 CLB 后面。
- API 节点共享 PostgreSQL 和 Redis。
- CLIProxyAPI 不再是主生产链路的必需组件。
- PostgreSQL 承担用户、API key、账号池、计费、支付和审计数据。
- Redis 承担调度缓存、并发控制、会话限制、限速缓存和热点状态。

## 已完成

- 已创建 v7 项目骨架。
- 已拉取上游 Sub2API 到 `upstream/sub2api`。
- 上游来源：`https://github.com/Wei-Shaw/sub2api.git`
- 当前上游 commit：`dbc8ae658cfc1c012160752582925e45115e2f3a`
- 已记录在 `UPSTREAM.lock`。
- 已保留 LGPL-3.0 相关说明和第三方声明入口。
- 已创建部署模板：
  - `deploy/docker-compose-shared.yml`
  - `deploy/docker-compose-node.yml`
  - `deploy/nginx/sub2api.conf`
  - `deploy/env/env.shared.example`
  - `deploy/env/env.node.example`
- 已创建运维脚本：
  - `deploy/scripts/generate-secrets.ps1`
  - `deploy/scripts/audit-config.ps1`
  - `deploy/scripts/smoke-test.ps1`
- 已创建架构、部署、容量、迁移、计费、安全、升级、运维文档。

## 已修复的 staging 前问题

### 镜像构建

已修正 `docs/IMAGE-BUILD.md`。

现在要求使用上游生产 Dockerfile：

```powershell
cd upstream/sub2api
docker build -f deploy/Dockerfile -t new-api-v7-sub2api:<version> .
```

原因：`backend/Dockerfile` 只构建后端，不会内嵌前端。商业镜像必须使用 `deploy/Dockerfile`，它会构建前端并用 `-tags embed` 编译后端。

### Nginx

已修正 `deploy/nginx/sub2api.conf`。

当前配置支持：

- `underscores_in_headers on;`
- `session_id` 透传
- `X-Session-ID` 透传
- WebSocket `Upgrade` / `Connection` 头
- 长连接和流式响应的超时时间

这主要是为了兼容 Codex/OpenAI Responses 相关长连接路径。

### 健康检查

已明确 `/health` 只是 liveness，不是 readiness。

`/health` 只能说明进程能响应，不能证明 PostgreSQL、Redis、迁移、账号调度和计费写入正常。

staging readiness 必须跑带 API key 的 smoke test。

### Smoke Test

`deploy/scripts/smoke-test.ps1` 已覆盖：

- `/health`
- `/v1/models`
- `/v1/chat/completions`
- `/v1/responses`

如果 staging key 暂时不支持 Responses，可以使用：

```powershell
.\scripts\smoke-test.ps1 -BaseUrl https://v7-test.example.com -ApiKey sk-... -SkipResponses
```

### 计费统计

`deploy/env/env.shared.example` 已设置：

```text
GATEWAY_USAGE_RECORD_OVERFLOW_POLICY=sync
```

原因：staging 计费验证阶段优先保证使用量记录不被采样丢弃。压测完成后，再决定是否切换为 `sample` 或调整 worker/queue。

### 连接池

staging 起步连接池已调保守：

```text
DATABASE_MAX_OPEN_CONNS=50
DATABASE_MAX_IDLE_CONNS=10
REDIS_POOL_SIZE=512
REDIS_MIN_IDLE_CONNS=16
```

三节点时 PostgreSQL 理论 app 连接上限约为：

```text
api_node_count * DATABASE_MAX_OPEN_CONNS
```

## 已验证

- `deploy/scripts/audit-config.ps1` PowerShell 语法通过。
- `deploy/scripts/generate-secrets.ps1` PowerShell 语法通过。
- `deploy/scripts/smoke-test.ps1` PowerShell 语法通过。
- 上游 `upstream/sub2api` 当前工作区干净。
- v6 `new-api-v6` 当前工作区干净，未被误改。
- 上游 `git fsck --full` 曾验证通过。

## 当前未验证

本机缺少以下工具，所以还没有完成真实构建和容器级 smoke：

- Docker
- Nginx
- pnpm
- Go 1.26.3 toolchain

因此还未执行：

- `docker build -f deploy/Dockerfile ...`
- `docker compose up`
- `nginx -t`
- Go backend tests
- frontend build/tests
- 真实 authenticated smoke test

## 晚上继续建议顺序

1. 从 GitHub 拉取 v7 仓库。
2. 初始化上游 submodule：

```powershell
git submodule update --init --recursive
```

3. 进入 `deploy` 目录，复制 env 模板：

```powershell
Copy-Item env/env.shared.example env/env.shared
Copy-Item env/env.node.example env/env.node
```

4. 生成并填写密钥：

```powershell
.\scripts\generate-secrets.ps1
```

5. 临时 staging 可以显式允许 `latest`：

```powershell
.\scripts\audit-config.ps1 -SharedEnv env/env.shared -NodeEnv env/env.node -AllowLatestForStaging
```

6. 更推荐先构建自有 staging 镜像：

```powershell
cd ..\upstream\sub2api
docker build -f deploy/Dockerfile -t new-api-v7-sub2api:staging .
```

7. 单节点启动后，先跑：

```powershell
.\scripts\smoke-test.ps1 -BaseUrl http://127.0.0.1:8080 -SkipAuthenticated
```

8. 配好账号和 API key 后，再跑 authenticated smoke。
9. 单节点稳定后，再接入第二节点和 CLB。
10. staging 期间重点核对计费：请求日志、余额扣减、订阅用量、上游账单、重复 request id。

## 注意事项

- staging/local 不能连接 v6 production database。
- production 不能使用 `weishaw/sub2api:latest`。
- production 必须 pin image digest。
- PostgreSQL 和 Redis 必须走私网。
- 真实 env 和密钥文件不要提交。
- 上游 Sub2API 后续改动优先通过 `UPSTREAM.lock` 和 patch 队列管理，不要直接在上游目录里做不可追踪修改。
