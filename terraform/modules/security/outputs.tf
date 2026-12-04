output "alb_security_group_id" {
  description = "Security group ID for the Application Load Balancer"
  value       = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  description = "Security group ID for GLPI ECS Fargate tasks"
  value       = aws_security_group.ecs.id
}

output "rds_security_group_id" {
  description = "Security group ID for RDS MariaDB"
  value       = aws_security_group.rds.id
}

output "efs_security_group_id" {
  description = "Security group ID for Amazon EFS"
  value       = aws_security_group.efs.id
}
output "vpc_endpoints_security_group_id" {
  description = "Security group for VPC interface endpoints"
  value       = aws_security_group.vpc_endpoints.id
}