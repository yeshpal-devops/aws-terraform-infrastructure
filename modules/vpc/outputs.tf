output "vpc_id" {
  value = aws_vpc.example.id
}

output "private_subnet_ids" {
  value = { for az, subnet in aws_subnet.private : az => subnet.id }
}

output "private_route_table_id" {
  value = aws_route_table.private.id
}

output "public_ip_assignment" {
  value = { for az, subnet in aws_subnet.private : az => subnet.map_public_ip_on_launch }
}

output "dns_enabled" {
  value = aws_vpc.example.enable_dns_support && aws_vpc.example.enable_dns_hostnames
}

output "subnet_cidrs" {
  value = local.subnet_cidrs
}
