variable "commit" { type = string }
variable "accountable_email" { type = string }

locals {
  operator_namespace = "0a6f7572-cafe-dead-beef-000000000004"
  operator_email     = lower(var.accountable_email)
  operator_id        = uuidv5(local.operator_namespace, local.operator_email)
  operator_arguments = [
    "--execute", "--operator-service", "tack-release", "--operator-session", var.commit,
    "--operator-id", local.operator_id, "--operator-email", local.operator_email,
    "--deploy-commit", var.commit,
  ]
}

output "operator_arguments" { value = local.operator_arguments }
