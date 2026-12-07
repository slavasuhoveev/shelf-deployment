output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "cluster_security_group_id" {
  description = "Security group ID created by EKS"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}
