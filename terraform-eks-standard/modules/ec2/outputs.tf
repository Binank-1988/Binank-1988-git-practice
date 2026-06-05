# Module: EC2 Bastion Host - Outputs

output "bastion_instance_id" {
  description = "ID of the Bastion Host EC2 instance"
  value       = module.ec2_public.id
}

output "bastion_public_ip" {
  description = "Elastic IP associated to the Bastion Host"
  value       = aws_eip.bastion_eip.public_ip
}

output "bastion_security_group_id" {
  description = "Security Group ID of the Bastion Host"
  value       = module.public_bastion_sg.security_group_id
}
