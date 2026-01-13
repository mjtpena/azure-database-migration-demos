# =============================================================================
# Script: 01-init-local-db.ps1
# Purpose: Initialize sample database in local SQL Server (Docker)
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 1: Initialize Local SQL Server Database" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$containerName = "sqlserver-local"
$saPassword = "LocalDev123!"

# Check if container is running
$container = docker ps --filter "name=$containerName" --format "{{.Names}}" 2>$null
if ($container -ne $containerName) {
    Write-Host "`nStarting SQL Server container..." -ForegroundColor Yellow
    Push-Location "$PSScriptRoot\..\.."
    docker compose up -d sqlserver
    Pop-Location
    
    Write-Host "Waiting for SQL Server to start (30 seconds)..." -ForegroundColor Yellow
    Start-Sleep -Seconds 30
}

# Copy init script to container
$initScript = "$PSScriptRoot\..\..\init-scripts\sqlserver-sample-data.sql"
Write-Host "`nCopying init script to container..." -ForegroundColor Yellow
docker cp $initScript "${containerName}:/tmp/init.sql"

# Run init script
Write-Host "`nRunning initialization script..." -ForegroundColor Yellow
docker exec $containerName /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $saPassword -C -i /tmp/init.sql

if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq $null) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "Local SQL Server Database Ready!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  Server: localhost,1433" -ForegroundColor Gray
    Write-Host "  Username: sa" -ForegroundColor Gray
    Write-Host "  Password: $saPassword" -ForegroundColor Gray
    Write-Host "  Database: SampleDB" -ForegroundColor Gray
    
    # Show tables
    Write-Host "`nTables created:" -ForegroundColor Yellow
    docker exec $containerName /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $saPassword -C -d SampleDB -Q "SELECT s.name + '.' + t.name AS TableName FROM sys.tables t JOIN sys.schemas s ON t.schema_id = s.schema_id ORDER BY s.name, t.name"
}
else {
    Write-Host "Error initializing database." -ForegroundColor Red
    exit 1
}
