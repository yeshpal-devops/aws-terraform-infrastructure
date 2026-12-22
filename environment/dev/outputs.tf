output "vpc_id" {
  description = "VPC identifier."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Isolated subnet IDs by availability zone."
  value       = module.vpc.private_subnet_ids
}

output "private_route_table_id" {
  description = "Route table with only the implicit local route."
  value       = module.vpc.private_route_table_id
}
