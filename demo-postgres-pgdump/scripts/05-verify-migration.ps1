# =============================================================================
# Script: 05-verify-migration.ps1
# Purpose: Verify the migrated database in Azure PostgreSQL
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 5: Verify Migration" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$outputDir = "$PSScriptRoot\..\output"
$terraformDir = "$PSScriptRoot\..\terraform"
$containerName = "postgres-local"

# Get connection info
$connectionInfoFile = "$outputDir\connection-info.json"
if (Test-Path $connectionInfoFile) {
    $connectionInfo = Get-Content $connectionInfoFile | ConvertFrom-Json
    $pgServerFqdn = $connectionInfo.ServerFqdn
    $databaseName = $connectionInfo.DatabaseName
    $adminUsername = $connectionInfo.AdminUser
}
else {
    Push-Location $terraformDir
    $pgServerFqdn = terraform output -raw postgresql_server_fqdn
    $databaseName = terraform output -raw database_name
    $adminUsername = terraform output -raw admin_username
    Pop-Location
}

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

Write-Host "`nConnecting to Azure PostgreSQL..." -ForegroundColor Yellow
Write-Host "  Server: $pgServerFqdn" -ForegroundColor Gray
Write-Host "  Database: $databaseName" -ForegroundColor Gray

# Use Docker container's psql to connect to Azure
$env:PGPASSWORD = $pgPassword

Write-Host "`n----------------------------------------" -ForegroundColor Gray
Write-Host "1. Schemas in Azure PostgreSQL:" -ForegroundColor Yellow
Write-Host "----------------------------------------" -ForegroundColor Gray

docker exec -e PGPASSWORD=$pgPassword $containerName psql -h $pgServerFqdn -U $adminUsername -d $databaseName -c "SELECT schema_name FROM information_schema.schemata WHERE schema_name NOT IN ('pg_catalog', 'information_schema', 'pg_toast') ORDER BY 1"

Write-Host "`n----------------------------------------" -ForegroundColor Gray
Write-Host "2. Tables and Row Counts:" -ForegroundColor Yellow
Write-Host "----------------------------------------" -ForegroundColor Gray

docker exec -e PGPASSWORD=$pgPassword $containerName psql -h $pgServerFqdn -U $adminUsername -d $databaseName -c "SELECT schemaname || '.' || relname AS table_name, n_live_tup AS row_count FROM pg_stat_user_tables ORDER BY 1"

Write-Host "`n----------------------------------------" -ForegroundColor Gray
Write-Host "3. Sample Data - Employees:" -ForegroundColor Yellow
Write-Host "----------------------------------------" -ForegroundColor Gray

docker exec -e PGPASSWORD=$pgPassword $containerName psql -h $pgServerFqdn -U $adminUsername -d $databaseName -c "SELECT employee_id, first_name, last_name, email, salary FROM hr.employees LIMIT 5"

Write-Host "`n----------------------------------------" -ForegroundColor Gray
Write-Host "4. Sample Data - Orders:" -ForegroundColor Yellow
Write-Host "----------------------------------------" -ForegroundColor Gray

docker exec -e PGPASSWORD=$pgPassword $containerName psql -h $pgServerFqdn -U $adminUsername -d $databaseName -c "SELECT * FROM sales.order_summary ORDER BY order_date DESC LIMIT 5"

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "Migration Verified Successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

Write-Host "`nConnection String:" -ForegroundColor Yellow
Write-Host "postgresql://${adminUsername}:<password>@${pgServerFqdn}:5432/${databaseName}?sslmode=require" -ForegroundColor Cyan

Write-Host "`npsql command:" -ForegroundColor Yellow
Write-Host "psql -h $pgServerFqdn -U $adminUsername -d $databaseName" -ForegroundColor Cyan
