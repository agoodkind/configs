# This file wires shared contracts and Suburban inventory modules that suburban/clyde uses while detaching Clyde resources from state.

module "contracts" {
  source = "../../modules/contracts"
}

module "inventory" {
  source = "../../hosts/suburban"
}
