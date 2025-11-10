# Generate TLS private key
resource "tls_private_key" "utc_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Create AWS Key Pair
resource "aws_key_pair" "utc_key" {
  key_name   = var.key_name
  public_key = tls_private_key.utc_key.public_key_openssh

  tags = {
    Name = var.key_name
    env  = var.environment
    team = var.team
  }
}

# Save private key locally
resource "local_file" "private_key" {
  content         = tls_private_key.utc_key.private_key_pem
  filename        = "${path.module}/${var.key_name}.pem"
  file_permission = "0400"
}
