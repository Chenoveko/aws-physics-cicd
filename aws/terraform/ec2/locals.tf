resource "random_id" "bucket_suffix" {
  # Generates a random suffix for the S3 bucket name to ensure global uniqueness
  byte_length = 4
}

locals {
  name_prefix  = "physics-${var.environment}"
  current_date = formatdate("YYYY-MM-DD", timestamp())

  # Constructs the S3 bucket globally unique name for storing calculation results
  results_bucket_name = lower(
    "${local.name_prefix}-${random_id.bucket_suffix.hex}-storage"
  )

  # Common tags applied to all resources
  common_tags = {
    Environment    = var.environment
    ManagedBy      = var.managed_by
    Project        = var.project
    IAMUserName    = data.aws_caller_identity.current.user_id
    DeploymentDate = local.current_date
  }
}