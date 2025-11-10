# SNS Topic for Auto Scaling Notifications
resource "aws_sns_topic" "autoscaling_topic" {
  name = "utc-auto-scaling"

  tags = {
    Name = "utc-auto-scaling"
    env  = var.environment
    team = var.team
  }
}

# SNS Topic Subscription (Email)
# Note: This requires manual confirmation via email
resource "aws_sns_topic_subscription" "autoscaling_email" {
  count     = var.sns_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.autoscaling_topic.arn
  protocol  = "email"
  endpoint  = var.sns_email
}
