
# ==========================================
# VPC MODULE
# ==========================================

module "vpc" {
  source       = "./modules/vpc"
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  subnet_cidr  = var.subnet_cidr
}

moved {
  from = aws_vpc.contentsphere_vpc
  to   = module.vpc.aws_vpc.contentsphere_vpc
}

moved {
  from = aws_subnet.contentsphere_subnet
  to   = module.vpc.aws_subnet.contentsphere_subnet
}

moved {
  from = aws_internet_gateway.contentsphere_igw
  to   = module.vpc.aws_internet_gateway.contentsphere_igw
}

moved {
  from = aws_route_table.contentsphere_rt
  to   = module.vpc.aws_route_table.contentsphere_rt
}

moved {
  from = aws_route_table_association.contentsphere_rta
  to   = module.vpc.aws_route_table_association.contentsphere_rta
}


# ==========================================
# SECURITY GROUP MODULE
# ==========================================

module "security_group" {
  source       = "./modules/security-group"
  project_name = var.project_name
  vpc_id       = module.vpc.vpc_id
  my_ip        = var.my_ip
}

moved {
  from = aws_security_group.contentsphere_sg
  to   = module.security_group.aws_security_group.contentsphere_sg
}


# ==========================================
# UBUNTU AMI DATA SOURCE
# ==========================================

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}


# ==========================================
# EC2 MODULE
# ==========================================

module "ec2" {
  source            = "./modules/ec2"
  project_name      = var.project_name
  ami_id            = data.aws_ami.ubuntu.id
  instance_type     = var.instance_type
  subnet_id         = module.vpc.subnet_id
  security_group_id = module.security_group.security_group_id
}

moved {
  from = aws_instance.contentsphere_ec2
  to   = module.ec2.aws_instance.contentsphere_ec2
}


# ==========================================
# ELASTIC IP
# ==========================================

resource "aws_eip" "contentsphere_eip" {
  domain   = "vpc"
  instance = module.ec2.instance_id

  tags = {
    Name = "${var.project_name}-EIP"
  }
}


# ==========================================
# S3 MODULE
# ==========================================

module "s3" {
  source       = "./modules/s3"
  project_name = var.project_name
  account_id   = data.aws_caller_identity.current.account_id
}

moved {
  from = aws_s3_bucket.contentsphere_bucket
  to   = module.s3.aws_s3_bucket.contentsphere_bucket
}


# ==========================================
# AWS ACCOUNT DATA SOURCE
# ==========================================

data "aws_caller_identity" "current" {}

