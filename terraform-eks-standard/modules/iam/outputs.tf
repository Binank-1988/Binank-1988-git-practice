# Module: IAM - Outputs

output "account_id" {
  description = "Current AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "eks_master_role_arn" {
  description = "IAM Role ARN for EKS cluster master"
  value       = aws_iam_role.eks_master_role.arn
}

output "eks_master_role_name" {
  description = "IAM Role name for EKS cluster master"
  value       = aws_iam_role.eks_master_role.name
}

output "eks_nodegroup_role_arn" {
  description = "IAM Role ARN for EKS node group"
  value       = aws_iam_role.eks_nodegroup_role.arn
}

output "eks_nodegroup_role_name" {
  description = "IAM Role name for EKS node group"
  value       = aws_iam_role.eks_nodegroup_role.name
}

output "eks_admin_role_arn" {
  description = "IAM Role ARN for EKS admin"
  value       = aws_iam_role.eks_admin_role.arn
}

output "eks_readonly_role_arn" {
  description = "IAM Role ARN for EKS read-only"
  value       = aws_iam_role.eks_readonly_role.arn
}

output "eks_developer_role_arn" {
  description = "IAM Role ARN for EKS developer"
  value       = aws_iam_role.eks_developer_role.arn
}

output "admin_user_arn" {
  description = "ARN of the admin IAM user"
  value       = aws_iam_user.admin_user.arn
}

output "admin_user_name" {
  description = "Name of the admin IAM user"
  value       = aws_iam_user.admin_user.name
}

output "basic_user_arn" {
  description = "ARN of the basic IAM user"
  value       = aws_iam_user.basic_user.arn
}

output "basic_user_name" {
  description = "Name of the basic IAM user"
  value       = aws_iam_user.basic_user.name
}

output "aws_iam_openid_connect_provider_arn" {
  description = "AWS IAM Open ID Connect Provider ARN"
  value       = aws_iam_openid_connect_provider.oidc_provider.arn
}

output "aws_iam_oidc_connect_provider_extract_from_arn" {
  description = "AWS IAM Open ID Connect Provider extracted from ARN"
  value       = element(split("oidc-provider/", aws_iam_openid_connect_provider.oidc_provider.arn), 1)
}
