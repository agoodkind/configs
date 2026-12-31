# OpenTofu adopts both existing broker rules without replacing Cloudflare's zone ruleset.

import {
  to = cloudflare_ruleset.broker
  id = "zones/${local.zone.id}/2e83329e56ad4a3b9d78b1e92a2993d5"
}
