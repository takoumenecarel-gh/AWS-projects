# EFS File System
resource "aws_efs_file_system" "utc_efs" {
  creation_token = "utc-efs"
  encrypted      = true

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = {
    Name = "utc-efs"
    env  = var.environment
    team = var.team
  }
}

# EFS Mount Targets
resource "aws_efs_mount_target" "efs_mt_1a" {
  file_system_id  = aws_efs_file_system.utc_efs.id
  subnet_id       = aws_subnet.private_1a_1.id
  security_groups = [aws_security_group.efs_sg.id]
}

resource "aws_efs_mount_target" "efs_mt_1b" {
  file_system_id  = aws_efs_file_system.utc_efs.id
  subnet_id       = aws_subnet.private_1b_1.id
  security_groups = [aws_security_group.efs_sg.id]
}

resource "aws_efs_mount_target" "efs_mt_1c" {
  file_system_id  = aws_efs_file_system.utc_efs.id
  subnet_id       = aws_subnet.private_1c_1.id
  security_groups = [aws_security_group.efs_sg.id]
}
