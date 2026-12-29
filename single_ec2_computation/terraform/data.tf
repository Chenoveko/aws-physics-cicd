# Get the public IP address of the current machine
data "http" "my_public_ip" {
  url = "https://checkip.amazonaws.com"
}

# Gets the AWS account ID
data "aws_caller_identity" "current" {}

# Gets the current AWS region.
data "aws_region" "current" {} 