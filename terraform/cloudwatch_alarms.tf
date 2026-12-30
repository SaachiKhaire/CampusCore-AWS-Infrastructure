# 1. EC2 CPU High Alarm

resource "aws_cloudwatch_metric_alarm" "campuscore_cpu_high" {
  alarm_name          = "CampusCore-High-CPU"
  alarm_description   = "Triggers when average ASG CPU exceeds 70%."
  comparison_operator = "GreaterThanThreshold"

  evaluation_periods  = 2
  datapoints_to_alarm = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 70

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.campuscore_asg.name
  }

  alarm_actions = [aws_sns_topic.campuscore_alerts.arn]
  ok_actions    = [aws_sns_topic.campuscore_alerts.arn]

  treat_missing_data = "notBreaching"
}

# 2. ALB Unhealthy Targets Alarm

resource "aws_cloudwatch_metric_alarm" "campuscore_unhealthy_targets" {
  alarm_name          = "CampusCore-Unhealthy-Targets"
  alarm_description   = "Triggers when the ALB detects unhealthy EC2 targets."
  comparison_operator = "GreaterThanThreshold"

  evaluation_periods  = 2
  datapoints_to_alarm = 2
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Maximum"
  threshold           = 0

  dimensions = {
    LoadBalancer = "app/campuscore-alb/f11d13761c527db5"
    TargetGroup  = "targetgroup/campuscore-tg/5d3741d970e47c65"
  }

  alarm_actions = [aws_sns_topic.campuscore_alerts.arn]
  ok_actions    = [aws_sns_topic.campuscore_alerts.arn]

  treat_missing_data = "notBreaching"
}