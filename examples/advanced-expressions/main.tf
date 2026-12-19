terraform {
  required_version = ">= 1.10.0"
}

variable "environment" {
  type    = string
  default = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Choose dev, staging, or prod."
  }
}

variable "environments" {
  type    = set(string)
  default = ["dev", "staging", "prod"]
}

locals {
  worker_count = var.environment == "prod" ? 3 : 1
  tags = merge({ ManagedBy = "Terraform" }, {
    Environment = var.environment
  })
  names = [for name in sort(tolist(var.environments)) : "app-${name}"]
  config = jsonencode({
    environment = var.environment
    tags        = local.tags
  })
  message = templatefile("${path.module}/message.tftpl", {
    environment = var.environment
    count       = local.worker_count
  })
}

resource "terraform_data" "worker" {
  count = local.worker_count
  input = "worker-${count.index + 1}"
}

resource "terraform_data" "environment" {
  for_each = var.environments
  input    = each.value
}

output "names" {
  value = local.names
}
output "config_json" {
  value = local.config
}
output "message" {
  value = local.message
}
output "workers" {
  value = terraform_data.worker[*].output
}
output "environments" {
  value = { for name, env in terraform_data.environment : name => env.output }
}
