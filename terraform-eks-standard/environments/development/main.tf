# Environment: Development - Main
# Calls each module directly with environment-specific variable values

terraform {
  required_version = ">= 1.14.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.33.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.0.1"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.1.1"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.5.0"
    }
  }
 backend "s3" {
    bucket         = "terraform-on-aws-eks20260511"
    key            = "dev/eks-cluster/terraform.tfstate"
    region         = "us-east-1"
    use_lockfile = "true"
 #   dynamodb_table = "dev-ekscluster20260221"
  }
}


#terraform {
#  required_version = ">= 1.6.0"
#  required_providers {
#    aws = {
#      source  = "hashicorp/aws"
#      version = ">= 5.31"
#    }
#    kubernetes = {
#      source  = "hashicorp/kubernetes"
#      version = ">= 2.20"
#    }
#    helm = {
#      source  = "hashicorp/helm"
#      version = "~> 2.9"
#    }
#    http = {
#      source  = "hashicorp/http"
#      version = ">= 3.3"
#    }
#  }
#
#  backend "s3" {
#    bucket         = "terraform-on-aws-eks20260221"
#    key            = "dev/eks-cluster/terraform.tfstate"
#    region         = "us-east-1"
#    dynamodb_table = "dev-ekscluster20260221"
#  }
#}

provider "aws" {
  region = var.aws_region
}

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
  token                  = module.eks.cluster_auth_token
}

provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
    token                  = module.eks.cluster_auth_token
  }
}

provider "http" {}

locals {
  name             = "${var.business_divsion}-${var.environment}"
  eks_cluster_name = "${var.business_divsion}-${var.environment}-${var.cluster_name}"
  common_tags = {
    owners      = var.business_divsion
    environment = var.environment
  }
}

# -----------------------------------------------
# Module: VPC
# -----------------------------------------------
module "vpc" {
  source = "../../modules/vpc"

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
  source = "../../modules/ec2"

  name             = local.name
  common_tags      = local.common_tags
  vpc_id           = module.vpc.vpc_id
  public_subnet_id = module.vpc.public_subnets[0]
  instance_type    = var.instance_type
  instance_keypair = var.instance_keypair
}

# -----------------------------------------------
# Module: IAM
# -----------------------------------------------
module "iam" {
  source = "../../modules/iam"

  name            = local.name
  common_tags     = local.common_tags
  oidc_issuer_url = module.eks.oidc_issuer_url

  eks_oidc_root_ca_thumbprint = var.eks_oidc_root_ca_thumbprint
}

# -----------------------------------------------
# Module: EKS Cluster
# -----------------------------------------------
module "eks" {
  source = "../../modules/eks"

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
  source = "../../modules/kubernetes"

  name                   = local.name
  common_tags            = local.common_tags
  eks_cluster_id         = module.eks.cluster_id
  eks_nodegroup_role_arn = module.iam.eks_nodegroup_role_arn
  eks_admin_role_arn     = module.iam.eks_admin_role_arn
  eks_readonly_role_arn  = module.iam.eks_readonly_role_arn
  eks_developer_role_arn = module.iam.eks_developer_role_arn
  basic_user_arn         = module.iam.basic_user_arn
  basic_user_name        = module.iam.basic_user_name
  admin_user_arn         = module.iam.admin_user_arn
  admin_user_name        = module.iam.admin_user_name
}

# -----------------------------------------------
# Module: AWS Load Balancer Controller
# -----------------------------------------------
module "lbc" {
  source = "../../modules/addons/lbc"

  name             = local.name
  aws_region       = var.aws_region
  eks_cluster_name = local.eks_cluster_name
  vpc_id           = module.vpc.vpc_id
  oidc_provider_arn = module.iam.aws_iam_openid_connect_provider_arn
  oidc_provider     = module.iam.aws_iam_oidc_connect_provider_extract_from_arn
}

# -----------------------------------------------
# Module: External DNS
# -----------------------------------------------
module "external_dns" {
  source = "../../modules/addons/external-dns"

  name              = local.name
  oidc_provider_arn = module.iam.aws_iam_openid_connect_provider_arn
  oidc_provider     = module.iam.aws_iam_oidc_connect_provider_extract_from_arn
}

# -----------------------------------------------
# Module: EBS CSI Driver
# -----------------------------------------------
module "ebs_csi" {
  source = "../../modules/addons/ebs-csi"

  name              = local.name
  aws_region        = var.aws_region
  oidc_provider_arn = module.iam.aws_iam_openid_connect_provider_arn
  oidc_provider     = module.iam.aws_iam_oidc_connect_provider_extract_from_arn
}

# -----------------------------------------------
# Module: EFS CSI Driver
# -----------------------------------------------
module "efs_csi" {
  source = "../../modules/addons/efs-csi"

  name              = local.name
  aws_region        = var.aws_region
  oidc_provider_arn = module.iam.aws_iam_openid_connect_provider_arn
  oidc_provider     = module.iam.aws_iam_oidc_connect_provider_extract_from_arn
}

# -----------------------------------------------
# Module: Cluster Autoscaler
# -----------------------------------------------
module "cluster_autoscaler" {
  source = "../../modules/addons/cluster-autoscaler"

  name              = local.name
  aws_region        = var.aws_region
  eks_cluster_name  = local.eks_cluster_name
  oidc_provider_arn = module.iam.aws_iam_openid_connect_provider_arn
  oidc_provider     = module.iam.aws_iam_oidc_connect_provider_extract_from_arn
}

# -----------------------------------------------
# Module: Metrics Server
# -----------------------------------------------
module "metrics_server" {
  source = "../../modules/addons/metrics-server"

  name = local.name
}
