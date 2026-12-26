# Packer Block
packer {
  required_plugins {
    amazon = {
      version = ">= 1.8.4"
      source  = "github.com/hashicorp/amazon" # https://github.com/hashicorp/packer-plugin-amazon
    }
  }
}

variable "ami_prefix" {
  type        = string
  description = "Prefix for the AMI name"
  default     = "amazon-linux-2023"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID for the EC2 instance in eu-south-2 region"
  default     = "subnet-0852c74a8cae8e1d8"
}

locals {
  timestamp = formatdate("YYYY-MM-DD-HHmm", timestamp())
}

# Source Block
source "amazon-ebs" "amazon_linux" {
  ami_name      = "${var.ami_prefix}-${local.timestamp}"
  instance_type = "t3.micro"
  region        = "eu-south-2"
  subnet_id     = var.subnet_id
  ssh_username  = "ec2-user"

  run_tags = {
    Name      = "packer-amazon-linux-2023"
    CreatedBy = "Packer"
    Purpose   = "AMI build"
  }

  source_ami_filter {
    filters = {
      name                = "al2023-ami-2023.*-kernel-6.18-x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
      architecture        = "x86_64"
    }
    most_recent = true
    owners      = ["amazon"]
  }
}

# Build Block
build {
  name    = "packer-amazon-linux-2023-${local.timestamp}"
  sources = ["source.amazon-ebs.amazon_linux"]

  provisioner "shell" {
    inline = [
      "sudo dnf upgrade --refresh -y",
      "sudo dnf clean all",
      "sudo rm -rf /var/cache/dnf",
    ]
  }
}