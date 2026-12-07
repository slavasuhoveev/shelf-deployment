output "domain_names" {
  description = "Configured DNS record names"

  value = {
    for domain, record in aws_route53_record.services :
    domain => record.fqdn
  }
}

output "load_balancer_dns_name" {
  description = "Application Load Balancer DNS name"
  value       = data.aws_lb.ingress.dns_name
}
