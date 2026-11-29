mock_provider "kubernetes" {}
mock_provider "pveguest" {}

variables {
  guest = {
    node     = "test"
    vmid     = 127
    hostname = "worker.example.test"
  }
  server_ipv6    = "2001:db8::124"
  server_ca_hash = "a58ebc336f938d91279ee70fbebb58e2a77b3f1ef0808be2e769bdca60368d4e"
  build_uuid     = "c51923af-4fb8-482d-b932-e91c23d863de"
  artifact = {
    url    = "https://example.test/k3s"
    sha256 = "265b3ee6a3198ef14033c63ef46cbb32370d83795199fb6d1b01f21575eddbda"
  }
  taints                       = []
  registry_credentials         = { username = "test", token = "test" }
  registry_credentials_version = 1
}

run "enroll_worker" {
  variables {
    enrollment_expires_at = timeadd(timestamp(), "15m")
  }

  assert {
    condition = (
      kubernetes_secret_v1.bootstrap_token[0].metadata[0].name == "bootstrap-token-${random_string.bootstrap_token_id[0].result}" &&
      kubernetes_secret_v1.bootstrap_token[0].type == "bootstrap.kubernetes.io/token"
    )
    error_message = "K3s must receive a Secret for the generated bootstrap token ID."
  }

  assert {
    condition = (
      pveguest_file.bootstrap_token[0].mode == "0600" &&
      pveguest_systemd_unit.agent.restart_on["agent_token"] == pveguest_file.bootstrap_token[0].write_id
    )
    error_message = "The agent must start after the root-only token file has been written."
  }
}

run "retry_enrollment" {
  variables {
    enrollment_expires_at = timeadd(timestamp(), "15m")
  }

  assert {
    condition = (
      kubernetes_secret_v1.bootstrap_token[0].metadata[0].name == "bootstrap-token-${random_string.bootstrap_token_id[0].result}" &&
      pveguest_systemd_unit.agent.restart_on["agent_token"] == pveguest_file.bootstrap_token[0].write_id
    )
    error_message = "A retry must register the new token ID and apply the new guest file before restarting."
  }
}

run "skip_expired_enrollment" {
  variables {
    enrollment_expires_at = "2000-01-01T00:00:00Z"
  }

  assert {
    condition     = length(kubernetes_secret_v1.bootstrap_token) == 0 && length(pveguest_file.bootstrap_token) == 0
    error_message = "Expired enrollment must not issue another credential."
  }
}

run "reject_long_enrollment" {
  command = plan

  variables {
    enrollment_expires_at = timeadd(timestamp(), "45m")
  }

  expect_failures = [random_string.bootstrap_token_id[0]]
}
