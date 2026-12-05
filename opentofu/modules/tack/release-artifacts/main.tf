# Resolve Tack image digests and source commits from GHCR.

terraform {
  required_providers {
    docker  = { source = "kreuzwerker/docker", version = ">= 4.7.0" }
    skopeo2 = { source = "bsquare-corp/skopeo2", version = ">= 1.3.0" }
  }
}

locals {
  repositories = {
    server   = "ghcr.io/agoodkind/tack-server"
    consumer = "ghcr.io/agoodkind/tack-audit-consumer"
  }
}

data "docker_registry_image" "latest" {
  for_each = local.repositories
  name     = "${each.value}:latest"
}

data "skopeo2_inspect" "image" {
  for_each     = local.repositories
  source_image = "docker://${each.value}@${data.docker_registry_image.latest[each.key].sha256_digest}"

  lifecycle {
    postcondition {
      condition     = can(regex("^[a-f0-9]{40}$", self.labels["org.opencontainers.image.revision"]))
      error_message = "Publish ${each.value} with a full Git commit in org.opencontainers.image.revision."
    }
  }
}

output "release" {
  value = {
    tag              = "latest"
    commit           = data.skopeo2_inspect.image["server"].labels["org.opencontainers.image.revision"]
    server_image     = "${local.repositories.server}@${data.docker_registry_image.latest["server"].sha256_digest}"
    server_image_tag = "latest@${data.docker_registry_image.latest["server"].sha256_digest}"
    consumer_image   = "${local.repositories.consumer}@${data.docker_registry_image.latest["consumer"].sha256_digest}"
    accountable      = "alex@goodkind.io"
  }

  precondition {
    condition     = data.skopeo2_inspect.image["server"].labels["org.opencontainers.image.revision"] == data.skopeo2_inspect.image["consumer"].labels["org.opencontainers.image.revision"]
    error_message = "Publish both Tack latest images from one Git commit before planning a deployment."
  }
}
