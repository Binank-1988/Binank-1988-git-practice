# Module: EKS Cluster - Main

# EKS Cluster
resource "aws_eks_cluster" "eks_cluster" {
  name     = var.eks_cluster_name
  role_arn = var.eks_master_role_arn
  version  = var.cluster_version

  vpc_config {
    subnet_ids              = var.vpc_public_subnets
    endpoint_private_access = var.cluster_endpoint_private_access
    endpoint_public_access  = var.cluster_endpoint_public_access
    public_access_cidrs     = var.cluster_endpoint_public_access_cidrs
  }

  kubernetes_network_config {
    service_ipv4_cidr = var.cluster_service_ipv4_cidr
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

# EKS Node Group - Private
resource "aws_eks_node_group" "eks_ng_private" {
  cluster_name    = aws_eks_cluster.eks_cluster.name
  node_group_name = "${var.name}-eks-ng-private"
  node_role_arn   = var.eks_nodegroup_role_arn
  subnet_ids      = var.vpc_private_subnets
  version         = var.cluster_version

  ami_type      = "AL2023_x86_64_STANDARD"
  capacity_type = "ON_DEMAND"
  disk_size     = 30
  instance_types = ["t3.medium"]

  remote_access {
    ec2_ssh_key = "eks-terraform-key"
  }

  scaling_config {
    desired_size = 6
    min_size     = 6
    max_size     = 7
  }

  update_config {
    max_unavailable = 1
  }

  tags = {
    Name = "Private-Node-Group"
  }
}

# Datasource: EKS Cluster Auth
data "aws_eks_cluster_auth" "cluster" {
  name = aws_eks_cluster.eks_cluster.id
}
