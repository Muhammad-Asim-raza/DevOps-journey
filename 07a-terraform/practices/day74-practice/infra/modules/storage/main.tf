terraform {
  required_providers {
    aws    = { source = "hashicorp/aws",    version = "~> 5.0" }
    random = { source = "hashicorp/random", version = "~> 3.6" }
  }
}

data "aws_caller_identity" "current" {}
resource "random_id" "suffix" { byte_length = 3 }

locals {
  prefix  = "${var.app_name}-${var.environment}"
  is_prod = var.environment == "production"
}

resource "aws_s3_bucket" "this" {
  for_each      = toset(var.bucket_names)
  bucket        = "${local.prefix}-${each.key}-${data.aws_caller_identity.current.account_id}-${random_id.suffix.hex}"
  force_destroy = !local.is_prod
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = aws_s3_bucket.this
  bucket   = each.value.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_public_access_block" "this" {
  for_each                = aws_s3_bucket.this
  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/${var.app_name}/${var.environment}"
  retention_in_days = var.retention_days
}
