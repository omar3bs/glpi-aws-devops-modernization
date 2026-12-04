output "cluster_name" {
  value = aws_ecs_cluster.glpi.name
}

output "service_name" {
  value = aws_ecs_service.glpi.name
}

output "task_definition_arn" {
  value = aws_ecs_task_definition.glpi.arn
}

output "log_group_name" {
  value = aws_cloudwatch_log_group.glpi.name
}
