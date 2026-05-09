# Re-run upload_export.py until everything is synced or Strava's daily limit hits.
# Override defaults via env vars: $env:EXPORT_DIR, $env:BEFORE, $env:TOTAL
param(
    [string]$ExportDir = $(if ($env:EXPORT_DIR) { $env:EXPORT_DIR } else { "export" }),
    [string]$Before = $env:BEFORE,
    [int]$Total = $(if ($env:TOTAL) { [int]$env:TOTAL } else { 0 })
)

$ErrorActionPreference = "Continue"
$pyArgs = @($ExportDir)
if ($Before) { $pyArgs += @("--before", $Before) }

for ($i = 1; $i -le 15; $i++) {
    Write-Host "=== Batch $i at $(Get-Date -Format 'HH:mm:ss') ==="
    python upload_export.py @pyArgs 2>&1
    $exit = $LASTEXITCODE
    $synced = python -c "import sqlite3; print(sqlite3.connect('synced.db').execute('SELECT COUNT(*) FROM synced').fetchone()[0])"
    Write-Host "=== DB synced: $synced ==="
    if ($Total -gt 0 -and [int]$synced -ge $Total) {
        Write-Host "=== ALL DONE ==="
        break
    }
    if ($exit -eq 2) {
        Write-Host "=== Daily Strava limit hit. Stopping. Resume after midnight UTC. ==="
        break
    }
    Write-Host "=== Sleep 960s for 15-min rate-limit reset ==="
    Start-Sleep -Seconds 960
}
