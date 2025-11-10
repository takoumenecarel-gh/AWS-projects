# DB Subnet Group
resource "aws_db_subnet_group" "utc_db_subnet_group" {
  name       = "utc-db-subnet-group"
  subnet_ids = [
    aws_subnet.private_1a_2.id,
    aws_subnet.private_1b_2.id,
    aws_subnet.private_1c_2.id
  ]

  tags = {
    Name = "utc-db-subnet-group"
    env  = var.environment
    team = var.team
  }
}

# RDS MySQL Instance
resource "aws_db_instance" "utc_db" {
  identifier             = "utc-dev-database"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp2"
  storage_encrypted      = true
  
  db_name  = "utcdb"
  username = var.db_username
  password = var.db_password
  
  db_subnet_group_name   = aws_db_subnet_group.utc_db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.database_sg.id]
  
  multi_az               = false
  publicly_accessible    = false
  skip_final_snapshot    = true
  
  backup_retention_period = 7
  backup_window          = "03:00-04:00"
  maintenance_window     = "mon:04:00-mon:05:00"

  tags = {
    Name = "utc-dev-database"
    env  = var.environment
    team = var.team
  }
}
