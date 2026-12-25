terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = { Project = "devops-journey", Environment = "staging", ManagedBy = "Terraform", Day = "77" }
  }
}

data "aws_caller_identity" "current" {}

locals {
  name = "devops-journey-staging"
}

module "network" {
  source     = "../../modules/network"
  name       = local.name
  cidr       = "10.20.0.0/16"
  az_count   = 2
  enable_nat = false          # flip to true only when you need private egress
}

module "artifacts" {
  source        = "../../modules/secure-bucket"
  name          = "${local.name}-artifacts-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
  lifecycle_rules = { transition_ia_days = 30 }
}

# Inline glue resource using outputs from the network module
resource "aws_security_group" "app" {
  name_prefix = "${local.name}-app-"
  description = "App tier"
  vpc_id      = module.network.vpc_id      # <-- wiring: output -> input
  lifecycle { create_before_destroy = true }
}

resource "aws_vpc_security_group_ingress_rule" "app_https" {
  security_group_id = aws_security_group.app.id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = module.network.vpc_cidr   # only from inside the VPC
}

# Least-privilege role for the app to read the bucket (Days 54, 68)
data "aws_iam_policy_document" "assume_ec2" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "read_artifacts" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${module.artifacts.arn}/*"]      # <-- wiring: bucket arn
  }
  statement {
    actions   = ["s3:ListBucket"]
    resources = [module.artifacts.arn]
  }
}

resource "aws_iam_role" "app" {
  name_prefix        = "${local.name}-app-"
  assume_role_policy = data.aws_iam_policy_document.assume_ec2.json
}

resource "aws_iam_role_policy" "read_artifacts" {
  name   = "read-artifacts"
  role   = aws_iam_role.app.id
  policy = data.aws_iam_policy_document.read_artifacts.json
}

output "vpc_id"             { value = module.network.vpc_id }
output "private_subnet_ids" { value = module.network.private_subnet_ids }
output "artifacts_bucket"   { value = module.artifacts.id }
output "app_sg_id"          { value = aws_security_group.app.id }
output "app_role_name"      { value = aws_iam_role.app.name }
