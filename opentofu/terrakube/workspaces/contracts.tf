# This file loads shared contracts that terrakube/workspaces uses to look up vault IDs and Terrakube hostnames.

module "contracts" {
  source = "../../modules/contracts"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}
