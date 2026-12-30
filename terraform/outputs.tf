output "alb_dns_name" {
  description = "Public DNS name of the CampusCore Application Load Balancer"
  value       = aws_lb.campuscore_alb.dns_name
}

output "alb_url" {
  description = "CampusCore application URL"
  value       = "http://${aws_lb.campuscore_alb.dns_name}"
}

output "target_group_arn" {
  description = "ARN of the CampusCore target group"
  value       = aws_lb_target_group.campuscore_tg.arn
}

output "autoscaling_group_name" {
  description = "Name of the CampusCore Auto Scaling Group"
  value       = aws_autoscaling_group.campuscore_asg.name
}
output "sns_topic_arn" {
  description = "ARN of the CampusCore SNS alert topic"
  value       = aws_sns_topic.campuscore_alerts.arn
}