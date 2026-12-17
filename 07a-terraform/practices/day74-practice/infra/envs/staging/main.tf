provider "aws" {
  region = "us-east-1"
  default_tags { tags = { Project = "devops-journey", Environment = "staging", ManagedBy = "Terraform" } }
}

module "storage" {
  source         = "../../modules/storage"
  app_name       = "devops-journey"
  environment    = "staging"
  bucket_names   = ["artifacts", "logs"]
  retention_days = 14
}

output "buckets" { value = module.storage.bucket_names }
