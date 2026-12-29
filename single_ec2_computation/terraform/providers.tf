terraform {
  required_version = ">= 1.10.0"
  required_providers {
    # Used to work with AWS resources
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    # Used to work with randomness
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
    # Used to work with TLS keys and certificates
    tls = {
      source  = "hashicorp/tls"
      version = "4.4.2"
    }
    # Used to manage local resources
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
    # Used to work with archive files
    archive = {
      source  = "hashicorp/archive"
      version = "2.8.1"
    }
    # Used to interact with generic HTTP servers
    http = {
      source  = "hashicorp/http"
      version = "3.6.3"
    }
  }

  backend "s3" {
    bucket       = "aws-physics-terraform-state"
    key          = "single_ec2_computation/terraform.tfstate"
    region       = "eu-south-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}