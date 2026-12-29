# AWS provider variables
aws_region  = "eu-south-2"
aws_profile = "default"

# Common variables
environment = "dev"
managed_by  = "Terraform"
project     = "Cloud computational physics"

# Network variables
## VPC variables
vpc_cidr                = "10.0.0.0/16"
enable_vpc_dns_hostname = false
enable_vpc_dns_support  = true

# Public subnet variables
public_subnet_cidr                 = "10.0.0.0/24"
public_subnet_az                   = "eu-south-2a"
public_ip_assignment_public_subnet = false

# Private subnet variables
private_subnet_cidr = "10.0.1.0/24"
private_subnet_az   = "eu-south-2b"

public_ip_assignment_private_subnet = false

# Instance variables
instance_type                           = "t4g.nano"
ec2_public_ip                           = true
root_block_device_delete_on_termination = true
root_block_device_volume_size           = 8
root_block_device_volume_type           = "gp3"
root_block_device_encrypted             = false
instance_user_data                      = <<-EOF
  #!/bin/bash
  dnf update -y
  dnf install -y nginx
  systemctl enable nginx
  systemctl start nginx
EOF

# AMI variables
ami_id                  = "al2023-ami-minimal-2023.*-kernel-6.18-arm64"
ami_root_device_type    = "ebs"
ami_architecture        = "arm64"
ami_virtualization_type = "hvm"
ami_most_recent         = true
ami_owner               = "amazon"

# SSH Key pair variables
ssh_algorithm           = "ED25519"
key_pair_directory      = "key_pair"
private_key_permissions = "0600"
public_key_permissions  = "0644"  