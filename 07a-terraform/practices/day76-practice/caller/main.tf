terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = "us-east-1"
  default_tags { tags = { Project = "devops-journey", ManagedBy = "Terraform", Day = "76" } }
}

data "aws_caller_identity" "current" {}

locals {
  prefix = "devops-journey-d76-${data.aws_caller_identity.current.account_id}"
  buckets = {
    artifacts = { ia_days = 30 }
    logs      = { ia_days = 14 }
    backups   = { ia_days = null }
  }
}

# one module call, three instances via for_each
module "bucket" {
  source   = "../modules/secure-bucket"
  for_each = local.buckets

  name          = "${local.prefix}-${each.key}"
  force_destroy = true
  lifecycle_rules = {
    transition_ia_days = each.value.ia_days
  }
}

output "bucket_arns" {
  value = { for k, m in module.bucket : k => m.arn }
}
