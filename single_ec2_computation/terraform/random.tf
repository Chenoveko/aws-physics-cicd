# Generates a random suffix for the S3 bucket name to ensure global uniqueness
resource "random_id" "bucket_suffix" {
  byte_length = 4
}