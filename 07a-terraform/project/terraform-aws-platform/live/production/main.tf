terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      Project     = "devops-journey"
      Environment = "production"
      ManagedBy   = "Terraform"
      Owner       = "asim-raza"
    }
  }
}

data "aws_caller_identity" "current" {}

variable "expected_account_id" {
  description = "Safety guard: the account this environment must run in"
  type        = string
}

variable "container_image" {
  type    = string
  default = "public.ecr.aws/nginx/nginx:stable"
}

variable "container_port" {
  type    = number
  default = 80
}

variable "health_check_path" {
  type    = string
  default = "/"
}

locals {
  name = "devops-journey-production"
}

# Wrong-account guard (Day 74/75)
resource "terraform_data" "account_guard" {
  lifecycle {
    precondition {
      condition     = data.aws_caller_identity.current.account_id == var.expected_account_id
      error_message = "Wrong AWS account for production."
    }
  }
}

module "network" {
  source     = "../../modules/network"
  name       = local.name
  cidr       = "10.50.0.0/16"
  az_count   = 2
  enable_nat = true      # needed for image pulls from private subnets (see note)

  depends_on = [terraform_data.account_guard]
}

module "artifacts" {
  source          = "../../modules/secure-bucket"
  name            = "${local.name}-artifacts-${data.aws_caller_identity.current.account_id}"
  force_destroy   = false
  lifecycle_rules = { transition_ia_days = 30 }
}

module "app" {
  source              = "../../modules/app-service"
  name                = local.name
  vpc_id              = module.network.vpc_id
  public_subnet_ids   = module.network.public_subnet_ids
  private_subnet_ids  = module.network.private_subnet_ids
  container_image     = var.container_image
  container_port      = var.container_port
  health_check_path   = var.health_check_path
  desired_count       = 2
  log_retention_days  = 90
  artifact_bucket_arn = module.artifacts.arn

  depends_on = [module.network]
}

output "url" {
  value = "http://${module.app.alb_dns_name}"
}

output "cluster" {
  value = module.app.cluster_name
}

output "artifacts_bucket" {
  value = module.artifacts.id
}
