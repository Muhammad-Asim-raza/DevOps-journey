variable "name" {
  description = "Full bucket name (globally unique)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.name))
    error_message = "Bucket name must be 3-63 chars: lowercase letters, digits, dots, hyphens."
  }
}

variable "versioning_enabled" {
  description = "Keep object versions (recommended)."
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Allow destroy of a non-empty bucket. Lab use only."
  type        = bool
  default     = false
}

variable "kms_key_arn" {
  description = "KMS key for SSE-KMS. Null uses SSE-S3 (AES256)."
  type        = string
  default     = null
}

variable "lifecycle_rules" {
  description = "Optional lifecycle settings."
  type = object({
    noncurrent_expiration_days = optional(number, 30)
    abort_multipart_days       = optional(number, 7)
    transition_ia_days         = optional(number)   # null = no transition
  })
  default = {}
}

variable "tags" {
  description = "Extra tags merged onto the bucket."
  type        = map(string)
  default     = {}
}
