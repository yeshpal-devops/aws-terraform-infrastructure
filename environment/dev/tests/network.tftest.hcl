mock_provider "aws" {}

run "isolated_network" {
  command = plan

  assert {
    condition     = length(module.vpc.private_subnet_ids) == 2
    error_message = "Expected two isolated subnets."
  }

  assert {
    condition     = alltrue([for enabled in module.vpc.public_ip_assignment : !enabled])
    error_message = "Public IPv4 assignment must be disabled."
  }

  assert {
    condition     = module.vpc.dns_enabled
    error_message = "DNS support and hostnames must be enabled."
  }

  assert {
    condition     = length(distinct(values(module.vpc.subnet_cidrs))) == 2
    error_message = "Subnets must use distinct CIDRs."
  }
}

run "reject_duplicate_az" {
  command = plan

  variables {
    availability_zones = ["us-east-1a", "us-east-1a"]
  }

  expect_failures = [var.availability_zones]
}
