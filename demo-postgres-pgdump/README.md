# PostgreSQL to Azure Database for PostgreSQL Migration via pg_dump

This demo shows how to migrate a local PostgreSQL database to Azure Database for PostgreSQL using pg_dump/pg_restore.

## Prerequisites

- PostgreSQL installed locally with a sample database
- Azure CLI installed and logged in
- PostgreSQL client tools (pg_dump, pg_restore, psql)
- PowerShell 7+

## Demo Steps

### 1. Set up Azure Infrastructure
Run the Terraform configuration to create:
- Azure Resource Group
- Azure Database for PostgreSQL Flexible Server
- Storage Account (optional, for large dumps)

```powershell
cd terraform
terraform init
terraform apply
```

### 2. Set up Sample Database (Optional)
```powershell
.\scripts\00-setup-sample-db.ps1
```

### 3. Export Database using pg_dump
```powershell
.\scripts\01-pgdump-export.ps1
```

### 4. Import to Azure PostgreSQL
```powershell
.\scripts\02-pgrestore-import.ps1
```

### 5. Verify Migration
```powershell
.\scripts\03-verify-migration.ps1
```

## Cleanup
```powershell
cd terraform
terraform destroy
```

## Notes

- For large databases, consider using Azure Storage for intermediate storage
- The demo uses pg_dump with custom format (-Fc) for best compression and flexibility
- Parallel restore (-j flag) can significantly speed up large migrations
