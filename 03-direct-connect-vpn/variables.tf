variable "aws_region" {
  description = "AWS region for this lab"
  type        = string
  default     = "us-east-1"
}

variable "onprem_cidr" {
  description = "CIDR of the simulated on-premises network"
  type        = string
  default     = "192.168.0.0/16"
}
