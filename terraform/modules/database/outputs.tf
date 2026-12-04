output "db_endpoint" {
  description = "RDS MariaDB hostname"
  value       = aws_db_instance.glpi.address
}

output "db_port" {
  description = "RDS MariaDB connection port"
  value       = aws_db_instance.glpi.port
}

output "db_secret_arn" {
  description = "ARN of the RDS-managed master password secret"
  value       = aws_db_instance.glpi.master_user_secret[0].secret_arn
}

output "db_name" {
  description = "GLPI database name"
  value       = aws_db_instance.glpi.db_name
}
