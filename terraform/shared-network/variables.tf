variable "environment" {
  description = "Environment name"
  type        = string
  default     = "development"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability zones"
  type        = list(string)
  default     = ["ap-northeast-2a", "ap-northeast-2c"]
}

variable "public_subnets" {
  description = "CIDR blocks for public subnets (including MSK + EMR)"
  type        = list(string)
  default     = [
    "10.0.1.0/24",  # General Public
    "10.0.2.0/24",  # MSK Subnet A
    "10.0.3.0/24",  # MSK Subnet C
    "10.0.4.0/24",  # EMR Subnet A
    "10.0.5.0/24"   # EMR Subnet C
  ]
}