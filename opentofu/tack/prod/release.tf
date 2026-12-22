# This file defines production Tack container image references loaded from release.json.

locals {
  release_manifest = jsondecode(file("${path.module}/release.json"))
  release = {
    commit            = local.release_manifest.commit
    server_digest     = local.release_manifest.server_digest
    consumer_digest   = local.release_manifest.consumer_digest
    opensearch_digest = local.release_manifest.opensearch_digest
  }
  server_image     = "ghcr.io/agoodkind/tack-server@${local.release.server_digest}"
  consumer_image   = "ghcr.io/agoodkind/tack-audit-consumer@${local.release.consumer_digest}"
  opensearch_image = "ghcr.io/agoodkind/tack-opensearch@${local.release.opensearch_digest}"
}
