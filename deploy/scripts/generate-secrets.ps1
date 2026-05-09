param(
  [int]$Bytes = 32
)

function New-HexSecret {
  param([int]$Size)
  $bytes = New-Object byte[] $Size
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  try {
    $rng.GetBytes($bytes)
  } finally {
    $rng.Dispose()
  }
  -join ($bytes | ForEach-Object { $_.ToString("x2") })
}

Write-Output ("JWT_SECRET=" + (New-HexSecret -Size $Bytes))
Write-Output ("TOTP_ENCRYPTION_KEY=" + (New-HexSecret -Size $Bytes))
Write-Output ("REDIS_PASSWORD=" + (New-HexSecret -Size $Bytes))
Write-Output ("DATABASE_PASSWORD=" + (New-HexSecret -Size $Bytes))
