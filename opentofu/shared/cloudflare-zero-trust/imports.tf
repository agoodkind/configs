# This file defines one-time resource imports that shared/cloudflare-zero-trust uses to adopt existing terrakube-warp service token and Warp Login App resources.

import {
  to = cloudflare_zero_trust_access_service_token.terrakube_warp
  id = "accounts/${module.contracts.cloudflare_account_id}/5695bad8-f59f-4e37-b8e8-fb123a9b5ab9"
}

import {
  to = cloudflare_zero_trust_access_application.warp_login
  id = "accounts/${module.contracts.cloudflare_account_id}/e54c9830-dcd1-45fb-8708-2a2f938c9184"
}
