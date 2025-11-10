# Bastion Host
resource "aws_instance" "bastion_host" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public_1a.id
  vpc_security_group_ids      = [aws_security_group.bastion_sg.id]
  key_name                    = aws_key_pair.utc_key.key_name
  associate_public_ip_address = true

  tags = {
    Name = "utc-bastion-host"
    env  = var.environment
    team = var.team
  }

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd.x86_64
              systemctl start httpd.service
              systemctl enable httpd.service
              echo "Hello World from $(hostname -f)" > /var/www/html/index.html
              
              # Install EFS utils
              yum install -y amazon-efs-utils
              
              # Mount EFS
              mkdir -p /mnt/efs
              echo "${aws_efs_file_system.utc_efs.id}:/ /mnt/efs efs defaults,_netdev 0 0" >> /etc/fstab
              mount -a
              
              # Create cron job to upload logs to S3
              echo "0 * * * * aws s3 sync /var/log/httpd/ s3://${aws_s3_bucket.logs_bucket.bucket}/$(hostname -f)/ --region ${var.aws_region}" | crontab -
              
              EOF
  depends_on = [
    aws_efs_mount_target.efs_mt_1a,
    aws_nat_gateway.nat_1a
  ]
  
}

# App Server 1a
resource "aws_instance" "app_server_1a" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.private_1a_1.id
  vpc_security_group_ids = [aws_security_group.app_server_sg.id]
  key_name               = aws_key_pair.utc_key.key_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_s3_profile.name

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd.x86_64
              systemctl start httpd.service
              systemctl enable httpd.service
              echo "Hello World from $(hostname -f)" > /var/www/html/index.html
              
              # Install EFS utils
              yum install -y amazon-efs-utils
              
              # Mount EFS
              mkdir -p /mnt/efs
              echo "${aws_efs_file_system.utc_efs.id}:/ /mnt/efs efs defaults,_netdev 0 0" >> /etc/fstab
              mount -a
              
              # Create cron job to upload logs to S3
              echo "0 * * * * aws s3 sync /var/log/httpd/ s3://${aws_s3_bucket.logs_bucket.bucket}/$(hostname -f)/ --region ${var.aws_region}" | crontab -
              EOF

  depends_on = [
    aws_efs_mount_target.efs_mt_1a,
    aws_nat_gateway.nat_1a
  ]

  tags = {
    Name = "appserver-1a"
    env  = var.environment
    team = var.team
  }
}

# App Server 1b
resource "aws_instance" "app_server_1b" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.private_1b_1.id
  vpc_security_group_ids = [aws_security_group.app_server_sg.id]
  key_name               = aws_key_pair.utc_key.key_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_s3_profile.name

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd.x86_64
              systemctl start httpd.service
              systemctl enable httpd.service
              echo "Hello World from $(hostname -f)" > /var/www/html/index.html
              
              # Install EFS utils
              yum install -y amazon-efs-utils
              
              # Mount EFS
              mkdir -p /mnt/efs
              echo "${aws_efs_file_system.utc_efs.id}:/ /mnt/efs efs defaults,_netdev 0 0" >> /etc/fstab
              mount -a
              
              # Create cron job to upload logs to S3
              echo "0 * * * * aws s3 sync /var/log/httpd/ s3://${aws_s3_bucket.logs_bucket.bucket}/$(hostname -f)/ --region ${var.aws_region}" | crontab -
              EOF

  depends_on = [
    aws_efs_mount_target.efs_mt_1b,
    aws_nat_gateway.nat_1b
  ]

  tags = {
    Name = "appserver-1b"
    env  = var.environment
    team = var.team
  }
}

# App Server 1c
resource "aws_instance" "app_server_1c" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.private_1c_1.id
  vpc_security_group_ids = [aws_security_group.app_server_sg.id]
  key_name               = aws_key_pair.utc_key.key_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_s3_profile.name

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd.x86_64
              systemctl start httpd.service
              systemctl enable httpd.service
              echo "Hello World from $(hostname -f)" > /var/www/html/index.html
              
              # Install EFS utils
              yum install -y amazon-efs-utils
              
              # Mount EFS
              mkdir -p /mnt/efs
              echo "${aws_efs_file_system.utc_efs.id}:/ /mnt/efs efs defaults,_netdev 0 0" >> /etc/fstab
              mount -a
              
              # Create cron job to upload logs to S3
              echo "0 * * * * aws s3 sync /var/log/httpd/ s3://${aws_s3_bucket.logs_bucket.bucket}/$(hostname -f)/ --region ${var.aws_region}" | crontab -
              EOF

  depends_on = [
    aws_efs_mount_target.efs_mt_1c,
    aws_nat_gateway.nat_1c
  ]

  tags = {
    Name = "appserver-1c"
    env  = var.environment
    team = var.team
  }
}
