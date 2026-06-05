# Environment: Development - Variables
# All variables with dev-specific defaults

variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "environment" {
  type    = string
  default = "dev"
}
variable "business_divsion" {
  type    = string
  default = "SAP"
}
variable "cluster_name" {
  type    = string
  default = "eksdemo"
}
variable "cluster_version" {
  type    = string
  default = null
}
variable "vpc_name" {
  type    = string
  default = "myvpc"
}
variable "vpc_cidr_block" {
  type    = string
  default = "10.0.0.0/16"
}
variable "vpc_public_subnets" {
  type    = list(string)
  default = ["10.0.101.0/24", "10.0.102.0/24"]
}
variable "vpc_private_subnets" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}
variable "vpc_database_subnets" {
  type    = list(string)
  default = ["10.0.151.0/24", "10.0.152.0/24"]
}
variable "vpc_create_database_subnet_group" {
  type    = bool
  default = true
}
variable "vpc_create_database_subnet_route_table" {
  type    = bool
  default = true
}
variable "vpc_enable_nat_gateway" {
  type    = bool
  default = true
}
variable "vpc_single_nat_gateway" {
  type    = bool
  default = true  # Single NAT to save costs in dev
}
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "instance_keypair" {
  type    = string
  default = "eks-terraform-key"
}
variable "cluster_service_ipv4_cidr" {
  type    = string
  default = null
}
variable "cluster_endpoint_private_access" {
  type    = bool
  default = false
}
variable "cluster_endpoint_public_access" {
  type    = bool
  default = true
}
variable "cluster_endpoint_public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}
variable "eks_oidc_root_ca_thumbprint" {
  type    = string
  default = "9e99a48a9960b14926bb7f3b02e22da2b0ab7280"
}
