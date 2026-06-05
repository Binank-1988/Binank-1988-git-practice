# Module: AWS Load Balancer Controller - Outputs

output "lbc_iam_policy_arn" {
  description = "LBC IAM Policy ARN"
  value       = aws_iam_policy.lbc_iam_policy.arn
}

output "lbc_iam_role_arn" {
  description = "AWS Load Balancer Controller IAM Role ARN"
  value       = aws_iam_role.lbc_iam_role.arn
}

output "lbc_helm_metadata" {
  description = "Metadata Block outlining status of the deployed release."
  value       = helm_release.loadbalancer_controller.metadata
}
