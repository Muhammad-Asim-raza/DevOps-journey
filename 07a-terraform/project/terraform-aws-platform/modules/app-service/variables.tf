variable "name" {
  description = "Name prefix, e.g. devops-journey-staging"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "container_image" {
  description = "Image to run. Default is a public nginx for first deploy."
  type        = string
  default     = "public.ecr.aws/nginx/nginx:stable"
}

variable "container_port" {
  type    = number
  default = 80
}

variable "health_check_path" {
  type    = string
  default = "/"
}

variable "desired_count" {
  type    = number
  default = 2
}

variable "cpu" {
  type    = number
  default = 256
}

variable "memory" {
  type    = number
  default = 512
}

variable "log_retention_days" {
  type    = number
  default = 14
}

variable "artifact_bucket_arn" {
  description = "Bucket the app may read (least privilege). Empty = no access."
  type        = string
  default     = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
