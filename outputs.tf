output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.utc_vpc.id
}

output "bastion_host_public_ip" {
  description = "Public IP of Bastion Host"
  value       = aws_instance.bastion_host.public_ip
}

output "app_server_1a_private_ip" {
  description = "Private IP of App Server 1a"
  value       = aws_instance.app_server_1a.private_ip
}

output "app_server_1b_private_ip" {
  description = "Private IP of App Server 1b"
  value       = aws_instance.app_server_1b.private_ip
}

output "alb_dns_name" {
  description = "DNS name of Application Load Balancer"
  value       = aws_lb.utc_alb.dns_name
}

output "rds_endpoint" {
  description = "RDS MySQL endpoint"
  value       = aws_db_instance.utc_db.endpoint
  sensitive   = true
}

output "s3_bucket_name" {
  description = "S3 bucket for logs"
  value       = aws_s3_bucket.logs_bucket.bucket
}

output "efs_id" {
  description = "EFS file system ID"
  value       = aws_efs_file_system.utc_efs.id
}

output "key_pair_name" {
  description = "SSH key pair name"
  value       = aws_key_pair.utc_key.key_name
}

output "private_key_path" {
  description = "Path to private key file"
  value       = local_file.private_key.filename
}

output "sns_topic_arn" {
  description = "SNS topic ARN for auto scaling notifications"
  value       = aws_sns_topic.autoscaling_topic.arn
}

output "autoscaling_group_name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.utc_asg.name
}
