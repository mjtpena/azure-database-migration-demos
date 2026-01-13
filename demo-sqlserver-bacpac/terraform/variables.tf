variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-sqlmigration-demo"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "australiaeast"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "migration"
}

variable "database_name" {
  description = "Name of the Azure SQL Database"
  type        = string
  default     = "AdventureWorksLT"
}

variable "sql_admin_username" {
  description = "SQL Server admin username"
  type        = string
  default     = "sqladmin"
}

variable "sql_admin_password" {
  description = "SQL Server admin password"
  type        = string
  sensitive   = true
}

variable "client_ip" {
  description = "Client IP address for firewall rule"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "Demo"
    Project     = "SQL-Migration"
  }
}
