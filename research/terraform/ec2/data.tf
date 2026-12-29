# Gets the latest Amazon Linux 2023 AMI for ARM-based AWS Graviton processor
data "aws_ami" "amazon_linux_2023_minimal_arm" {

  filter {
    name   = "name"
    values = [var.ami_id]
  }

  filter {
    name   = "root-device-type"
    values = [var.ami_root_device_type]
  }

  filter {
    name   = "virtualization-type"
    values = [var.ami_virtualization_type]
  }

  filter {
    name   = "architecture"
    values = [var.ami_architecture]
  }

  most_recent = true
  owners      = ["amazon"]
}

# Gets the AWS account ID
data "aws_caller_identity" "current" {}

# Gets the current AWS region.
data "aws_region" "current" {} 