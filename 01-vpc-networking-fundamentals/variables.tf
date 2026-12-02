variable "aws_region" {
  description = "AWS region for this lab"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the lab VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "enable_nat_gateway" {
  description = "Create a NAT Gateway (OFF by default — ~$32-36/month if left on). Enable only for a short demo, then destroy."
  type        = bool
  default     = false
}
