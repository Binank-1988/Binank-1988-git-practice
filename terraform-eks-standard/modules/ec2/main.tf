# Module: EC2 Bastion Host - Main

# Get latest AMI ID for Amazon Linux2 OS
data "aws_ami" "amzlinux2" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-gp2"]
  }
  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# Security Group for Public Bastion Host
module "public_bastion_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.1.0"

  name        = "${var.name}-public-bastion-sg"
  description = "Security Group with SSH port open for everybody (IPv4 CIDR), egress ports are all world open"
  vpc_id      = var.vpc_id

  ingress_rules       = ["ssh-tcp"]
  ingress_cidr_blocks = ["0.0.0.0/0"]
  egress_rules        = ["all-all"]
  tags                = var.common_tags
}

# EC2 Bastion Host
module "ec2_public" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.0.2"

  name                   = "${var.name}-BastionHost"
  ami                    = data.aws_ami.amzlinux2.id
  instance_type          = var.instance_type
  key_name               = var.instance_keypair
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [module.public_bastion_sg.security_group_id]
  tags                   = var.common_tags
}

# Elastic IP for Bastion Host
resource "aws_eip" "bastion_eip" {
  depends_on = [module.ec2_public]
  instance   = module.ec2_public.id
  domain     = "vpc"
  tags       = var.common_tags
}

# Copy SSH key to Bastion Host
resource "null_resource" "copy_ec2_keys" {
  depends_on = [module.ec2_public]

  connection {
    type        = "ssh"
    host        = aws_eip.bastion_eip.public_ip
    user        = "ec2-user"
    password    = ""
    private_key = file("private-key/eks-terraform-key.pem")
  }

  provisioner "file" {
    source      = "private-key/eks-terraform-key.pem"
    destination = "/tmp/eks-terraform-key.pem"
  }

  provisioner "remote-exec" {
    inline = ["sudo chmod 400 /tmp/eks-terraform-key.pem"]
  }

  provisioner "local-exec" {
    command     = "echo VPC created on `date` and VPC ID: ${var.vpc_id} >> creation-time-vpc-id.txt"
    working_dir = "local-exec-output-files/"
  }
}
