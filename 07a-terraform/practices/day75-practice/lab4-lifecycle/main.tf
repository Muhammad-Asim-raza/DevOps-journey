terraform {
  required_version = ">= 1.7.0"      # removed blocks need 1.7+
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = "us-east-1"
  default_tags { tags = { Project = "devops-journey", ManagedBy = "Terraform", Day = "75" } }
}

variable "app_version" {
  type    = string
  default = "1.0.0"
}

variable "sg_description" {
  type    = string
  default = "web tier v1"
}

data "aws_vpc" "default" { default = true }

# ---------- 1. create_before_destroy ----------
# A security group's name must be unique. Using name_prefix lets a
# replacement coexist briefly with the old one, so nothing referencing
# the group is left without one.
resource "aws_security_group" "web" {
  name_prefix = "devops-journey-web-"
  description = var.sg_description        # changing this FORCES replacement
  vpc_id      = data.aws_vpc.default.id

  lifecycle {
    create_before_destroy = true
  }
}

# Rules as separate resources (the modern, replacement-friendly way)
resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.web.id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

# ---------- 2. prevent_destroy ----------
resource "aws_s3_bucket" "critical" {
  bucket_prefix = "devops-journey-critical-"

  lifecycle {
    prevent_destroy = true     # plan errors if anything would delete this
  }
}

# ---------- 3. ignore_changes ----------
# Someone (or an autoscaler, or a CI job) edits this tag outside
# Terraform. We tell Terraform to stop fighting it.
resource "aws_s3_bucket" "managed_elsewhere" {
  bucket_prefix = "devops-journey-ignore-"
  force_destroy = true

  tags = { Owner = "initial-owner" }

  lifecycle {
    ignore_changes = [tags["Owner"]]
  }
}

# ---------- 4. replace_triggered_by ----------
resource "terraform_data" "app_config" {
  input = var.app_version
}

resource "terraform_data" "worker" {
  input = "worker for app"

  lifecycle {
    replace_triggered_by = [terraform_data.app_config]
  }

  provisioner "local-exec" {
    command = "echo 'worker rebuilt at app version ${var.app_version}' >> worker.log"
  }
}

output "sg_id"          { value = aws_security_group.web.id }
output "critical_bucket" { value = aws_s3_bucket.critical.bucket }
