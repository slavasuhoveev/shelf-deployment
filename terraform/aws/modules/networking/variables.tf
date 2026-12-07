variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "public_subnet_1a_cidr" {
  type = string
}

variable "public_subnet_1b_cidr" {
  type = string
}

variable "private_subnet_1a_cidr" {
  type = string
}

variable "private_subnet_1b_cidr" {
  type = string
}

variable "availability_zone_1a" {
  type = string
}

variable "availability_zone_1b" {
  type = string
}
