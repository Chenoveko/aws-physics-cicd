# S3 bucket outputs
output "results_bucket_name" {
  description = "Name of the S3 bucket for source code and calculation results"
  value       = aws_s3_bucket.storage.bucket
}

# EC2 instance outputs
output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.public_instance.id
}

output "public_instance_ip" {
  description = "Public IPv4 address of the calculation instance"
  value       = aws_instance.public_instance.public_ip
}

output "private_instance_ip" {
  description = "Private IPv4 address of the calculation instance"
  value       = aws_instance.public_instance.private_ip
}

output "ami_id" {
  description = "AMI used by the instance"
  value       = aws_instance.public_instance.ami
}

output "instance_type" {
  description = "Instance type of the EC2 instance"
  value       = aws_instance.public_instance.instance_type
}

output "instance_availability_zone" {
  description = "Availability zone of the EC2 instance"
  value       = aws_instance.public_instance.availability_zone
}

# VPC outputs
output "vpc_id" {
  description = "VPC ID of the EC2 instance"
  value       = aws_vpc.vpc.id
}
