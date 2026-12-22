variable "region" {
  type        = string
  description = "Approved AWS sandbox region."
  default     = "us-east-1"
}

variable "name" {
  type        = string
  description = "Network name prefix."
  default     = "portfolio-dev"
  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.name))
    error_message = "Use 3-30 lowercase letters, numbers, or hyphens."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "Private IPv4 CIDR, /16 through /24."
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  type        = list(string)
  description = "Two distinct AZs available in the selected AWS region."
  default     = ["us-east-1a", "us-east-1b"]
  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2 && alltrue([for az in var.availability_zones : startswith(az, var.region) && length(az) == length(var.region) + 1])
    error_message = "Choose two distinct standard availability zones in the configured region."
  }
}
