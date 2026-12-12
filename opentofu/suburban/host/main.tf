# This file defines Suburban bridge addresses that suburban/host passes to Suburban host networking.

locals {
  suburban_service_mapping = {
    vmbr1_suburban     = local.vmbr1_suburban
    vmbrtrunk_suburban = { ipv4 = "10.240.4.5" }
  }
}
