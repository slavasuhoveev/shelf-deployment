output "address" {
  description = "RDS instance hostname"
  value       = aws_db_instance.postgres.address

  depends_on = [
    aws_vpc_security_group_ingress_rule.rds_postgres_from_eks
  ]
}

output "port" {
  description = "RDS instance port"
  value       = aws_db_instance.postgres.port
}

output "endpoint" {
  description = "RDS connection endpoint"
  value       = aws_db_instance.postgres.endpoint

  depends_on = [
    aws_vpc_security_group_ingress_rule.rds_postgres_from_eks
  ]
}

output "master_user_secret_arn" {
  description = "ARN of the RDS master credentials secret"
  value       = aws_db_instance.postgres.master_user_secret[0].secret_arn
}
