mock_provider "pveguest" {}

variables {
  guest                        = { node = "suburban", vmid = 229, hostname = "worker.example.test" }
  server_ipv6                  = "2001:db8::228"
  artifact                     = { url = "https://example.test/k3s", sha256 = sha256("test-artifact") }
  build_uuid                   = "12345678-1234-1234-1234-123456789ABC"
  taints                       = []
  agent_token                  = "test-bootstrap-token"
  agent_token_version          = 1
  registry_credentials         = { username = "test-user", token = "test-registry-token" }
  registry_credentials_version = 1
}

run "preserve_configuration_without_labels" {
  command = plan

  assert {
    condition     = !contains(keys(yamldecode(pveguest_file.configuration.content)), "node-label")
    error_message = "Existing callers must not receive a new node-label setting."
  }
}

run "register_worker_with_storage_topology" {
  command = plan

  variables {
    node_labels = {
      "topology.kubernetes.io/region" = "suburban"
      "topology.kubernetes.io/zone"   = "hypervisor"
    }
  }

  assert {
    condition = toset(yamldecode(pveguest_file.configuration.content)["node-label"]) == toset([
      "topology.kubernetes.io/region=suburban",
      "topology.kubernetes.io/zone=hypervisor",
    ])
    error_message = "Write both Proxmox CSI topology labels into the K3s agent configuration."
  }
}
