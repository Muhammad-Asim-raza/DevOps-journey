provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project   = "devops-journey"
      ManagedBy = "Terraform"
      Day       = "71"
    }
  }
}

# Data source: read-only lookup (Day 56 style "who am I")
data "aws_caller_identity" "current" {}

# S3 names are global; a random suffix avoids collisions
resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "demo" {
  bucket        = "devops-journey-tf-${data.aws_caller_identity.current.account_id}-${random_id.suffix.hex}"
  force_destroy = true   # lab only: lets destroy delete a non-empty bucket
}

resource "aws_s3_bucket_versioning" "demo" {
  bucket = aws_s3_bucket.demo.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "demo" {
  bucket = aws_s3_bucket.demo.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "demo" {
  bucket                  = aws_s3_bucket.demo.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "bucket_name" {
  value = aws_s3_bucket.demo.bucket
}
