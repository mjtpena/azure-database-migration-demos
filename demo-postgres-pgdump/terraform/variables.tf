variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-pgmigration-demo"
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
  description = "Name of the PostgreSQL database"
  type        = string
  default     = "sampledb"
}

variable "pg_admin_username" {
  description = "PostgreSQL admin username"
  type        = string
  default     = "pgadmin"
}

variable "pg_admin_password" {
  description = "PostgreSQL admin password"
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
    Project     = "PG-Migration"
  }
}
