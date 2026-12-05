# OpenTofu encrypts runner access state and saved plans with a passphrase.

terraform {
  # OpenTofu records "state" as both its key provider name and its method
  # name in encrypted state files. Renaming either block prevents OpenTofu
  # from decrypting those files.
  encryption {
    key_provider "pbkdf2" "state" {
      passphrase = var.vault_tofu_state_passphrase
    }

    method "aes_gcm" "state" {
      keys = key_provider.pbkdf2.state
    }

    state {
      method   = method.aes_gcm.state
      enforced = true
    }

    plan {
      method   = method.aes_gcm.state
      enforced = true
    }
  }
}
