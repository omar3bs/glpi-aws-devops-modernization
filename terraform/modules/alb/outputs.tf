output "load_balancer_arn" {
  value = aws_lb.glpi.arn
}

output "load_balancer_dns_name" {
  value = aws_lb.glpi.dns_name
}

output "target_group_arn" {
  value = aws_lb_target_group.glpi.arn
}
