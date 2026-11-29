variable "k3s_worker_enrollment_deadlines" {
  description = "RFC3339 enrollment deadlines keyed by worker. Each deadline must be within 30 minutes."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for worker, deadline in var.k3s_worker_enrollment_deadlines :
      contains(keys(module.configuration.k3s_workers), worker) && can(formatdate("YYYY", deadline))
    ])
    error_message = "Each enrollment requires a configured worker key and an RFC3339 deadline."
  }
}

variable "k3s_worker_enrollment_kubeconfig" {
  description = "Path to the production K3s kubeconfig on the runner during worker enrollment."
  type        = string
  default     = null

  validation {
    condition     = length(var.k3s_worker_enrollment_deadlines) == 0 || try(trimspace(var.k3s_worker_enrollment_kubeconfig) != "", false)
    error_message = "Set k3s_worker_enrollment_kubeconfig to enroll a worker."
  }
}
