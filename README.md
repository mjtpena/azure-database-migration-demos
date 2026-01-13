# Azure Database Migration Demos

Two complete demos for migrating databases to Azure.

## Demo 1: SQL Server → Azure SQL (BACPAC)
📁 [demo-sqlserver-bacpac/DEMO.md](demo-sqlserver-bacpac/DEMO.md)

| Step | Script | What it does |
|------|--------|--------------|
| 1 | `01-init-local-db.ps1` | Start Docker + create sample database |
| 2 | `02-deploy-azure.ps1` | Deploy Azure SQL + Storage with Terraform |
| 3 | `03-export-bacpac.ps1` | Export BACPAC using SqlPackage |
| 4 | `04-upload-bacpac.ps1` | Upload BACPAC to Azure Storage |
| 5 | `05-import-to-azure.ps1` | Import BACPAC to Azure SQL |
| 6 | `06-verify-migration.ps1` | Verify tables and data |
| 🧹 | `99-cleanup.ps1` | Destroy Azure resources |

## Demo 2: PostgreSQL → Azure PostgreSQL (pg_dump)
📁 [demo-postgres-pgdump/DEMO.md](demo-postgres-pgdump/DEMO.md)

| Step | Script | What it does |
|------|--------|--------------|
| 1 | `01-init-local-db.ps1` | Start Docker + create sample database |
| 2 | `02-deploy-azure.ps1` | Deploy Azure PostgreSQL with Terraform |
| 3 | `03-pgdump-export.ps1` | Export with pg_dump |
| 4 | `04-pgrestore-import.ps1` | Import with pg_restore |
| 5 | `05-verify-migration.ps1` | Verify schemas and data |
| 🧹 | `99-cleanup.ps1` | Destroy Azure resources |

## Prerequisites

- **Docker Desktop** - For local database instances
- **Azure CLI** - `az login` before running demos
- **Terraform** - For infrastructure deployment

## Quick Start

1. **Login to Azure**
   ```powershell
   az login
   az account set --subscription "Your Subscription Name"
   ```

2. **Get your public IP** (for firewall rules)
   ```powershell
   (Invoke-WebRequest -Uri "https://api.ipify.org").Content
   ```

3. **Navigate to demo folder and configure**
   ```powershell
   cd demo-sqlserver-bacpac  # or demo-postgres-pgdump
   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

4. **Deploy infrastructure**
   ```powershell
   cd terraform
   terraform init
   terraform apply
   ```

5. **Run migration scripts**
   ```powershell
   cd ../scripts
   .\01-export-*.ps1
   .\02-*.ps1
   .\03-*.ps1
   ```

## Cleanup

```powershell
cd terraform
terraform destroy
```

## Cost Considerations

These demos create Azure resources that incur costs:
- **Azure SQL Database**: S1 tier (~$30/month)
- **Azure PostgreSQL Flexible Server**: GP_Standard_D2s_v3 (~$100/month)
- **Storage Account**: Minimal cost for BACPAC storage

**Remember to run `terraform destroy` after completing the demos!**
