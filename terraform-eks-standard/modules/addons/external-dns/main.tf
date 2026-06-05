# Module: External DNS - Main

# Resource: External DNS IAM Policy
resource "aws_iam_policy" "externaldns_iam_policy" {
  name        = "${var.name}-AllowExternalDNSUpdates"
  path        = "/"
  description = "External DNS IAM Policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["route53:ChangeResourceRecordSets"]
        Resource = ["arn:aws:route53:::hostedzone/*"]
      },
      {
        Effect   = "Allow"
        Action   = ["route53:ListHostedZones", "route53:ListResourceRecordSets"]
        Resource = ["*"]
      }
    ]
  })
}

# Resource: External DNS IAM Role
resource "aws_iam_role" "externaldns_iam_role" {
  name = "${var.name}-externaldns-iam-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRoleWithWebIdentity"
      Effect = "Allow"
      Sid    = ""
      Principal = {
        Federated = var.oidc_provider_arn
      }
      Condition = {
        StringEquals = {
          "${var.oidc_provider}:aud" = "sts.amazonaws.com"
          "${var.oidc_provider}:sub" = "system:serviceaccount:default:external-dns"
        }
      }
    }]
  })
  tags = { tag-key = "AllowExternalDNSUpdates" }
}

# Associate External DNS IAM Policy to IAM Role
resource "aws_iam_role_policy_attachment" "externaldns_iam_role_policy_attach" {
  policy_arn = aws_iam_policy.externaldns_iam_policy.arn
  role       = aws_iam_role.externaldns_iam_role.name
}

# Resource: Helm Release - External DNS
resource "helm_release" "external_dns" {
  depends_on = [aws_iam_role.externaldns_iam_role]
  name       = "external-dns"
  repository = "https://kubernetes-sigs.github.io/external-dns/"
  chart      = "external-dns"
  namespace  = "default"

  set = [
  {
    name  = "image.repository"
    value = "registry.k8s.io/external-dns/external-dns"
  },
  {
    name  = "serviceAccount.create"
    value = "true"
  },
  {
    name  = "serviceAccount.name"
    value = "external-dns"
  },
  {
    name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = aws_iam_role.externaldns_iam_role.arn
  },
  {
    name  = "provider"
    value = "aws"
  },
  {
    name  = "policy"
    value = "sync"
  }
  ]
}
