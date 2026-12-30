# SNS Topic for CampusCore CloudWatch Alerts

resource "aws_sns_topic" "campuscore_alerts" {
  name = "CampusCore-alerts"

  tags = {
    Name    = "CampusCore-alerts"
    Project = var.project_name
  }
}

# Email subscription for CloudWatch notifications

resource "aws_sns_topic_subscription" "campuscore_email" {
  topic_arn = aws_sns_topic.campuscore_alerts.arn
  protocol  = "email"
  endpoint  = "sachikhaire30@gmail.com"
}