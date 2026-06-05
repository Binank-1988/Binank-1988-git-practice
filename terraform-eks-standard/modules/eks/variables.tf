# Module: EKS Cluster - Variables

variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "eks_cluster_name" {
  description = "Full EKS cluster name"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = null
}

variable "cluster_service_ipv4_cidr" {
  description = "Service IPv4 CIDR for the Kubernetes cluster"
  type        = string
  default     = null
}

variable "cluster_endpoint_private_access" {
  description = "Whether the Amazon EKS private API server endpoint is enabled"
  type        = bool
  default     = false
}

variable "cluster_endpoint_public_access" {
  description = "Whether the Amazon EKS public API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "List of CIDR blocks which can access the Amazon EKS public API server endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "vpc_public_subnets" {
  description = "Public subnet IDs for EKS cluster"
  type        = list(string)
}

variable "vpc_private_subnets" {
  description = "Private subnet IDs for EKS node groups"
  type        = list(string)
}

variable "eks_master_role_arn" {
  description = "IAM Role ARN for EKS cluster master"
  type        = string
}

variable "eks_nodegroup_role_arn" {
  description = "IAM Role ARN for EKS node group"
  type        = string
}
