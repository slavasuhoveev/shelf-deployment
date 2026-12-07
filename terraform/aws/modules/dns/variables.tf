variable "cluster_name" {
  description = "EKS cluster name used to discover ALB"
  type        = string
}

variable "zone_id" {
  description = "Route 53 hosted zone ID"
  type        = string
}

variable "domain_names" {
  description = "Domain names pointing to the ALB"
  type        = set(string)
}
