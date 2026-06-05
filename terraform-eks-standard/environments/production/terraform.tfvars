# Environment: Production - Variable Values

aws_region       = "us-east-1"
environment      = "prod"
business_divsion = "SAP"
cluster_name     = "eksdemo"

# VPC
vpc_name                               = "myvpc"
vpc_cidr_block                         = "10.2.0.0/16"
vpc_public_subnets                     = ["10.2.101.0/24", "10.2.102.0/24"]
vpc_private_subnets                    = ["10.2.1.0/24", "10.2.2.0/24"]
vpc_database_subnets                   = ["10.2.151.0/24", "10.2.152.0/24"]
vpc_create_database_subnet_group       = true
vpc_create_database_subnet_route_table = true
vpc_enable_nat_gateway                 = true
vpc_single_nat_gateway                 = false  # Multiple NAT gateways for HA in production

# EC2 Bastion
instance_type    = "t3.small"
instance_keypair = "eks-terraform-key"

# EKS
cluster_endpoint_private_access      = true   # Private access in production
cluster_endpoint_public_access       = false
cluster_endpoint_public_access_cidrs = []
