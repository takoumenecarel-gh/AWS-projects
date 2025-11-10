# S3 Bucket for HTTPD logs
resource "aws_s3_bucket" "logs_bucket" {
  bucket = "utc-httpd-logs-${var.environment}-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "utc-httpd-logs"
    env  = var.environment
    team = var.team
  }
}

# S3 Bucket Versioning
resource "aws_s3_bucket_versioning" "logs_bucket_versioning" {
  bucket = aws_s3_bucket.logs_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# S3 Bucket Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "logs_bucket_encryption" {
  bucket = aws_s3_bucket.logs_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 Bucket Public Access Block
resource "aws_s3_bucket_public_access_block" "logs_bucket_public_access_block" {
  bucket = aws_s3_bucket.logs_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Data source for account ID
data "aws_caller_identity" "current" {}
