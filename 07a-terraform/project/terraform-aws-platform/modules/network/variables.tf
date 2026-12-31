variable "name" {
  description = "Name prefix for resources."
  type        = string
}

variable "cidr" {
  description = "VPC CIDR."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.cidr, 0))
    error_message = "cidr must be a valid CIDR block."
  }
}

variable "az_count" {
  description = "Number of AZs to span (2 or 3)."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "enable_nat" {
  description = "Create one NAT gateway (costs money). Off for cheap labs."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
