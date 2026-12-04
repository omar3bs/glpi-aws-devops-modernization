output "file_system_id" {
  value = aws_efs_file_system.glpi.id
}

output "file_system_dns_name" {
  value = aws_efs_file_system.glpi.dns_name
}

output "mount_target_ids" {
  value = aws_efs_mount_target.private[*].id
}
output "access_point_id" {
  description = "EFS access point for GLPI persistent storage"
  value       = aws_efs_access_point.glpi.id
}

output "config_access_point_id" {
  description = "EFS access point for persistent GLPI configuration"
  value       = aws_efs_access_point.config.id
}
