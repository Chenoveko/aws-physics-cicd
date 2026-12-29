#EC2 instance
resource "aws_instance" "public_instance" {
  ami                         = var.instance_ami_id                       # AMI ID for the EC2 instance
  instance_type               = var.instance_type                         # Instance type for the EC2 instance
  subnet_id                   = aws_subnet.public_subnet.id               # Places the instance in the public subnet
  vpc_security_group_ids      = [aws_security_group.instance.id]          # Attaches the instance SG
  iam_instance_profile        = aws_iam_instance_profile.ec2_results.name # Grants the instance access to upload results to S3
  key_name                    = aws_key_pair.ec2.key_name                 # Uses the generated SSH key pair.
  associate_public_ip_address = var.ec2_public_ip                         # Assigns a public IP address.

  # EBS root block device configuration
  root_block_device {
    delete_on_termination = var.root_block_device_delete_on_termination # Deletes the volume when the instance is terminated.
    volume_size           = var.root_block_device_volume_size           # EBS volume size 
    volume_type           = var.root_block_device_volume_type           # EBS volume type
    encrypted             = var.root_block_device_encrypted             # Encrypts the volume
  }

  # Adds metadata tags to the instance
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-instance"
  })
}