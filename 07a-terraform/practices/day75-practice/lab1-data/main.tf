terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" { region = "us-east-1" }

# Who and where am I?
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# Availability zones that are actually usable
data "aws_availability_zones" "available" {
  state = "available"
}

# The default VPC and its subnets (existing infrastructure)
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Latest Amazon Linux 2023 AMI (Day 67: never hardcode AMI IDs)
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# IAM policy as typed HCL instead of a JSON string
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
    sid       = "ReadArtifacts"
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [
      "arn:aws:s3:::devops-journey-artifacts",
      "arn:aws:s3:::devops-journey-artifacts/*",
    ]
  }
}

output "account_id"  { value = data.aws_caller_identity.current.account_id }
output "region"      { value = data.aws_region.current.name }
output "azs"         { value = data.aws_availability_zones.available.names }
output "default_vpc" { value = data.aws_vpc.default.id }
output "subnet_ids"  { value = data.aws_subnets.default.ids }
output "ami_id"      { value = data.aws_ami.al2023.id }
output "ami_name"    { value = data.aws_ami.al2023.name }
output "policy_json" { value = data.aws_iam_policy_document.read_artifacts.json }
