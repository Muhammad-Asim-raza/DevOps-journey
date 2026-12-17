terraform {
  backend "s3" {
    bucket         = "tfstate-253918335624-us-east-1"
    key            = "devops-journey/production/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
