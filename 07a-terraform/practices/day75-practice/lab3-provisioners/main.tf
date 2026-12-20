terraform {
  required_version = ">= 1.4.0"
}

resource "terraform_data" "demo" {
  input = {
    name = "demo-service"
    env  = "lab"
  }

  # Runs AFTER the resource is created
  provisioner "local-exec" {
    command = "echo \"created $SERVICE in $ENVIRONMENT\" >> provision.log"
    environment = {
      SERVICE     = self.input.name
      ENVIRONMENT = self.input.env
    }
  }

  # Runs BEFORE the resource is destroyed.
  # Destroy-time provisioners may only reference self (not other
  # resources or variables), so values were stored in input above.
  provisioner "local-exec" {
    when    = destroy
    command = "echo \"destroying ${self.input.name}\" >> provision.log"
  }

  # A failing optional step should not break the whole apply
  provisioner "local-exec" {
    command    = "false"
    on_failure = continue
  }
}
