variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
}

variable "instance_types" {
  type = list(string)
}

variable "disk_size" {
  type = number
}

variable "min_size" {
  type = number
}

variable "max_size" {
  type = number
}

variable "desired_size" {
  type = number
}

variable "rds_engine_version" {
  type = string
}

variable "rds_instance_class" {
  type = string
}

variable "rds_allocated_storage" {
  type = number
}

variable "rds_multi_az" {
  type = bool
}

variable "rds_backup_retention_period" {
  type = number
}

variable "rds_master_username" {
  type = string
}

variable "root_domain" {
  description = "Root domain name"
  type        = string
}

variable "enable_dns" {
  description = "Enable DNS records for an existing ALB"
  type        = bool
  default     = false
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "eks_public_access_cidrs" {
  description = "Allowed public CIDR blocks for EKS API"
  type        = list(string)
}
