# VPC
resource "aws_vpc" "utc_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "utc-vpc"
    env  = var.environment
    team = var.team
  }
}

# Internet Gateway
resource "aws_internet_gateway" "utc_igw" {
  vpc_id = aws_vpc.utc_vpc.id

  tags = {
    Name = "utc-igw"
    env  = var.environment
    team = var.team
  }
}

# Public Subnets (3 total: 1a, 1b, 1c)
resource "aws_subnet" "public_1a" {
  vpc_id                  = aws_vpc.utc_vpc.id
  cidr_block              = "10.10.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "utc-public-1a"
    env  = var.environment
    team = var.team
  }
}

resource "aws_subnet" "public_1b" {
  vpc_id                  = aws_vpc.utc_vpc.id
  cidr_block              = "10.10.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    Name = "utc-public-1b"
    env  = var.environment
    team = var.team
  }
}

resource "aws_subnet" "public_1c" {
  vpc_id                  = aws_vpc.utc_vpc.id
  cidr_block              = "10.10.3.0/24"
  availability_zone       = "${var.aws_region}c"
  map_public_ip_on_launch = true

  tags = {
    Name = "utc-public-1c"
    env  = var.environment
    team = var.team
  }
}

# Private Subnets (6 total: 2 in each AZ)
resource "aws_subnet" "private_1a_1" {
  vpc_id            = aws_vpc.utc_vpc.id
  cidr_block        = "10.10.11.0/24"
  availability_zone = "${var.aws_region}a"

  tags = {
    Name = "utc-private-1a-1"
    env  = var.environment
    team = var.team
  }
}

resource "aws_subnet" "private_1a_2" {
  vpc_id            = aws_vpc.utc_vpc.id
  cidr_block        = "10.10.12.0/24"
  availability_zone = "${var.aws_region}a"

  tags = {
    Name = "utc-private-1a-2"
    env  = var.environment
    team = var.team
  }
}

resource "aws_subnet" "private_1b_1" {
  vpc_id            = aws_vpc.utc_vpc.id
  cidr_block        = "10.10.21.0/24"
  availability_zone = "${var.aws_region}b"

  tags = {
    Name = "utc-private-1b-1"
    env  = var.environment
    team = var.team
  }
}

resource "aws_subnet" "private_1b_2" {
  vpc_id            = aws_vpc.utc_vpc.id
  cidr_block        = "10.10.22.0/24"
  availability_zone = "${var.aws_region}b"

  tags = {
    Name = "utc-private-1b-2"
    env  = var.environment
    team = var.team
  }
}

resource "aws_subnet" "private_1c_1" {
  vpc_id            = aws_vpc.utc_vpc.id
  cidr_block        = "10.10.31.0/24"
  availability_zone = "${var.aws_region}c"

  tags = {
    Name = "utc-private-1c-1"
    env  = var.environment
    team = var.team
  }
}

resource "aws_subnet" "private_1c_2" {
  vpc_id            = aws_vpc.utc_vpc.id
  cidr_block        = "10.10.32.0/24"
  availability_zone = "${var.aws_region}c"

  tags = {
    Name = "utc-private-1c-2"
    env  = var.environment
    team = var.team
  }
}

# Elastic IPs for NAT Gateways
resource "aws_eip" "nat_1a" {
  domain = "vpc"

  tags = {
    Name = "utc-nat-eip-1a"
    env  = var.environment
    team = var.team
  }

  depends_on = [aws_internet_gateway.utc_igw]
}

resource "aws_eip" "nat_1b" {
  domain = "vpc"

  tags = {
    Name = "utc-nat-eip-1b"
    env  = var.environment
    team = var.team
  }

  depends_on = [aws_internet_gateway.utc_igw]
}

resource "aws_eip" "nat_1c" {
  domain = "vpc"

  tags = {
    Name = "utc-nat-eip-1c"
    env  = var.environment
    team = var.team
  }

  depends_on = [aws_internet_gateway.utc_igw]
}

# NAT Gateways
resource "aws_nat_gateway" "nat_1a" {
  allocation_id = aws_eip.nat_1a.id
  subnet_id     = aws_subnet.public_1a.id

  tags = {
    Name = "utc-nat-1a"
    env  = var.environment
    team = var.team
  }

  depends_on = [aws_internet_gateway.utc_igw]
}

resource "aws_nat_gateway" "nat_1b" {
  allocation_id = aws_eip.nat_1b.id
  subnet_id     = aws_subnet.public_1b.id

  tags = {
    Name = "utc-nat-1b"
    env  = var.environment
    team = var.team
  }

  depends_on = [aws_internet_gateway.utc_igw]
}

resource "aws_nat_gateway" "nat_1c" {
  allocation_id = aws_eip.nat_1c.id
  subnet_id     = aws_subnet.public_1c.id

  tags = {
    Name = "utc-nat-1c"
    env  = var.environment
    team = var.team
  }

  depends_on = [aws_internet_gateway.utc_igw]
}

# Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.utc_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.utc_igw.id
  }

  tags = {
    Name = "utc-public-rt"
    env  = var.environment
    team = var.team
  }
}

# Private Route Tables
resource "aws_route_table" "private_1a" {
  vpc_id = aws_vpc.utc_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_1a.id
  }

  tags = {
    Name = "utc-private-rt-1a"
    env  = var.environment
    team = var.team
  }
}

resource "aws_route_table" "private_1b" {
  vpc_id = aws_vpc.utc_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_1b.id
  }

  tags = {
    Name = "utc-private-rt-1b"
    env  = var.environment
    team = var.team
  }
}

resource "aws_route_table" "private_1c" {
  vpc_id = aws_vpc.utc_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_1a.id  # Using NAT from 1a for 1c
  }

  tags = {
    Name = "utc-private-rt-1c"
    env  = var.environment
    team = var.team
  }
}

# Route Table Associations - Public
resource "aws_route_table_association" "public_1a" {
  subnet_id      = aws_subnet.public_1a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_1b" {
  subnet_id      = aws_subnet.public_1b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_1c" {
  subnet_id      = aws_subnet.public_1c.id
  route_table_id = aws_route_table.public.id
}

# Route Table Associations - Private
resource "aws_route_table_association" "private_1a_1" {
  subnet_id      = aws_subnet.private_1a_1.id
  route_table_id = aws_route_table.private_1a.id
}

resource "aws_route_table_association" "private_1a_2" {
  subnet_id      = aws_subnet.private_1a_2.id
  route_table_id = aws_route_table.private_1a.id
}

resource "aws_route_table_association" "private_1b_1" {
  subnet_id      = aws_subnet.private_1b_1.id
  route_table_id = aws_route_table.private_1b.id
}

resource "aws_route_table_association" "private_1b_2" {
  subnet_id      = aws_subnet.private_1b_2.id
  route_table_id = aws_route_table.private_1b.id
}

resource "aws_route_table_association" "private_1c_1" {
  subnet_id      = aws_subnet.private_1c_1.id
  route_table_id = aws_route_table.private_1c.id
}

resource "aws_route_table_association" "private_1c_2" {
  subnet_id      = aws_subnet.private_1c_2.id
  route_table_id = aws_route_table.private_1c.id
}
