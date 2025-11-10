variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.10.0.0/16"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "utc"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}

variable "team" {
  description = "Team name"
  type        = string
  default     = "config management"
}

variable "db_username" {
  description = "Database username"
  type        = string
  default     = "utcuser"
  sensitive   = true
}

variable "db_password" {
  description = "Database password"
  type        = string
  default     = "utcdev12345"
  sensitive   = true
}

variable "domain_name" {
  description = "Domain name for Route53 hosted zone"
  type        = string
  default     = "stepin.ink"
}

variable "sns_email" {
  description = "Email address for SNS notifications"
  type        = string
  default     = "takoumenecarel@icloud.com"
}

variable "key_name" {
  description = "Name of the SSH key pair"
  type        = string
  default     = "utc-key"
}
