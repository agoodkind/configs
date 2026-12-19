# This file drops Terrakube certificate pack and DNS records from shared/cloudflare-dns state without destroying them while ownership transfers to terrakube/service.

removed {
  from = cloudflare_certificate_pack.terrakube

  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_dns_record.terrakube_api

  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_dns_record.terrakube_dashboard

  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_dns_record.terrakube_hooks

  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_dns_record.terrakube_registry

  lifecycle {
    destroy = false
  }
}
