variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "staging"

  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "environment must be development, staging, or production."
  }
}

variable "app_name" {
  type    = string
  default = "devops-journey"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.app_name))
    error_message = "app_name must be 3-20 chars: lowercase letters, digits, hyphens."
  }
}

variable "bucket_names" {
  description = "Logical bucket purposes to create"
  type        = list(string)
  default     = ["artifacts", "logs"]
}

variable "versioning_enabled" {
  type    = bool
  default = true
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "extra_tags" {
  type    = map(string)
  default = {}
}

variable "db_password" {
  description = "Example secret input (never give it a default)"
  type        = string
  sensitive   = true
  default     = null
}
