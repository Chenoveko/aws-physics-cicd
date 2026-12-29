#EC2 instance
resource "aws_instance" "public_instance" {
  ami                         = data.aws_ami.amazon_linux_2023_minimal_arm.id # Dynamic Amazon Linux 2023 minimal AMI
  instance_type               = var.instance_type                             # Instance type, ARM-based AWS Graviton processor
  subnet_id                   = aws_subnet.public_subnet.id                   # Places the instance in the public subnet
  vpc_security_group_ids      = [aws_security_group.instance.id]              # Attaches the instance SG
  iam_instance_profile        = aws_iam_instance_profile.ec2_results.name     # Grants the instance access to upload results to S3
  key_name                    = aws_key_pair.ec2.key_name                     # Uses the generated SSH key pair.
  associate_public_ip_address = var.ec2_public_ip                             # Assigns a public IP address.

  # EBS root block device configuration
  root_block_device {
    delete_on_termination = true  # Deletes the volume when the instance is terminated.
    volume_size           = 8     # Volume size 
    volume_type           = "gp3" # Uses a general-purpose SSD
    encrypted             = false # Encrypts the volume.
  }

  # User data script for instance initialization
  user_data = var.instance_user_data

  # Adds metadata tags to the instance
  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-instance"
  })

  # Lifecycle configuration for the instance
  lifecycle {
    create_before_destroy = true                     # Creates the replacement first
    ignore_changes        = [tags["DeploymentDate"]] # Ignores changes to the deployment date after creation
  }
}