# Module: IAM - Main
# Contains: EKS Master Role, Node Group Role, Admin/Basic/ReadOnly/Developer Users, Groups, OIDC

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

# -----------------------------------------------
# EKS Master IAM Role
# -----------------------------------------------
resource "aws_iam_role" "eks_master_role" {
  name = "${var.name}-eks-master-role"
  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "Service": "eks.amazonaws.com" },
      "Action": "sts:AssumeRole"
    }
  ]
}
POLICY
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEKSClusterPolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_master_role.name
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEKSVPCResourceController" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
  role       = aws_iam_role.eks_master_role.name
}

# -----------------------------------------------
# EKS Node Group IAM Role
# -----------------------------------------------
resource "aws_iam_role" "eks_nodegroup_role" {
  name = "${var.name}-eks-nodegroup-role"
  assume_role_policy = jsonencode({
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEKSWorkerNodePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.eks_nodegroup_role.name
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEKS_CNI_Policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.eks_nodegroup_role.name
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEC2ContainerRegistryReadOnly" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.eks_nodegroup_role.name
}

# -----------------------------------------------
# OIDC Provider
# -----------------------------------------------
resource "aws_iam_openid_connect_provider" "oidc_provider" {
  client_id_list  = ["sts.${data.aws_partition.current.dns_suffix}"]
  thumbprint_list = [var.eks_oidc_root_ca_thumbprint]
  url             = var.oidc_issuer_url

  tags = merge({ Name = "${var.name}-eks-irsa" }, var.common_tags)
}

# -----------------------------------------------
# Admin User (Full AWS Access)
# -----------------------------------------------
resource "aws_iam_user" "admin_user" {
  name          = "${var.name}-eksadmin1"
  path          = "/"
  force_destroy = true
  tags          = var.common_tags
}

resource "aws_iam_user_policy_attachment" "admin_user" {
  user       = aws_iam_user.admin_user.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# -----------------------------------------------
# Basic User (EKS Dashboard Access)
# -----------------------------------------------
resource "aws_iam_user" "basic_user" {
  name          = "${var.name}-eksadmin2"
  path          = "/"
  force_destroy = true
  tags          = var.common_tags
}

resource "aws_iam_user_policy" "basic_user_eks_policy" {
  name = "${var.name}-eks-dashboard-full-access-policy"
  user = aws_iam_user.basic_user.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["iam:ListRoles", "eks:*", "ssm:GetParameter"]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}

# -----------------------------------------------
# EKS Admin Role + Group + User
# -----------------------------------------------
resource "aws_iam_role" "eks_admin_role" {
  name = "${var.name}-eks-admin-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Sid       = ""
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
    }]
  })
  tags = { tag-key = "${var.name}-eks-admin-role" }
}

resource "aws_iam_role_policy" "eks_admin_role_policy" {
  name = "eks-full-access-policy"
  role = aws_iam_role.eks_admin_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["iam:ListRoles", "eks:*", "ssm:GetParameter"]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}

resource "aws_iam_group" "eksadmins_iam_group" {
  name = "${var.name}-eksadmins"
  path = "/"
}

resource "aws_iam_group_policy" "eksadmins_iam_group_assumerole_policy" {
  name  = "${var.name}-eksadmins-group-policy"
  group = aws_iam_group.eksadmins_iam_group.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["sts:AssumeRole"]
      Effect   = "Allow"
      Sid      = "AllowAssumeOrganizationAccountRole"
      Resource = aws_iam_role.eks_admin_role.arn
    }]
  })
}

resource "aws_iam_user" "eksadmin_user" {
  name          = "${var.name}-eksadmin3"
  path          = "/"
  force_destroy = true
  tags          = var.common_tags
}

resource "aws_iam_group_membership" "eksadmins" {
  name  = "${var.name}-eksadmins-group-membership"
  users = [aws_iam_user.eksadmin_user.name]
  group = aws_iam_group.eksadmins_iam_group.name
}

# -----------------------------------------------
# EKS Read-Only Role + Group + User
# -----------------------------------------------
resource "aws_iam_role" "eks_readonly_role" {
  name = "${var.name}-eks-readonly-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Sid       = ""
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
    }]
  })
  tags = { tag-key = "${var.name}-eks-readonly-role" }
}

resource "aws_iam_role_policy" "eks_readonly_role_policy" {
  name = "eks-readonly-access-policy"
  role = aws_iam_role.eks_readonly_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "iam:ListRoles", "ssm:GetParameter",
        "eks:DescribeNodegroup", "eks:ListNodegroups",
        "eks:DescribeCluster", "eks:ListClusters",
        "eks:AccessKubernetesApi", "eks:ListUpdates",
        "eks:ListFargateProfiles", "eks:ListIdentityProviderConfigs",
        "eks:ListAddons", "eks:DescribeAddonVersions"
      ]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}

resource "aws_iam_group" "eksreadonly_iam_group" {
  name = "${var.name}-eksreadonly"
  path = "/"
}

resource "aws_iam_group_policy" "eksreadonly_iam_group_assumerole_policy" {
  name  = "${var.name}-eksreadonly-group-policy"
  group = aws_iam_group.eksreadonly_iam_group.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["sts:AssumeRole"]
      Effect   = "Allow"
      Sid      = "AllowAssumeOrganizationAccountRole"
      Resource = aws_iam_role.eks_readonly_role.arn
    }]
  })
}

resource "aws_iam_user" "eksreadonly_user" {
  name          = "${var.name}-eksreadonly1"
  path          = "/"
  force_destroy = true
  tags          = var.common_tags
}

resource "aws_iam_group_membership" "eksreadonly" {
  name  = "${var.name}-eksreadonly-group-membership"
  users = [aws_iam_user.eksreadonly_user.name]
  group = aws_iam_group.eksreadonly_iam_group.name
}

# -----------------------------------------------
# EKS Developer Role + Group + User
# -----------------------------------------------
resource "aws_iam_role" "eks_developer_role" {
  name = "${var.name}-eks-developer-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Sid       = ""
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
    }]
  })
  tags = { tag-key = "${var.name}-eks-developer-role" }
}

resource "aws_iam_role_policy" "eks_developer_role_policy" {
  name = "eks-developer-access-policy"
  role = aws_iam_role.eks_developer_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "iam:ListRoles", "ssm:GetParameter",
        "eks:DescribeNodegroup", "eks:ListNodegroups",
        "eks:DescribeCluster", "eks:ListClusters",
        "eks:AccessKubernetesApi", "eks:ListUpdates",
        "eks:ListFargateProfiles", "eks:ListIdentityProviderConfigs",
        "eks:ListAddons", "eks:DescribeAddonVersions"
      ]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}

resource "aws_iam_group" "eksdeveloper_iam_group" {
  name = "${var.name}-eksdeveloper"
  path = "/"
}

resource "aws_iam_group_policy" "eksdeveloper_iam_group_assumerole_policy" {
  name  = "${var.name}-eksdeveloper-group-policy"
  group = aws_iam_group.eksdeveloper_iam_group.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["sts:AssumeRole"]
      Effect   = "Allow"
      Sid      = "AllowAssumeOrganizationAccountRole"
      Resource = aws_iam_role.eks_developer_role.arn
    }]
  })
}

resource "aws_iam_user" "eksdeveloper_user" {
  name          = "${var.name}-eksdeveloper1"
  path          = "/"
  force_destroy = true
  tags          = var.common_tags
}

resource "aws_iam_group_membership" "eksdeveloper" {
  name  = "${var.name}-eksdeveloper-group-membership"
  users = [aws_iam_user.eksdeveloper_user.name]
  group = aws_iam_group.eksdeveloper_iam_group.name
}
