# Environment Outputs

output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "cluster_id" {
  description = "The name/id of the EKS cluster"
  value       = module.eks.cluster_id
}

output "cluster_endpoint" {
  description = "The endpoint for the EKS Kubernetes API"
  value       = module.eks.cluster_endpoint
}

output "ec2_bastion_public_ip" {
  description = "Elastic IP associated to the Bastion Host"
  value       = module.ec2.bastion_public_ip
}

output "account_id" {
  description = "Current AWS Account ID"
  value       = module.iam.account_id
}

output "aws_iam_openid_connect_provider_arn" {
  description = "AWS IAM Open ID Connect Provider ARN"
  value       = module.iam.aws_iam_openid_connect_provider_arn
}

output "lbc_iam_role_arn" {
  description = "AWS Load Balancer Controller IAM Role ARN"
  value       = module.lbc.lbc_iam_role_arn
}

output "externaldns_iam_role_arn" {
  description = "External DNS IAM Role ARN"
  value       = module.external_dns.externaldns_iam_role_arn
}

output "ebs_csi_iam_role_arn" {
  description = "EBS CSI IAM Role ARN"
  value       = module.ebs_csi.ebs_csi_iam_role_arn
}

output "efs_csi_iam_role_arn" {
  description = "EFS CSI IAM Role ARN"
  value       = module.efs_csi.efs_csi_iam_role_arn
}

output "cluster_autoscaler_iam_role_arn" {
  description = "Cluster Autoscaler IAM Role ARN"
  value       = module.cluster_autoscaler.cluster_autoscaler_iam_role_arn
}

# Add these to environments/development/outputs.tf

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "private_subnets" {
  description = "List of IDs of private subnets"
  value       = module.vpc.private_subnets
}