variable "aws_region" {
  description = "AWS region for this lab"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "lab07-eks"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster (pinned — do not use 'latest')"
  type        = string
  default     = "1.30"
}

variable "node_instance_type" {
  description = "Instance type for the managed node group (t3.small is the lab default; t3.micro is very tight for EKS nodes)"
  type        = string
  default     = "t3.small"
}

variable "node_desired_size" {
  description = "Desired number of nodes in the managed node group"
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "WARNING: creates a NAT Gateway at ~$32-36/month if left running. OFF by default. Enable only for a short demo, then destroy it the same day."
  type        = bool
  default     = false
}

variable "enable_container_insights" {
  description = "Install the amazon-cloudwatch-observability add-on (Container Insights) for pod/node metrics"
  type        = bool
  default     = true
}
