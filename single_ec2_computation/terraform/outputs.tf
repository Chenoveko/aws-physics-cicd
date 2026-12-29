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

output "my_public_ip" {
  description = "Public IPv4 address of the machine running Terraform"
  value       = local.my_public_ip
}