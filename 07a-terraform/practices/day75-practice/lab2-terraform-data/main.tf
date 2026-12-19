terraform {
  required_version = ">= 1.4.0"
}

variable "config_version" {
  type    = string
  default = "v1"
}

# Stores a value in state and changes when it changes
resource "terraform_data" "config" {
  input = var.config_version
}

# Is REPLACED whenever its trigger value changes
resource "terraform_data" "runner" {
  triggers_replace = [var.config_version]

  provisioner "local-exec" {
    command = "echo 'runner (re)created for ${var.config_version}' >> run-log.txt"
  }
}

output "stored_input"  { value = terraform_data.config.output }
output "runner_id"     { value = terraform_data.runner.id }
