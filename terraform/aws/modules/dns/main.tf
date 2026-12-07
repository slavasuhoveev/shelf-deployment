data "aws_lb" "ingress" {
  tags = {
    "elbv2.k8s.aws/cluster" = var.cluster_name
  }
}

resource "aws_route53_record" "services" {
  for_each = var.domain_names

  zone_id = var.zone_id
  name    = each.value
  type    = "A"

  alias {
    name                   = "dualstack.${data.aws_lb.ingress.dns_name}"
    zone_id                = data.aws_lb.ingress.zone_id
    evaluate_target_health = false
  }
}
