# Root Main - Calls all child modules

locals {
  owners      = var.business_divsion
  environment = var.environment
  name        = "${var.business_divsion}-${var.environment}"
  common_tags = {
    owners      = local.owners
    environment = local.environment
  }
  eks_cluster_name = "${local.name}-${var.cluster_name}"
}

# -----------------------------------------------
# Module: VPC
# -----------------------------------------------
module "vpc" {
  source = "./modules/vpc"

  name             = local.name
  eks_cluster_name = local.eks_cluster_name
  common_tags      = local.common_tags

  vpc_name                               = var.vpc_name
  vpc_cidr_block                         = var.vpc_cidr_block
  vpc_public_subnets                     = var.vpc_public_subnets
  vpc_private_subnets                    = var.vpc_private_subnets
  vpc_database_subnets                   = var.vpc_database_subnets
  vpc_create_database_subnet_group       = var.vpc_create_database_subnet_group
  vpc_create_database_subnet_route_table = var.vpc_create_database_subnet_route_table
  vpc_enable_nat_gateway                 = var.vpc_enable_nat_gateway
  vpc_single_nat_gateway                 = var.vpc_single_nat_gateway
}

# -----------------------------------------------
# Module: EC2 Bastion Host
# -----------------------------------------------
module "ec2" {
  source = "./modules/ec2"

  name             = local.name
  common_tags      = local.common_tags
  vpc_id           = module.vpc.vpc_id
  public_subnet_id = module.vpc.public_subnets[0]
  instance_type    = var.instance_type
  instance_keypair = var.instance_keypair
}

# -----------------------------------------------
# Module: IAM (Users, Roles, Groups, OIDC)
# -----------------------------------------------
module "iam" {
  source = "./modules/iam"

  name             = local.name
  common_tags      = local.common_tags
  eks_cluster_arn  = module.eks.cluster_arn
  cluster_endpoint = module.eks.cluster_endpoint
  oidc_issuer_url  = module.eks.oidc_issuer_url

  eks_oidc_root_ca_thumbprint = var.eks_oidc_root_ca_thumbprint
}

# -----------------------------------------------
# Module: EKS Cluster
# -----------------------------------------------
module "eks" {
  source = "./modules/eks"

  name                                 = local.name
  eks_cluster_name                     = local.eks_cluster_name
  common_tags                          = local.common_tags
  cluster_version                      = var.cluster_version
  cluster_service_ipv4_cidr            = var.cluster_service_ipv4_cidr
  cluster_endpoint_private_access      = var.cluster_endpoint_private_access
  cluster_endpoint_public_access       = var.cluster_endpoint_public_access
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  vpc_public_subnets                   = module.vpc.public_subnets
  vpc_private_subnets                  = module.vpc.private_subnets
  eks_master_role_arn                  = module.iam.eks_master_role_arn
  eks_nodegroup_role_arn               = module.iam.eks_nodegroup_role_arn
}

# -----------------------------------------------
# Module: Kubernetes RBAC & Config
# -----------------------------------------------
module "kubernetes" {
  source = "./modules/kubernetes"

  name                            = local.name
  common_tags                     = local.common_tags
  eks_cluster_id                  = module.eks.cluster_id
  eks_nodegroup_role_arn          = module.iam.eks_nodegroup_role_arn
  eks_admin_role_arn              = module.iam.eks_admin_role_arn
  eks_readonly_role_arn           = module.iam.eks_readonly_role_arn
  eks_developer_role_arn          = module.iam.eks_developer_role_arn
  basic_user_arn                  = module.iam.basic_user_arn
  basic_user_name                 = module.iam.basic_user_name
  admin_user_arn                  = module.iam.admin_user_arn
  admin_user_name                 = module.iam.admin_user_name
}
