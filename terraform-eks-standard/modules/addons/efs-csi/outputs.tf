# Module: EFS CSI Driver - Outputs

output "efs_csi_iam_policy_arn" {
  description = "EFS CSI IAM Policy ARN"
  value       = aws_iam_policy.efs_csi_iam_policy.arn
}

output "efs_csi_iam_role_arn" {
  description = "EFS CSI IAM Role ARN"
  value       = aws_iam_role.efs_csi_iam_role.arn
}

output "efs_helm_metadata" {
  description = "Metadata Block outlining status of the deployed release."
  value       = helm_release.efs_csi_driver.metadata
}
