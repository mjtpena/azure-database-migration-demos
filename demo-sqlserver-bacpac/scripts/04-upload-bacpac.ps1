# =============================================================================
# Script: 04-upload-bacpac.ps1
# Purpose: Upload BACPAC file to Azure Storage
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 4: Upload BACPAC to Azure Storage" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$outputDir = "$PSScriptRoot\..\output"
$terraformDir = "$PSScriptRoot\..\terraform"

# Get BACPAC file path
$bacpacPathFile = "$outputDir\bacpac-path.txt"
if (-not (Test-Path $bacpacPathFile)) {
    Write-Host "BACPAC path file not found. Please run 03-export-bacpac.ps1 first." -ForegroundColor Red
    exit 1
}
$bacpacFile = (Get-Content $bacpacPathFile -Raw).Trim()

if (-not (Test-Path $bacpacFile)) {
    Write-Host "BACPAC file not found: $bacpacFile" -ForegroundColor Red
    exit 1
}

# Get Terraform outputs
Push-Location $terraformDir
$storageAccountName = terraform output -raw storage_account_name
$containerName = terraform output -raw storage_container_name
$resourceGroupName = terraform output -raw resource_group_name
Pop-Location

Write-Host "`nConfiguration:" -ForegroundColor Yellow
Write-Host "  BACPAC File: $bacpacFile" -ForegroundColor Gray
Write-Host "  Storage Account: $storageAccountName" -ForegroundColor Gray
Write-Host "  Container: $containerName" -ForegroundColor Gray

# Get storage account key
Write-Host "`nGetting storage account key..." -ForegroundColor Yellow
$storageKey = az storage account keys list `
    --resource-group $resourceGroupName `
    --account-name $storageAccountName `
    --query "[0].value" -o tsv

# Upload BACPAC
$blobName = Split-Path $bacpacFile -Leaf
Write-Host "`nUploading BACPAC to Azure Storage..." -ForegroundColor Yellow

$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

az storage blob upload `
    --account-name $storageAccountName `
    --account-key $storageKey `
    --container-name $containerName `
    --file $bacpacFile `
    --name $blobName `
    --overwrite

$stopwatch.Stop()

if ($LASTEXITCODE -eq 0) {
    $blobUrl = "https://$storageAccountName.blob.core.windows.net/$containerName/$blobName"
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "Upload Successful!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  Blob URL: $blobUrl" -ForegroundColor Gray
    Write-Host "  Duration: $($stopwatch.Elapsed.ToString('mm\:ss'))" -ForegroundColor Gray
    
    # Save blob info for next script
    @{
        StorageAccountName = $storageAccountName
        ContainerName      = $containerName
        BlobName           = $blobName
        StorageKey         = $storageKey
    } | ConvertTo-Json | Out-File -FilePath "$outputDir\blob-info.json" -Encoding UTF8
}
else {
    Write-Host "`nError uploading BACPAC." -ForegroundColor Red
    exit 1
}
