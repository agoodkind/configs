# This file defines a dedicated signing key for Terrakube MCP sessions across API replicas.

locals {
  mcp_secret_name = "terrakube-mcp"
  mcp_revision    = 1
}

ephemeral "random_password" "mcp" {
  length  = 48
  special = false
}

resource "kubernetes_secret_v1" "mcp" {
  metadata {
    name      = local.mcp_secret_name
    namespace = local.namespace
  }

  data_wo = {
    McpSecret = base64encode(ephemeral.random_password.mcp.result)
  }
  data_wo_revision = local.mcp_revision
}
