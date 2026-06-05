# Module: Kubernetes RBAC & Config - Variables

variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
}

variable "eks_cluster_id" {
  description = "EKS Cluster ID"
  type        = string
}

variable "eks_nodegroup_role_arn" {
  description = "IAM Role ARN for EKS node group"
  type        = string
}

variable "eks_admin_role_arn" {
  description = "IAM Role ARN for EKS admin"
  type        = string
}

variable "eks_readonly_role_arn" {
  description = "IAM Role ARN for EKS read-only"
  type        = string
}

variable "eks_developer_role_arn" {
  description = "IAM Role ARN for EKS developer"
  type        = string
}

variable "basic_user_arn" {
  description = "ARN of the basic IAM user"
  type        = string
}

variable "basic_user_name" {
  description = "Name of the basic IAM user"
  type        = string
}

variable "admin_user_arn" {
  description = "ARN of the admin IAM user"
  type        = string
}

variable "admin_user_name" {
  description = "Name of the admin IAM user"
  type        = string
}
