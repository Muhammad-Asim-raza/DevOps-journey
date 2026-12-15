terraform {
  backend "s3" {
    bucket         = "tfstate-ACCOUNT_ID-us-east-1"   # paste your bucket name
    key            = "devops-journey/staging/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
