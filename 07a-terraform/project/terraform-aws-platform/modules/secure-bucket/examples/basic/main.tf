terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" { region = "us-east-1" }

data "aws_caller_identity" "current" {}

module "bucket" {
  source        = "../.."
  name          = "devops-journey-d76-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
  lifecycle_rules = {
    transition_ia_days = 30
  }
  tags = { Day = "76" }
}

output "bucket_arn" { value = module.bucket.arn }
