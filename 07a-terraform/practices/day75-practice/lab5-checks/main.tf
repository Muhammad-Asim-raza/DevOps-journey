terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" { region = "us-east-1" }

variable "expected_account_id" {
  type        = string
  description = "Account this configuration must run in"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# Postcondition on a data source: the AMI we found must be what we need
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  lifecycle {
    postcondition {
      condition     = self.architecture == "x86_64"
      error_message = "AMI architecture must be x86_64 to match the instance type."
    }
  }
}

# Precondition: the guard from Day 74, now on a real resource
resource "terraform_data" "guard" {
  lifecycle {
    precondition {
      condition     = data.aws_caller_identity.current.account_id == var.expected_account_id
      error_message = "Wrong AWS account. Expected ${var.expected_account_id}, running in ${data.aws_caller_identity.current.account_id}."
    }
    precondition {
      condition     = startswith(var.instance_type, "t3.")
      error_message = "Only t3 instance types are approved for this environment."
    }
  }
}

# Check block: ongoing assertion, warns but does not block
check "region_is_us_east_1" {
  assert {
    condition     = data.aws_region.current.name == "us-east-1"
    error_message = "This stack is designed for us-east-1."
  }
}
