variable "aws_region" {
  description = "AWS region for this lab"
  type        = string
  default     = "us-east-1"
}

variable "domain_name" {
  description = "Domain for the Route 53 hosted zone (use a domain you own, or example.local for a lab-only zone)"
  type        = string
  default     = "example.local"
}
