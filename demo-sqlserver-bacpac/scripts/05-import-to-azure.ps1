# =============================================================================
# Script: 05-import-to-azure.ps1
# Purpose: Import BACPAC to Azure SQL Database
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 5: Import BACPAC to Azure SQL Database" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$outputDir = "$PSScriptRoot\..\output"
$terraformDir = "$PSScriptRoot\..\terraform"

# Get blob info
$blobInfoFile = "$outputDir\blob-info.json"
if (-not (Test-Path $blobInfoFile)) {
    Write-Host "Blob info not found. Please run 04-upload-bacpac.ps1 first." -ForegroundColor Red
    exit 1
}
$blobInfo = Get-Content $blobInfoFile | ConvertFrom-Json

# Get Terraform outputs
Push-Location $terraformDir
$sqlServerName = terraform output -raw sql_server_name
$databaseName = terraform output -raw database_name
$resourceGroupName = terraform output -raw resource_group_name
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

Write-Host "`nConfiguration:" -ForegroundColor Yellow
Write-Host "  SQL Server: $sqlServerName" -ForegroundColor Gray
Write-Host "  Database: $databaseName" -ForegroundColor Gray
Write-Host "  Storage: $($blobInfo.StorageAccountName)/$($blobInfo.ContainerName)/$($blobInfo.BlobName)" -ForegroundColor Gray

# Delete existing database (import requires empty database)
Write-Host "`nPreparing database for import..." -ForegroundColor Yellow
$existingDb = az sql db show `
    --resource-group $resourceGroupName `
    --server $sqlServerName `
    --name $databaseName 2>$null

if ($existingDb) {
    Write-Host "Deleting existing database '$databaseName'..." -ForegroundColor Yellow
    az sql db delete `
        --resource-group $resourceGroupName `
        --server $sqlServerName `
        --name $databaseName `
        --yes
    
    # Wait for deletion to complete
    Write-Host "Waiting for database deletion to complete..." -ForegroundColor Yellow
    Start-Sleep -Seconds 15
}

# Create empty database for import
Write-Host "Creating empty database '$databaseName'..." -ForegroundColor Yellow
az sql db create `
    --resource-group $resourceGroupName `
    --server $sqlServerName `
    --name $databaseName `
    --service-objective S0 `
    --max-size 2GB

if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to create database." -ForegroundColor Red
    exit 1
}

Write-Host "Database created successfully." -ForegroundColor Green

# Import BACPAC
Write-Host "`nImporting BACPAC to Azure SQL (this takes 2-5 minutes)..." -ForegroundColor Yellow
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

$storageUri = "https://$($blobInfo.StorageAccountName).blob.core.windows.net/$($blobInfo.ContainerName)/$($blobInfo.BlobName)"

az sql db import `
    --resource-group $resourceGroupName `
    --server $sqlServerName `
    --name $databaseName `
    --storage-key-type StorageAccessKey `
    --storage-key $blobInfo.StorageKey `
    --storage-uri $storageUri `
    --admin-user $sqlAdminUser `
    --admin-password $sqlAdminPassword

$stopwatch.Stop()

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "BACPAC Import Successful!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  Duration: $($stopwatch.Elapsed.ToString('mm\:ss'))" -ForegroundColor Gray
}
else {
    Write-Host "`nError importing BACPAC." -ForegroundColor Red
    exit 1
}
