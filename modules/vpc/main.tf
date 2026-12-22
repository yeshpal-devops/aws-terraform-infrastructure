resource "aws_vpc" "example" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = var.name }
}

locals {
  subnet_cidrs = {
    for az in sort(var.availability_zones) : az => cidrsubnet(var.vpc_cidr, 4, index(sort(var.availability_zones), az))
  }
}

resource "aws_subnet" "private" {
  for_each                = local.subnet_cidrs
  vpc_id                  = aws_vpc.example.id
  availability_zone       = each.key
  cidr_block              = each.value
  map_public_ip_on_launch = false

  tags = { Name = "${var.name}-${each.key}-isolated" }
}

# No Internet Gateway, NAT Gateway, or default internet route is created.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.example.id
  tags   = { Name = "${var.name}-isolated" }
}

resource "aws_route_table_association" "private" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

# Adopts the default security group of this VPC and removes implicit rules.
# Never import or reuse a production VPC for this lab.
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.example.id

  ingress = []
  egress  = []
  tags    = { Name = "${var.name}-default-deny" }
}
