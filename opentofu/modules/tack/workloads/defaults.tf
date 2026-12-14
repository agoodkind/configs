# This file defines literal constants that Tack workloads wiring uses for singleton resource keys, pod annotation keys, and FoundationDB ConfigMap names.

locals {
  singleton_key                  = "default"
  empty_string                   = ""
  secret_versions_annotation_key = "tack.goodkind.io/secret-versions"
  ledger_ca_annotation_key       = "tack.goodkind.io/ledger-ca"
  fdb_config_map_suffix          = "-config"
}
