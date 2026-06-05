# Root-level Outputs

output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "cluster_endpoint" {
  description = "The endpoint for the EKS Kubernetes API"
  value       = module.eks.cluster_endpoint
}

output "cluster_id" {
  description = "The name/id of the EKS cluster"
  value       = module.eks.cluster_id
}

output "ec2_bastion_public_ip" {
  description = "Elastic IP associated to the Bastion Host"
  value       = module.ec2.bastion_public_ip
}

output "account_id" {
  description = "Current AWS Account ID"
  value       = module.iam.account_id
}
