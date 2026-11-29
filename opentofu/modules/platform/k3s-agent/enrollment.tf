locals {
  token_file         = "/etc/rancher/k3s/agent-token"
  enrollment_pending = var.enrollment_expires_at == null ? false : timecmp(plantimestamp(), var.enrollment_expires_at) < 0
}

resource "random_string" "bootstrap_token_id" {
  count   = local.enrollment_pending ? 1 : 0
  length  = 6
  upper   = false
  special = false

  # Each retry replaces the Secret and the guest file as a pair.
  keepers = { enrollment_run = timestamp() }

  lifecycle {
    precondition {
      condition     = timecmp(var.enrollment_expires_at, timeadd(plantimestamp(), "30m")) <= 0
      error_message = "A worker enrollment deadline must be within 30 minutes."
    }
  }
}

ephemeral "random_password" "bootstrap_token" {
  count   = local.enrollment_pending ? 1 : 0
  length  = 16
  upper   = false
  special = false
}

resource "kubernetes_secret_v1" "bootstrap_token" {
  count = local.enrollment_pending ? 1 : 0

  metadata {
    namespace = "kube-system"
    name      = "bootstrap-token-${random_string.bootstrap_token_id[count.index].result}"
  }
  type             = "bootstrap.kubernetes.io/token"
  data_wo_revision = 1
  data_wo = {
    "token-id"                       = random_string.bootstrap_token_id[count.index].result
    "token-secret"                   = ephemeral.random_password.bootstrap_token[count.index].result
    "expiration"                     = var.enrollment_expires_at
    "usage-bootstrap-authentication" = "true"
    "usage-bootstrap-signing"        = "true"
    "auth-extra-groups"              = "system:bootstrappers:k3s:default-node-token"
  }

  lifecycle {
    replace_triggered_by = [random_string.bootstrap_token_id[count.index]]

    precondition {
      condition     = timecmp(timestamp(), var.enrollment_expires_at) < 0
      error_message = "The worker enrollment expired. Supply a new deadline and plan again."
    }
  }
}

resource "pveguest_file" "bootstrap_token" {
  count = local.enrollment_pending ? 1 : 0

  node               = var.guest.node
  vmid               = var.guest.vmid
  kind               = "qemu"
  path               = local.token_file
  mode               = "0600"
  content_wo         = "K10${var.server_ca_hash}::${random_string.bootstrap_token_id[count.index].result}.${ephemeral.random_password.bootstrap_token[count.index].result}\n"
  content_wo_version = 1
  depends_on         = [kubernetes_secret_v1.bootstrap_token]

  lifecycle {
    # K3s uses the CA fingerprint in this file on restart.
    destroy              = false
    replace_triggered_by = [random_string.bootstrap_token_id[count.index]]
  }
}
