# AWS provider variables
variable "aws_region" {
  description = "AWS region for the deployment"
  type        = string
}

variable "aws_profile" {
  description = "AWS profile for the deployment"
  type        = string
}

# Common variables
variable "project" {
  description = "Project name for the deployment"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "managed_by" {
  description = "Managed by for the deployment (e.g., Terraform, CloudFormation)"
  type        = string
}

# Network variables
## VPC variables
variable "vpc_cidr" {
  description = "VPC CIDR block for the EC2 instance"
  type        = string
}

variable "enable_vpc_dns_hostname" {
  description = "Whether to enable the VPC DNS hostname for the EC2 instance"
  type        = bool
}

variable "enable_vpc_dns_support" {
  description = "Whether to enable the VPC DNS support for the EC2 instance"
  type        = bool
}

## Public subnet variables
variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet of the EC2 instance"
  type        = string
}

variable "public_subnet_az" {
  description = "Availability zone for the public subnet of the EC2 instance"
  type        = string
}

variable "public_ip_assignment_public_subnet" {
  description = "Whether to assign a public IP address to the public subnet of the EC2 instance"
  type        = bool
}


## Private subnet variables
variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet of the EC2 instance"
  type        = string
}

variable "private_subnet_az" {
  description = "Availability zone for the private subnet of the EC2 instance"
  type        = string
}

variable "public_ip_assignment_private_subnet" {
  description = "Whether to assign a public IP address to the private subnet of the EC2 instance"
  type        = bool
}

# Instance variables
variable "ec2_public_ip" {
  description = "Whether to assign a public IP address to the EC2 instance"
  type        = bool
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "instance_user_data" {
  description = "Startup script for the EC2 instance"
  type        = string
}

variable "root_block_device_delete_on_termination" {
  description = "Whether to delete the root block device on instance termination"
  type        = bool
}

variable "root_block_device_volume_size" {
  description = "Volume size for the root block device of the EC2 instance in GiB"
  type        = number
}

variable "root_block_device_volume_type" {
  description = "Volume type for the root block device of the EC2 instance"
  type        = string
}

variable "root_block_device_encrypted" {
  description = "Whether to encrypt the root block device of the EC2 instance"
  type        = bool
}

# AMI variables
variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "ami_root_device_type" {
  description = "Root device type for the EC2 instance"
  type        = string
}

variable "ami_architecture" {
  description = "Architecture for the EC2 instance"
  type        = string
}

variable "ami_virtualization_type" {
  description = "Virtualization type for the EC2 instance"
  type        = string
}

variable "ami_most_recent" {
  description = "Whether to use the most recent AMI"
  type        = bool
}

variable "ami_owner" {
  description = "Owner of the AMI"
  type        = string
}

# SSH key pair variables
variable "ssh_algorithm" {
  description = "SSH key algorithm"
  type        = string
}

variable "key_pair_directory" {
  description = "SSH key pair directory name"
  type        = string
}

variable "private_key_permissions" {
  description = "File permission for the SSH private key file"
  type        = string
}

variable "public_key_permissions" {
  description = "File permission for the SSH public key file"
  type        = string
}