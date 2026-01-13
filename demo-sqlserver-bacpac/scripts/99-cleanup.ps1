# =============================================================================
# Script: 99-cleanup.ps1
# Purpose: Clean up all Azure resources and local Docker containers
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Cleanup: Destroy Azure Resources" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$terraformDir = "$PSScriptRoot\..\terraform"
$outputDir = "$PSScriptRoot\..\output"

Write-Host "`nThis will:" -ForegroundColor Yellow
Write-Host "  1. Destroy all Azure resources (SQL Server, Storage, etc.)" -ForegroundColor Gray
Write-Host "  2. Remove local output files" -ForegroundColor Gray
Write-Host "  3. Optionally stop Docker containers" -ForegroundColor Gray

$confirm = Read-Host "`nAre you sure you want to proceed? (yes/no)"
if ($confirm -ne "yes") {
    Write-Host "Cleanup cancelled." -ForegroundColor Yellow
    exit 0
}

# Destroy Terraform resources
Write-Host "`nDestroying Azure resources..." -ForegroundColor Yellow
Push-Location $terraformDir

terraform destroy -auto-approve

if ($LASTEXITCODE -eq 0) {
    Write-Host "Azure resources destroyed." -ForegroundColor Green
}
else {
    Write-Host "Warning: Terraform destroy may have failed." -ForegroundColor Yellow
}

Pop-Location

# Clean up output files
Write-Host "`nCleaning up output files..." -ForegroundColor Yellow
if (Test-Path $outputDir) {
    Remove-Item "$outputDir\*.bacpac" -Force -ErrorAction SilentlyContinue
    Remove-Item "$outputDir\*.txt" -Force -ErrorAction SilentlyContinue
    Remove-Item "$outputDir\*.json" -Force -ErrorAction SilentlyContinue
    Write-Host "Output files removed." -ForegroundColor Green
}

# Optionally stop Docker
$stopDocker = Read-Host "`nStop local SQL Server container? (yes/no)"
if ($stopDocker -eq "yes") {
    Write-Host "Stopping Docker container..." -ForegroundColor Yellow
    Push-Location "$PSScriptRoot\..\.."
    docker compose down sqlserver
    Pop-Location
    Write-Host "Container stopped." -ForegroundColor Green
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "Cleanup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
