variable "tack_qa_k3s_worker_token" {
  description = "Secure K3s bootstrap token for QA worker enrollment."
  type        = string
  sensitive   = true
  ephemeral   = true
  nullable    = false

  validation {
    condition     = can(regex("^K10[0-9a-f]{64}::[a-z0-9]{6}\\.[a-z0-9]{16}$", trimspace(var.tack_qa_k3s_worker_token)))
    error_message = "Supply the secure bootstrap token from k3s token create --ttl 0 on the QA server."
  }
}
