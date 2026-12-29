# Generates the SSH key pair ED25519 key for EC2 instances
resource "tls_private_key" "ec2" {
  algorithm = var.ssh_algorithm
}

# Saves the private key in the local key_pair folder
resource "local_sensitive_file" "ec2_private_key" {
  filename        = "${path.module}/${var.key_pair_directory}/${local.name_prefix}-ec2.pem" # Private key file path
  content         = tls_private_key.ec2.private_key_openssh                                 # Writes the generated private key.
  file_permission = var.private_key_permissions                                             # File permission for the private key file
}

# Saves the public key in the local key_pair folder
resource "local_file" "ec2_public_key" {
  filename        = "${path.module}/${var.key_pair_directory}/${local.name_prefix}-ec2.pub" # Public key file path
  content         = tls_private_key.ec2.public_key_openssh                                  # Writes the generated public key.
  file_permission = var.public_key_permissions                                              # File permission for the public key file
}

# Registers the public key with EC2
resource "aws_key_pair" "ec2" {
  key_name   = "${local.name_prefix}-ec2"             # Sets the AWS key pair name.
  public_key = tls_private_key.ec2.public_key_openssh # Provides EC2 with the public key

  # Adds metadata tags to the key pair
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-ec2-key"
  })
}