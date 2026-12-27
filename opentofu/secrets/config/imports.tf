# This file imports existing AppRole auth mount that secrets/config adopts during bootstrap cutover without recreating OpenBao authentication.

import {
  to = vault_auth_backend.approle
  id = "approle"
}
