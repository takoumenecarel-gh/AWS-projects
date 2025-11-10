# NOTE: You need to manually create an AMI from one of the app servers first
# and update the ami_id variable below or use a data source to find it

# Data source to find the AMI (uncomment when AMI is created)
# data "aws_ami" "utcappserver" {
#   most_recent = true
#   owners      = ["self"]
#
#   filter {
#     name   = "name"
#     values = ["utcappserver"]
#   }
# }

# Launch Template
resource "aws_launch_template" "utc_lt" {
  name_prefix   = "utc-launch-template-"
  image_id      = data.aws_ami.amazon_linux_2.id  # Replace with data.aws_ami.utcappserver.id when AMI is ready
  instance_type = "t2.micro"
  key_name      = aws_key_pair.utc_key.key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_s3_profile.name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.app_server_sg.id]
    delete_on_termination       = true
  }

  user_data = base64encode(<<-EOF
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
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "utc-asg-instance"
      env  = var.environment
      team = var.team
    }
  }

  tags = {
    Name = "utc-launch-template"
    env  = var.environment
    team = var.team
  }
}
