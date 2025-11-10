# Auto Scaling Group
resource "aws_autoscaling_group" "utc_asg" {
  name                = "utc-auto-scaling-group"
  vpc_zone_identifier = [
    aws_subnet.private_1a_1.id,
    aws_subnet.private_1b_1.id,
    aws_subnet.private_1c_1.id
  ]
  target_group_arns   = [aws_lb_target_group.utc_tg.arn]
  health_check_type   = "ELB"
  health_check_grace_period = 300
  
  min_size         = 2
  max_size         = 6
  desired_capacity = 2

  launch_template {
    id      = aws_launch_template.utc_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "utc-asg-instance"
    propagate_at_launch = true
  }

  tag {
    key                 = "env"
    value               = var.environment
    propagate_at_launch = true
  }

  tag {
    key                 = "team"
    value               = var.team
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Scale Out Policy (CPU > 80%)
resource "aws_autoscaling_policy" "scale_out" {
  name                   = "utc-scale-out-policy"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.utc_asg.name
}

# Scale In Policy (CPU < 80%)
resource "aws_autoscaling_policy" "scale_in" {
  name                   = "utc-scale-in-policy"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.utc_asg.name
}

# CloudWatch Alarm for Scale Out
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "utc-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "This metric monitors ec2 cpu utilization"
  alarm_actions       = [
    aws_autoscaling_policy.scale_out.arn,
    aws_sns_topic.autoscaling_topic.arn
  ]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.utc_asg.name
  }
}

# CloudWatch Alarm for Scale In
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "utc-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 20
  alarm_description   = "This metric monitors ec2 cpu utilization"
  alarm_actions       = [
    aws_autoscaling_policy.scale_in.arn,
    aws_sns_topic.autoscaling_topic.arn
  ]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.utc_asg.name
  }
}

# Auto Scaling Group Notifications
resource "aws_autoscaling_notification" "asg_notifications" {
  group_names = [aws_autoscaling_group.utc_asg.name]

  notifications = [
    "autoscaling:EC2_INSTANCE_LAUNCH",
    "autoscaling:EC2_INSTANCE_TERMINATE",
    "autoscaling:EC2_INSTANCE_LAUNCH_ERROR",
    "autoscaling:EC2_INSTANCE_TERMINATE_ERROR",
  ]

  topic_arn = aws_sns_topic.autoscaling_topic.arn
}
