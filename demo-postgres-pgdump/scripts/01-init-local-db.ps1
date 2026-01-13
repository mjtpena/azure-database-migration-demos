# =============================================================================
# Script: 01-init-local-db.ps1
# Purpose: Initialize sample database in local PostgreSQL (Docker)
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 1: Initialize Local PostgreSQL Database" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$containerName = "postgres-local"
$pgPassword = "LocalDev123!"
$pgUser = "postgres"
$pgDatabase = "sampledb"

# Check if container is running
$container = docker ps --filter "name=$containerName" --format "{{.Names}}" 2>$null
if ($container -ne $containerName) {
    Write-Host "`nStarting PostgreSQL container..." -ForegroundColor Yellow
    Push-Location "$PSScriptRoot\..\.."
    docker compose up -d postgres
    Pop-Location
    
    Write-Host "Waiting for PostgreSQL to start (10 seconds)..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
}

# Copy init script to container
$initScript = "$PSScriptRoot\..\..\init-scripts\postgres-sample-data.sql"
Write-Host "`nCopying init script to container..." -ForegroundColor Yellow
docker cp $initScript "${containerName}:/tmp/init.sql"

# Run init script
Write-Host "`nRunning initialization script..." -ForegroundColor Yellow
$env:PGPASSWORD = $pgPassword
docker exec $containerName psql -U $pgUser -d $pgDatabase -f /tmp/init.sql

if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq $null) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "Local PostgreSQL Database Ready!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  Server: localhost:5432" -ForegroundColor Gray
    Write-Host "  Username: $pgUser" -ForegroundColor Gray
    Write-Host "  Password: $pgPassword" -ForegroundColor Gray
    Write-Host "  Database: $pgDatabase" -ForegroundColor Gray
    
    # Show tables
    Write-Host "`nTables created:" -ForegroundColor Yellow
    docker exec $containerName psql -U $pgUser -d $pgDatabase -c "SELECT schemaname || '.' || relname AS table_name FROM pg_stat_user_tables ORDER BY 1"
}
else {
    Write-Host "Error initializing database." -ForegroundColor Red
    exit 1
}
