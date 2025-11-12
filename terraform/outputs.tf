# 出力値

output "alb_dns_name" {
  description = "Application Load Balancer DNS名"
  value       = aws_lb.main.dns_name
}

output "alb_url" {
  description = "LibreChat アクセスURL"
  value       = "http://${aws_lb.main.dns_name}"
}

output "ecs_cluster_name" {
  description = "ECS クラスター名"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECS サービス名"
  value       = aws_ecs_service.librechat.name
}

output "cloudwatch_log_group" {
  description = "CloudWatch ロググループ"
  value       = aws_cloudwatch_log_group.librechat.name
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}
