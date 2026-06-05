# Module: External DNS - Variables

variable "name" {
  description = "Name prefix for resources"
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
