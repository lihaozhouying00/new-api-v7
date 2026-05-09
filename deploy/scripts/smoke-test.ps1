param(
  [string]$BaseUrl = "http://127.0.0.1:8080",
  [string]$ApiKey = "",
  [string]$Model = "gpt-5-mini",
  [switch]$SkipResponses,
  [switch]$SkipAuthenticated
)

$ErrorActionPreference = "Stop"

function Invoke-Json {
  param(
    [string]$Method,
    [string]$Url,
    [hashtable]$Headers = @{},
    [object]$Body = $null
  )
  $params = @{
    Method = $Method
    Uri = $Url
    Headers = $Headers
    TimeoutSec = 60
  }
  if ($null -ne $Body) {
    $params.ContentType = "application/json"
    $params.Body = ($Body | ConvertTo-Json -Depth 20)
  }
  Invoke-RestMethod @params
}

Write-Output "Checking health..."
Invoke-WebRequest -Uri "$BaseUrl/health" -TimeoutSec 20 | Out-Null
Write-Output "Health OK"

if ($SkipAuthenticated) {
  Write-Output "Authenticated checks skipped"
  exit 0
}

if ([string]::IsNullOrWhiteSpace($ApiKey)) {
  throw "ApiKey is required unless -SkipAuthenticated is set"
}

$headers = @{
  Authorization = "Bearer $ApiKey"
  "X-Session-ID" = "smoke-v7-session"
  "session_id" = "smoke-v7-session"
}

Write-Output "Checking /v1/models..."
Invoke-Json -Method GET -Url "$BaseUrl/v1/models" -Headers $headers | Out-Null

Write-Output "Checking /v1/chat/completions..."
Invoke-Json -Method POST -Url "$BaseUrl/v1/chat/completions" -Headers $headers -Body @{
  model = $Model
  messages = @(@{ role = "user"; content = "Reply with ok." })
  stream = $false
} | Out-Null

if (!$SkipResponses) {
  Write-Output "Checking /v1/responses..."
  Invoke-Json -Method POST -Url "$BaseUrl/v1/responses" -Headers $headers -Body @{
    model = $Model
    input = "Reply with ok."
    stream = $false
  } | Out-Null
}

Write-Output "Smoke test completed"
