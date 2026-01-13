output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "postgresql_server_name" {
  description = "Name of the PostgreSQL server"
  value       = azurerm_postgresql_flexible_server.main.name
}

output "postgresql_server_fqdn" {
  description = "Fully qualified domain name of the PostgreSQL server"
  value       = azurerm_postgresql_flexible_server.main.fqdn
}

output "database_name" {
  description = "Name of the PostgreSQL database"
  value       = azurerm_postgresql_flexible_server_database.main.name
}

output "admin_username" {
  description = "Admin username for PostgreSQL server"
  value       = azurerm_postgresql_flexible_server.main.administrator_login
}

output "connection_string" {
  description = "Connection string for the PostgreSQL database"
  value       = "postgresql://${azurerm_postgresql_flexible_server.main.administrator_login}:<password>@${azurerm_postgresql_flexible_server.main.fqdn}:5432/${azurerm_postgresql_flexible_server_database.main.name}?sslmode=require"
  sensitive   = true
}

output "psql_command" {
  description = "psql command to connect to the database"
  value       = "psql -h ${azurerm_postgresql_flexible_server.main.fqdn} -U ${azurerm_postgresql_flexible_server.main.administrator_login} -d ${azurerm_postgresql_flexible_server_database.main.name}"
}
