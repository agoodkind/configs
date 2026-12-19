# This file drops legacy VM 126 K3s, guest manifest, cloudflared, and Cloudflare Mesh resources from terrakube/service state without destroying live VM 126 during cutover onto kubernetes/infra/collingwood.

removed {
  from = module.k3s

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.cloudflared

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.cloudflare_mesh

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_file.namespace

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_file.secret

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_file.manifest

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_file.chart

  lifecycle {
    destroy = false
  }
}
