# Module: IAM - Variables

variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
}

variable "eks_cluster_arn" {
  description = "EKS Cluster ARN"
  type        = string
  default     = ""
}

variable "cluster_endpoint" {
  description = "EKS Cluster endpoint"
  type        = string
  default     = ""
}

variable "oidc_issuer_url" {
  description = "OIDC Issuer URL from the EKS cluster"
  type        = string
}

variable "eks_oidc_root_ca_thumbprint" {
  description = "Thumbprint of Root CA for EKS OIDC, Valid until 2037"
  type        = string
  default     = "9e99a48a9960b14926bb7f3b02e22da2b0ab7280"
}
