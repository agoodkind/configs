# This file defines production Tack container image references loaded from release.json.

locals {
  release_manifest = jsondecode(file("${path.module}/release.json"))
  release = {
    commit            = local.release_manifest.commit
    server_digest     = local.release_manifest.server_digest
    ops_digest        = local.release_manifest.ops_digest
    consumer_digest   = local.release_manifest.consumer_digest
    opensearch_digest = local.release_manifest.opensearch_digest
  }
  server_image     = "ghcr.io/agoodkind/tack-server@${local.release.server_digest}"
  ops_image        = "ghcr.io/agoodkind/tack-ops@${local.release.ops_digest}"
  consumer_image   = "ghcr.io/agoodkind/tack-audit-consumer@${local.release.consumer_digest}"
  opensearch_image = "ghcr.io/agoodkind/tack-opensearch-server@${local.release.opensearch_digest}"
}
