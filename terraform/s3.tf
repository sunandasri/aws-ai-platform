# Random suffix to ensure global bucket name uniqueness
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# 1. Private Document Storage Bucket
resource "aws_s3_bucket" "docs_bucket" {
  bucket        = "p4-enterprise-docs-${random_id.bucket_suffix.hex}"
  force_destroy = true # Allows clean 'terraform destroy' during dev
}

# 2. Block 100% of Public Access (Mandatory Security Practice)
resource "aws_s3_bucket_public_access_block" "docs_block" {
  bucket = aws_s3_bucket.docs_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 3. Server-Side Encryption (AES256)
resource "aws_s3_bucket_server_side_encryption_configuration" "docs_encryption" {
  bucket = aws_s3_bucket.docs_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4. Lifecycle Rule (Transition older files to cost-effective storage)
resource "aws_s3_bucket_lifecycle_configuration" "docs_lifecycle" {
  bucket = aws_s3_bucket.docs_bucket.id

  rule {
    id     = "archive-old-documents"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA" # Infrequent Access
    }
  }
}
