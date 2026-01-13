# =============================================================================
# Script: 06-verify-migration.ps1
# Purpose: Verify the migrated database in Azure SQL
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 6: Verify Migration" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$terraformDir = "$PSScriptRoot\..\terraform"

# Get Terraform outputs
Push-Location $terraformDir
$sqlServerFqdn = terraform output -raw sql_server_fqdn
$databaseName = terraform output -raw database_name
Pop-Location

# Get admin credentials from tfvars
$tfvarsFile = "$terraformDir\terraform.tfvars"
$sqlAdminUser = "sqladmin"
$sqlAdminPassword = ""

if (Test-Path $tfvarsFile) {
    $tfvars = Get-Content $tfvarsFile -Raw
    if ($tfvars -match 'sql_admin_username\s*=\s*"([^"]+)"') {
        $sqlAdminUser = $matches[1]
    }
    if ($tfvars -match 'sql_admin_password\s*=\s*"([^"]+)"') {
        $sqlAdminPassword = $matches[1]
    }
}

if (-not $sqlAdminPassword) {
    $sqlAdminPassword = Read-Host "Enter Azure SQL admin password"
}

Write-Host "`nConnecting to Azure SQL Database..." -ForegroundColor Yellow
Write-Host "  Server: $sqlServerFqdn" -ForegroundColor Gray
Write-Host "  Database: $databaseName" -ForegroundColor Gray

# Install SqlServer module if needed
if (-not (Get-Module -ListAvailable -Name SqlServer)) {
    Write-Host "`nInstalling SqlServer PowerShell module..." -ForegroundColor Yellow
    Install-Module -Name SqlServer -Force -AllowClobber -Scope CurrentUser
}

Import-Module SqlServer

$connectionString = "Server=tcp:$sqlServerFqdn,1433;Initial Catalog=$databaseName;Persist Security Info=False;User ID=$sqlAdminUser;Password=$sqlAdminPassword;MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"

# Query tables
Write-Host "`n----------------------------------------" -ForegroundColor Gray
Write-Host "Tables in Azure SQL Database:" -ForegroundColor Yellow
Write-Host "----------------------------------------" -ForegroundColor Gray

$tableQuery = @"
SELECT 
    s.name + '.' + t.name AS TableName,
    p.rows AS RowCount
FROM sys.tables t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
INNER JOIN sys.partitions p ON t.object_id = p.object_id AND p.index_id IN (0, 1)
ORDER BY s.name, t.name;
"@

try {
    $tables = Invoke-Sqlcmd -ConnectionString $connectionString -Query $tableQuery
    $tables | Format-Table -AutoSize
    
    $totalRows = ($tables | Measure-Object -Property RowCount -Sum).Sum
    Write-Host "Total Tables: $($tables.Count)" -ForegroundColor Cyan
    Write-Host "Total Rows: $totalRows" -ForegroundColor Cyan
    
    # Sample data
    Write-Host "`n----------------------------------------" -ForegroundColor Gray
    Write-Host "Sample Data - Employees:" -ForegroundColor Yellow
    Write-Host "----------------------------------------" -ForegroundColor Gray
    
    $sampleQuery = "SELECT TOP 5 EmployeeID, FirstName, LastName, Email, Salary FROM hr.Employees"
    $sampleData = Invoke-Sqlcmd -ConnectionString $connectionString -Query $sampleQuery
    $sampleData | Format-Table -AutoSize
    
    Write-Host "----------------------------------------" -ForegroundColor Gray
    Write-Host "Sample Data - Orders:" -ForegroundColor Yellow
    Write-Host "----------------------------------------" -ForegroundColor Gray
    
    $orderQuery = "SELECT TOP 5 * FROM sales.OrderSummary ORDER BY OrderDate DESC"
    $orderData = Invoke-Sqlcmd -ConnectionString $connectionString -Query $orderQuery
    $orderData | Format-Table -AutoSize
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "Migration Verified Successfully!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    
    Write-Host "`nConnection String:" -ForegroundColor Yellow
    Write-Host "Server=tcp:$sqlServerFqdn,1433;Initial Catalog=$databaseName;User ID=$sqlAdminUser;Password=<your-password>;Encrypt=True;" -ForegroundColor Cyan
}
catch {
    Write-Host "Error verifying migration: $_" -ForegroundColor Red
    exit 1
}
