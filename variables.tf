variable "aws_region" {
  description = "AWS Region"
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project Name"
  default     = "ContentSphere"
}

variable "environment" {
  description = "Environment"
  default     = "Development"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "subnet_cidr" {
  default = "10.0.1.0/24"
}

variable "instance_type" {
  default = "c7i-flex.large"
}

variable "my_ip" {
  description = "23.20.68.183/32"
  type        = string
}
