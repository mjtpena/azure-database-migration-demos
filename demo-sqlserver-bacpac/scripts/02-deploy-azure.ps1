# =============================================================================
# Script: 02-deploy-azure.ps1
# Purpose: Deploy Azure infrastructure using Terraform
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 2: Deploy Azure Infrastructure" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$terraformDir = "$PSScriptRoot\..\terraform"
$tfvarsFile = "$terraformDir\terraform.tfvars"
$tfvarsExample = "$terraformDir\terraform.tfvars.example"

# Check Azure CLI login
Write-Host "`nChecking Azure CLI login..." -ForegroundColor Yellow
$account = az account show 2>$null | ConvertFrom-Json
if (-not $account) {
    Write-Host "Please login to Azure CLI first: az login" -ForegroundColor Red
    exit 1
}
Write-Host "Logged in as: $($account.user.name)" -ForegroundColor Green
Write-Host "Subscription: $($account.name)" -ForegroundColor Gray

# Get client IP for firewall rule
Write-Host "`nGetting your public IP address..." -ForegroundColor Yellow
$clientIp = (Invoke-WebRequest -Uri "https://api.ipify.org" -UseBasicParsing).Content
Write-Host "Your IP: $clientIp" -ForegroundColor Gray

# Create terraform.tfvars if not exists
if (-not (Test-Path $tfvarsFile)) {
    Write-Host "`nCreating terraform.tfvars..." -ForegroundColor Yellow
    
    $password = Read-Host "Enter a password for Azure SQL admin (min 8 chars, complex)" -AsSecureString
    $passwordText = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($password))
    
    $tfvarsContent = @"
resource_group_name = "rg-sqlmigration-demo"
location            = "australiaeast"
project_name        = "migration"
database_name       = "SampleDB"
sql_admin_username  = "sqladmin"
sql_admin_password  = "$passwordText"
client_ip           = "$clientIp"

tags = {
  Environment = "Demo"
  Project     = "SQL-Migration"
}
"@
    $tfvarsContent | Out-File -FilePath $tfvarsFile -Encoding UTF8
    Write-Host "Created: $tfvarsFile" -ForegroundColor Green
}
else {
    # Update client IP in existing tfvars
    $content = Get-Content $tfvarsFile -Raw
    $content = $content -replace 'client_ip\s*=\s*"[^"]*"', "client_ip           = `"$clientIp`""
    $content | Out-File -FilePath $tfvarsFile -Encoding UTF8
    Write-Host "Updated client_ip in terraform.tfvars" -ForegroundColor Green
}

# Initialize Terraform
Write-Host "`nInitializing Terraform..." -ForegroundColor Yellow
Push-Location $terraformDir
terraform init

if ($LASTEXITCODE -ne 0) {
    Write-Host "Terraform init failed." -ForegroundColor Red
    Pop-Location
    exit 1
}

# Plan
Write-Host "`n----------------------------------------" -ForegroundColor Gray
Write-Host "Terraform Plan:" -ForegroundColor Yellow
Write-Host "----------------------------------------" -ForegroundColor Gray
terraform plan -out=tfplan

if ($LASTEXITCODE -ne 0) {
    Write-Host "Terraform plan failed." -ForegroundColor Red
    Pop-Location
    exit 1
}

# Apply
Write-Host "`n----------------------------------------" -ForegroundColor Gray
Write-Host "Applying Terraform (this takes 2-5 minutes)..." -ForegroundColor Yellow
Write-Host "----------------------------------------" -ForegroundColor Gray

$confirm = Read-Host "Proceed with deployment? (yes/no)"
if ($confirm -ne "yes") {
    Write-Host "Deployment cancelled." -ForegroundColor Yellow
    Pop-Location
    exit 0
}

terraform apply tfplan

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "Azure Infrastructure Deployed!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    
    Write-Host "`nOutputs:" -ForegroundColor Yellow
    terraform output
}
else {
    Write-Host "Terraform apply failed." -ForegroundColor Red
    Pop-Location
    exit 1
}

Pop-Location
