# Module: EBS CSI Driver - Variables

variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "aws_region" {
  description = "AWS Region"
  type        = string
}

variable "oidc_provider_arn" {
  description = "OIDC Provider ARN"
  type        = string
}

variable "oidc_provider" {
  description = "OIDC Provider (extracted from ARN)"
  type        = string
}
