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
  default     = "parallel-cluster-client"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID for the EC2 instance in eu-south-2 region"
  default     = "subnet-0852c74a8cae8e1d8"
}

# Source Block
source "amazon-ebs" "amazon_linux" {
  ami_name      = "${var.ami_prefix}"
  instance_type = "t3.micro"
  region        = "eu-south-2"
  subnet_id     = var.subnet_id
  ssh_username  = "ec2-user"

  run_tags = {
    Name      = "packer-${var.ami_prefix}"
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
  name    = "packer-${var.ami_prefix}"         # Sets the name of this Packer build.
  sources = ["source.amazon-ebs.amazon_linux"] # Uses the Amazon Linux EBS source defined above.

  provisioner "shell" {
    inline = [
      "sudo dnf upgrade --refresh -y", # Updates installed system packages and refreshes repository metadata.
      "sudo dnf install -y python3",   # Ensures Python 3 is installed.
      "sudo dnf clean all",            # Removes cached package-manager data.
      "sudo rm -rf /var/cache/dnf",    # Deletes any remaining DNF cache files.

      "python3 -m venv /home/ec2-user/parallelcluster-venv",                                         # Creates an isolated Python environment for AWS ParallelCluster.
      "/home/ec2-user/parallelcluster-venv/bin/python -m pip install --upgrade pip",                 # Upgrades pip inside the virtual environment.
      "/home/ec2-user/parallelcluster-venv/bin/python -m pip install 'aws-parallelcluster==3.16.4'", # Installs AWS ParallelCluster CLI version 3.16.4 in the environment.

      "echo 'export PATH=/home/ec2-user/parallelcluster-venv/bin:$PATH' | sudo tee /etc/profile.d/parallelcluster.sh", # Adds the virtual environment's CLI to the PATH for login sessions.
      "sudo chmod 644 /etc/profile.d/parallelcluster.sh",                                                              # Makes the PATH configuration readable by all users.

      "/home/ec2-user/parallelcluster-venv/bin/pcluster version", # Verifies the installed AWS ParallelCluster CLI version.
    ]
  }
}