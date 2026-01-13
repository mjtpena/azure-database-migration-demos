# =============================================================================
# Script: 04-pgrestore-import.ps1
# Purpose: Import pg_dump to Azure Database for PostgreSQL
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 4: Import to Azure PostgreSQL with pg_restore" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$outputDir = "$PSScriptRoot\..\output"
$terraformDir = "$PSScriptRoot\..\terraform"
$containerName = "postgres-local"

# Get dump info
$dumpInfoFile = "$outputDir\dump-info.json"
if (-not (Test-Path $dumpInfoFile)) {
    Write-Host "Dump info not found. Please run 03-pgdump-export.ps1 first." -ForegroundColor Red
    exit 1
}
$dumpInfo = Get-Content $dumpInfoFile | ConvertFrom-Json

if (-not (Test-Path $dumpInfo.DumpFile)) {
    Write-Host "Dump file not found: $($dumpInfo.DumpFile)" -ForegroundColor Red
    exit 1
}

# Get Terraform outputs
Push-Location $terraformDir
$pgServerFqdn = terraform output -raw postgresql_server_fqdn
$databaseName = terraform output -raw database_name
$adminUsername = terraform output -raw admin_username
Pop-Location

# Get admin password from tfvars
$tfvarsFile = "$terraformDir\terraform.tfvars"
$pgPassword = ""

if (Test-Path $tfvarsFile) {
    $tfvars = Get-Content $tfvarsFile -Raw
    if ($tfvars -match 'pg_admin_password\s*=\s*"([^"]+)"') {
        $pgPassword = $matches[1]
    }
}

if (-not $pgPassword) {
    $pgPassword = Read-Host "Enter Azure PostgreSQL admin password"
}

Write-Host "`nConfiguration:" -ForegroundColor Yellow
Write-Host "  Target Server: $pgServerFqdn" -ForegroundColor Gray
Write-Host "  Database: $databaseName" -ForegroundColor Gray
Write-Host "  Admin User: $adminUsername" -ForegroundColor Gray
Write-Host "  Dump File: $($dumpInfo.DumpFile)" -ForegroundColor Gray

# Copy dump file to container for pg_restore
Write-Host "`nCopying dump file to container..." -ForegroundColor Yellow
docker cp $dumpInfo.DumpFile "${containerName}:/tmp/import.dump"

# Test connection to Azure PostgreSQL
Write-Host "`nTesting connection to Azure PostgreSQL..." -ForegroundColor Yellow
$env:PGPASSWORD = $pgPassword
$testResult = docker exec -e PGPASSWORD=$pgPassword $containerName psql -h $pgServerFqdn -U $adminUsername -d $databaseName -c "SELECT version();" 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to connect to Azure PostgreSQL." -ForegroundColor Red
    Write-Host $testResult -ForegroundColor Red
    exit 1
}
Write-Host "Connection successful!" -ForegroundColor Green

# Run pg_restore from the container
Write-Host "`nRestoring database with pg_restore (this may take a minute)..." -ForegroundColor Yellow
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

docker exec -e PGPASSWORD=$pgPassword $containerName pg_restore `
    -h $pgServerFqdn `
    -U $adminUsername `
    -d $databaseName `
    --no-owner `
    --no-privileges `
    --clean `
    --if-exists `
    -v `
    /tmp/import.dump 2>&1 | ForEach-Object {
        if ($_ -match "error|ERROR") {
            Write-Host $_ -ForegroundColor Yellow
        }
        else {
            Write-Host $_ -ForegroundColor Gray
        }
    }

$stopwatch.Stop()

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "pg_restore Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Duration: $($stopwatch.Elapsed.ToString('mm\:ss'))" -ForegroundColor Gray
Write-Host "`nNote: Some warnings are normal for Azure-specific restrictions." -ForegroundColor Yellow

# Save connection info
@{
    ServerFqdn   = $pgServerFqdn
    DatabaseName = $databaseName
    AdminUser    = $adminUsername
} | ConvertTo-Json | Out-File -FilePath "$outputDir\connection-info.json" -Encoding UTF8
