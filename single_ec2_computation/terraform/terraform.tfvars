# AWS provider variables
aws_region  = "eu-south-2"
aws_profile = "default"

# Common variables
environment = "dev"
managed_by  = "Terraform"
project     = "Single EC2 computational physics"

# Network variables
## VPC variables
vpc_cidr                = "10.0.0.0/16"
enable_vpc_dns_hostname = false
enable_vpc_dns_support  = true

# Public subnet variables
public_subnet_cidr                 = "10.0.0.0/24"
public_subnet_az                   = "eu-south-2a"
public_ip_assignment_public_subnet = false

# Instance variables
instance_type                           = "t4g.nano"              # ARM 64-bit AWS Graviton 2vCPU 0.5GiB Memoru
instance_ami_id                         = "ami-0b3b853b58b12ae74" # AL 2023 kernel-6.18 ARM 64-bit
ec2_public_ip                           = true
root_block_device_delete_on_termination = true
root_block_device_volume_size           = 8
root_block_device_volume_type           = "gp3"
root_block_device_encrypted             = false

# SSH Key pair variables
ssh_algorithm           = "ED25519"
key_pair_directory      = "key_pair"
private_key_permissions = "0600"
public_key_permissions  = "0644"  