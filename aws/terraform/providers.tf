terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75.0"
    }
  }

  backend "s3" {
    bucket       = "aws-physics-terraform-state"
    key          = "terraform.tfstate"
    region       = "eu-south-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "eu-south-2"
}