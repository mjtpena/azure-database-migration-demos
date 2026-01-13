# =============================================================================
# Script: 03-pgdump-export.ps1
# Purpose: Export PostgreSQL database using pg_dump (via Docker)
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 3: Export Database with pg_dump" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$containerName = "postgres-local"
$pgUser = "postgres"
$pgDatabase = "sampledb"
$outputDir = "$PSScriptRoot\..\output"

# Create output directory
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}
$outputDir = Resolve-Path $outputDir

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$dumpFile = Join-Path $outputDir "${pgDatabase}_${timestamp}.dump"

Write-Host "`nConfiguration:" -ForegroundColor Yellow
Write-Host "  Source: $containerName (Docker)" -ForegroundColor Gray
Write-Host "  Database: $pgDatabase" -ForegroundColor Gray
Write-Host "  Output: $dumpFile" -ForegroundColor Gray

# Export using pg_dump inside container (custom format for pg_restore)
Write-Host "`nExporting database with pg_dump (custom format)..." -ForegroundColor Yellow
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

# Run pg_dump inside the container
docker exec $containerName pg_dump -U $pgUser -d $pgDatabase -Fc --no-owner --no-privileges -f /tmp/export.dump

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error running pg_dump." -ForegroundColor Red
    exit 1
}

# Copy the dump file out of container
docker cp "${containerName}:/tmp/export.dump" $dumpFile

$stopwatch.Stop()

if (Test-Path $dumpFile) {
    $fileSize = (Get-Item $dumpFile).Length / 1KB
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "pg_dump Export Successful!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  File: $dumpFile" -ForegroundColor Gray
    Write-Host "  Size: $([math]::Round($fileSize, 2)) KB" -ForegroundColor Gray
    Write-Host "  Duration: $($stopwatch.Elapsed.ToString('mm\:ss'))" -ForegroundColor Gray
    
    # Save path for next script
    @{
        DumpFile  = $dumpFile
        Database  = $pgDatabase
        Timestamp = $timestamp
    } | ConvertTo-Json | Out-File -FilePath "$outputDir\dump-info.json" -Encoding UTF8
}
else {
    Write-Host "Error: Dump file not created." -ForegroundColor Red
    exit 1
}
