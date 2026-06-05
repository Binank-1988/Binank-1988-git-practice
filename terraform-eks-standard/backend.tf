# Backend Configuration - S3 for Remote State Storage
terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.33.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.0.1"
    }
  }

  backend "s3" {
    bucket         = "terraform-on-aws-20260221"
    key            = "dev/eks-cluster/terraform.tfstate"
    region         = "us-east-1"
#    dynamodb_table = "dev-ekscluster20260221"
  }
}
