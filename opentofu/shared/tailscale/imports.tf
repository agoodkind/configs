# This file defines one-time import blocks that shared/tailscale uses to adopt existing Tailscale policy without replacing it.

import {
  to = tailscale_acl.sites
  id = "acl"
}
