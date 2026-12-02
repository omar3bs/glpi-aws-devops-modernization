output "repository_url" {
  description = "ECR repository URL used to push and pull GLPI Docker images"
  value       = aws_ecr_repository.glpi.repository_url
}

output "repository_name" {
  description = "Name of the GLPI ECR repository"
  value       = aws_ecr_repository.glpi.name
}

output "repository_arn" {
  description = "ARN of the GLPI ECR repository"
  value       = aws_ecr_repository.glpi.arn
}
