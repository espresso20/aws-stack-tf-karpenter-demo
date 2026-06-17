variable "region" {
  description = "AWS region to deploy into."
  type        = string
}

variable "aws_profile" {
  description = "Local AWS CLI/SSO profile used for credentials."
  type        = string
}

variable "cluster_name" {
  description = "Name of the EKS cluster. Also used to tag subnets/SGs for Karpenter discovery."
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes control-plane version for EKS."
  type        = string
  default     = "1.31"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC. /16 gives us room to carve per-AZ subnets."
  type        = string
  default     = "10.0.0.0/16"
}

variable "tags" {
  description = "Tags applied to all resources via the provider's default_tags."
  type        = map(string)
  default     = {}
}
