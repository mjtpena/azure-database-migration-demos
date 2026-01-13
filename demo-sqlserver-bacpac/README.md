# SQL Server to Azure SQL Migration via BACPAC

This demo shows how to migrate a local SQL Server database to Azure SQL Database using BACPAC export/import.

## Prerequisites

- SQL Server installed locally with a sample database
- Azure CLI installed and logged in
- SqlPackage utility (comes with SQL Server Data Tools or can be installed standalone)
- PowerShell 7+

## Demo Steps

### 1. Set up Azure Infrastructure
Run the Terraform configuration to create:
- Azure Resource Group
- Azure SQL Server
- Azure SQL Database
- Storage Account (for bacpac file)

```powershell
cd terraform
terraform init
terraform apply
```

### 2. Export BACPAC from Local SQL Server
```powershell
.\scripts\01-export-bacpac.ps1
```

### 3. Upload BACPAC to Azure Storage
```powershell
.\scripts\02-upload-bacpac.ps1
```

### 4. Import BACPAC to Azure SQL
```powershell
.\scripts\03-import-to-azure.ps1
```

### 5. Verify Migration
```powershell
.\scripts\04-verify-migration.ps1
```

## Cleanup
```powershell
cd terraform
terraform destroy
```
