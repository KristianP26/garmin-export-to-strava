$ErrorActionPreference = "Continue"
for ($i = 1; $i -le 15; $i++) {
    Write-Host "=== Batch $i at $(Get-Date -Format 'HH:mm:ss') ==="
    python upload_export.py export_vladenka --before 2026-05-01 2>&1
    $synced = python -c "import sqlite3; print(sqlite3.connect('synced.db').execute('SELECT COUNT(*) FROM synced').fetchone()[0])"
    Write-Host "=== DB synced: $synced ==="
    if ([int]$synced -ge 985) {
        Write-Host "=== ALL DONE ==="
        break
    }
    Write-Host "=== Sleep 960s for rate limit reset ==="
    Start-Sleep -Seconds 960
}
