terraform {
  backend "s3" {
    # bucket is supplied at init time: -backend-config="bucket=..."
    key            = "devops-journey/day78-staging/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
