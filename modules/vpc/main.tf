# VPC
resource "aws_vpc" "contentsphere_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-VPC"
  }
}

# Public Subnet
resource "aws_subnet" "contentsphere_subnet" {
  vpc_id                  = aws_vpc.contentsphere_vpc.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-Public-Subnet"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "contentsphere_igw" {
  vpc_id = aws_vpc.contentsphere_vpc.id

  tags = {
    Name = "${var.project_name}-IGW"
  }
}

# Route Table
resource "aws_route_table" "contentsphere_rt" {
  vpc_id = aws_vpc.contentsphere_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.contentsphere_igw.id
  }

  tags = {
    Name = "${var.project_name}-Route-Table"
  }
}

# Route Table Association
resource "aws_route_table_association" "contentsphere_rta" {
  subnet_id      = aws_subnet.contentsphere_subnet.id
  route_table_id = aws_route_table.contentsphere_rt.id
}
