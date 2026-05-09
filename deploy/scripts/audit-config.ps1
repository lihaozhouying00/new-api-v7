param(
  [string]$SharedEnv = "deploy/env/env.shared",
  [string]$NodeEnv = "deploy/env/env.node",
  [switch]$AllowLatestForStaging
)

$ErrorActionPreference = "Stop"

function Read-EnvFile {
  param([string]$Path)
  $map = @{}
  if (!(Test-Path $Path)) {
    throw "Missing env file: $Path"
  }
  Get-Content $Path | ForEach-Object {
    $line = $_.Trim()
    if ($line -eq "" -or $line.StartsWith("#")) { return }
    $idx = $line.IndexOf("=")
    if ($idx -le 0) { return }
    $key = $line.Substring(0, $idx).Trim()
    $value = $line.Substring($idx + 1).Trim()
    $map[$key] = $value
  }
  return $map
}

function Require-Key {
  param($Map, [string]$Key)
  if (!$Map.ContainsKey($Key) -or [string]::IsNullOrWhiteSpace($Map[$Key]) -or $Map[$Key] -like "*<*") {
    throw "Required key is missing or placeholder: $Key"
  }
}

$shared = Read-EnvFile $SharedEnv
$node = Read-EnvFile $NodeEnv

@(
  "SUB2API_IMAGE",
  "DATABASE_HOST",
  "DATABASE_PASSWORD",
  "REDIS_HOST",
  "REDIS_PASSWORD",
  "ADMIN_EMAIL",
  "ADMIN_PASSWORD",
  "JWT_SECRET",
  "TOTP_ENCRYPTION_KEY"
) | ForEach-Object { Require-Key $shared $_ }

@("NODE_NAME", "BIND_HOST", "HOST_HTTP_PORT") | ForEach-Object { Require-Key $node $_ }

if (($shared["SUB2API_IMAGE"] -match ":latest$") -and !$AllowLatestForStaging) {
  throw "SUB2API_IMAGE must not use latest in production"
}

if (($shared["SUB2API_IMAGE"] -match ":latest$") -and $AllowLatestForStaging) {
  Write-Warning "SUB2API_IMAGE uses latest. This is allowed only for temporary staging."
}

if ($shared.ContainsKey("GATEWAY_USAGE_RECORD_OVERFLOW_POLICY") -and $shared["GATEWAY_USAGE_RECORD_OVERFLOW_POLICY"] -ne "sync") {
  Write-Warning "GATEWAY_USAGE_RECORD_OVERFLOW_POLICY is not sync. Verify dropped usage-record behavior before billing traffic."
}

if ($shared["SECURITY_URL_ALLOWLIST_ENABLED"] -ne "true") {
  Write-Warning "SECURITY_URL_ALLOWLIST_ENABLED is not true"
}

if ($shared["SECURITY_URL_ALLOWLIST_ALLOW_PRIVATE_HOSTS"] -eq "true") {
  Write-Warning "Private upstream hosts are allowed. Use only if intentional."
}

Write-Output "Config audit passed"
