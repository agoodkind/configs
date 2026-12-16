# This file defines annotation keys and naming suffixes that Tack wiring uses.

locals {
  annotation_keys = {
    secret_versions = "tack.goodkind.io/secret-versions"
    ledger_ca       = "tack.goodkind.io/ledger-ca"
  }

  fdb_config_map_suffix    = "-config"
  opensearch_secret_key    = "password"
  opensearch_ca_values_key = "opensearchCa"
}
