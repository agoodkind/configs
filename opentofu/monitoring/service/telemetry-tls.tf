# Monitoring requests its telemetry certificate from a cluster issuer.

locals {
  telemetry_tls_secret = "telemetry-tls"
}

resource "kubernetes_manifest" "telemetry_certificate" {
  manifest = {
    apiVersion = "cert-manager.io/v1"
    kind       = "Certificate"
    metadata = {
      namespace = local.namespace
      name      = local.telemetry_tls_secret
    }
    spec = {
      dnsNames   = [local.telemetry_hostname]
      secretName = local.telemetry_tls_secret
      issuerRef  = { name = "letsencrypt", kind = "ClusterIssuer" }
      privateKey = { rotationPolicy = "Always" }
    }
  }

  wait {
    condition {
      type   = "Ready"
      status = "True"
    }
  }
}
