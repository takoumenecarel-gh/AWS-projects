# ALB Security Group
resource "aws_security_group" "alb_sg" {
  name        = "utc-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = aws_vpc.utc_vpc.id

  ingress {
    description = "HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "utc-alb-sg"
    env  = var.environment
    team = var.team
  }
}

# Bastion Host Security Group
resource "aws_security_group" "bastion_sg" {
  name        = "utc-bastion-host-sg"
  description = "Security group for Bastion Host"
  vpc_id      = aws_vpc.utc_vpc.id

# SSH from my IP - IPV4
  ingress {
    description = "SSH from my IP (IPV4)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = can(regex("^[0-9.]+$", trimspace(data.http.myip.response_body))) ? ["${trimspace(data.http.myip.response_body)}/32"] : []
  }

  # SSH from my IP - IPV6
  ingress {
    description      = "SSH from my IP (IPv6)"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    ipv6_cidr_blocks = can(regex(":", trimspace(data.http.myip.response_body))) ? ["${trimspace(data.http.myip.response_body)}/128"] : []
  }

  egress {
    description = "Allow all outbound IPV4"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description      = "Allow all outbound IPv6"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    ipv6_cidr_blocks = ["::/0"]
  }
  
  tags = {
    Name = "utc-bastion-host-sg"
    env  = var.environment
    team = var.team
  }
}

# App Server Security Group
resource "aws_security_group" "app_server_sg" {
  name        = "utc-app-server-sg"
  description = "Security group for Application Servers"
  vpc_id      = aws_vpc.utc_vpc.id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description     = "SSH from Bastion Host"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "utc-app-server-sg"
    env  = var.environment
    team = var.team
  }
}

# Database Security Group
resource "aws_security_group" "database_sg" {
  name        = "utc-database-sg"
  description = "Security group for Database"
  vpc_id      = aws_vpc.utc_vpc.id

  ingress {
    description     = "MySQL from App Server"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_server_sg.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "utc-database-sg"
    env  = var.environment
    team = var.team
  }
}

# EFS Security Group
resource "aws_security_group" "efs_sg" {
  name        = "utc-efs-sg"
  description = "Security group for EFS"
  vpc_id      = aws_vpc.utc_vpc.id

  ingress {
    description     = "NFS from App Server"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.app_server_sg.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "utc-efs-sg"
    env  = var.environment
    team = var.team
  }
}
