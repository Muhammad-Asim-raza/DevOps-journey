terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = "us-east-1"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  access_key                  = "mock"
  secret_key                  = "mock"
  default_tags {
    tags = { Project = "devops-journey", ManagedBy = "Terraform" }
  }
}

resource "aws_s3_bucket" "demo" {
  bucket = "devops-journey-d79-policy-demo"
  tags   = { Environment = "staging" }
}

resource "aws_security_group" "web" {
  name        = "d79-web"
  description = "web"
  tags        = { Environment = "staging" }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }
}
