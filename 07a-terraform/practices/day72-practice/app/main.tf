provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = local.common_tags
  }
}

data "aws_caller_identity" "current" {}

resource "random_id" "suffix" {
  byte_length = 3
}

locals {
  name_prefix = "${var.app_name}-${var.environment}"
  is_prod     = var.environment == "production"

  common_tags = merge(
    {
      Project     = var.app_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.extra_tags
  )

  # production keeps versions longer
  noncurrent_days = local.is_prod ? 90 : 14
}

# for_each over a set: one bucket per purpose, stable addresses
resource "aws_s3_bucket" "this" {
  for_each      = toset(var.bucket_names)
  bucket        = "${local.name_prefix}-${each.key}-${data.aws_caller_identity.current.account_id}-${random_id.suffix.hex}"
  force_destroy = !local.is_prod   # lab convenience, never in prod
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = aws_s3_bucket.this
  bucket   = each.value.id
  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  for_each                = aws_s3_bucket.this
  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  for_each = aws_s3_bucket.this
  bucket   = each.value.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  for_each   = aws_s3_bucket.this
  bucket     = each.value.id
  depends_on = [aws_s3_bucket_versioning.this]

  rule {
    id     = "expire-old-versions"
    status = "Enabled"
    filter {}
    noncurrent_version_expiration {
      noncurrent_days = local.noncurrent_days
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/${var.app_name}/${var.environment}"
  retention_in_days = var.log_retention_days   # Day 64 lesson: always set retention
}
