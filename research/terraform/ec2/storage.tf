# S3 for storing source code and calculation results
resource "aws_s3_bucket" "storage" {
  bucket        = local.results_bucket_name # Global unique S3 name
  force_destroy = false                     # Prevents Terraform from deleting a non-empty S3

  # Adds metadata tags to the S3
  tags = merge(local.common_tags, {
    Name = local.results_bucket_name
  })
}

# Blocks public access to the S3
resource "aws_s3_bucket_public_access_block" "results" {
  bucket                  = aws_s3_bucket.storage.id
  block_public_acls       = true # Blocks public ACLs.
  block_public_policy     = true # Blocks public bucket policies.
  ignore_public_acls      = true # Ignores any public ACLs.
  restrict_public_buckets = true # Restricts buckets with public policies.
}

# Configures default encryption to S3
resource "aws_s3_bucket_server_side_encryption_configuration" "results" {
  bucket = aws_s3_bucket.storage.id

  # Encryption rule
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Packages the Rust project without build artifacts.
data "archive_file" "rust_source" {
  type             = "zip"
  source_dir       = "${path.module}\\..\\..\\..\\rust"
  output_path      = "${path.module}\\rust-source.zip"
  output_file_mode = "0644"
  excludes         = ["target", "target/**", ".git", ".git/**"]
}

# Uploads the Rust source archive separately from calculation results.
resource "aws_s3_object" "rust_source" {
  bucket       = aws_s3_bucket.storage.id
  key          = "source/rust-source.zip"
  source       = data.archive_file.rust_source.output_path
  source_hash  = data.archive_file.rust_source.output_base64sha256
  content_type = "application/zip"
}

# IAM role for EC2 to access S3 results bucket
resource "aws_iam_role" "ec2_results" {
  name = "${local.name_prefix}-ec2-results" # Policy name

  # Role trust policy for EC2 instances
  assume_role_policy = jsonencode({
    Version = "2012-10-17"            # Sets the IAM policy language version.
    Statement = [{                    # Adds the role trust rule.
      Effect = "Allow"                # Allows the stated role assumption.
      Action = "sts:AssumeRole"       # Permits assuming this IAM role.
      Principal = {                   # Identifies the trusted AWS service.
        Service = "ec2.amazonaws.com" # Allows EC2 instances to assume the role.
      }
    }]
  })

  # Adds metadata tags to the IAM role
  tags = local.common_tags
}

# IAM policy for EC2 role to upload results and download source code
resource "aws_iam_role_policy" "upload_results" {
  name = "${local.name_prefix}-upload-results" # Policy name
  role = aws_iam_role.ec2_results.id           # Attaches the policy to the EC2 role

  # Permissions for results uploads and source downloads
  policy = jsonencode({
    Version = "2012-10-17"              # Sets the IAM policy language version.
    Statement = [                       # Lists the allowed S3 operations.
      {                                 # Grants upload operations for results objects.
        Effect = "Allow"                # Allows the listed actions.
        Action = [                      # Specifies object upload actions.
          "s3:PutObject",               # Uploads objects.
          "s3:AbortMultipartUpload",    # Cancels incomplete multipart uploads.
          "s3:ListMultipartUploadParts" # Lists parts of multipart uploads.
        ]
        Resource = "${aws_s3_bucket.storage.arn}/results/*" # Limits access to objects under results/.
      },
      {                                            # Grants permission needed for multipart uploads.
        Effect   = "Allow"                         # Allows the listed action.
        Action   = "s3:ListBucketMultipartUploads" # Lists in-progress multipart uploads.
        Resource = aws_s3_bucket.storage.arn       # Applies to this bucket.
      },
      { # Allows downloading the Rust source archive.
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = aws_s3_object.rust_source.arn
      }
    ]
  })
}

# Instance profile for EC2 to assume the results upload role
resource "aws_iam_instance_profile" "ec2_results" {
  name = "${local.name_prefix}-ec2-results" # Instance profile name
  role = aws_iam_role.ec2_results.name      # Adds the S3 upload role to the profile
}
