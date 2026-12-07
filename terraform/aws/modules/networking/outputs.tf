output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = [
    aws_subnet.public_1a.id,
    aws_subnet.public_1b.id,
  ]

  depends_on = [
    aws_route.public_internet,
    aws_route_table_association.public_1a,
    aws_route_table_association.public_1b,
  ]
}

output "private_subnet_ids" {
  value = [
    aws_subnet.private_1a.id,
    aws_subnet.private_1b.id,
  ]

  depends_on = [
    aws_route_table_association.private_1a,
    aws_route_table_association.private_1b,
  ]
}
