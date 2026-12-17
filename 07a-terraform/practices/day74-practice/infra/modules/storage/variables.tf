variable "environment" { type = string }
variable "app_name"    { type = string }
variable "bucket_names" { type = list(string) }
variable "retention_days" {
  type    = number
  default = 14
}
