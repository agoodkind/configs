mock_provider "opadmin" {}

run "separate_host_environment_concerns" {
  command = plan
  variables {
    scopes = {
      qa     = { host = "suburban", environment = "qa", concern = "tack" }
      prod   = { host = "vault", environment = "prod", concern = "tack" }
      shared = { host = "shared", environment = "shared", concern = "cloudflare" }
    }
  }
  assert {
    condition = { for key, vault in opadmin_vault.service : key => vault.title } == {
      qa     = "suburban/qa/tack"
      prod   = "vault/prod/tack"
      shared = "cloudflare/shared"
    }
    error_message = "Vault titles must reflect each scope while resource addresses retain caller-selected keys."
  }
  assert {
    condition     = alltrue([for vault in opadmin_vault.service : !vault.force_destroy && vault.allow_admins_access])
    error_message = "Each vault must preserve administrator access and protect nonempty vaults from deletion."
  }
}

run "preserve_identifier_boundaries" {
  command = plan
  variables {
    scopes = {
      first  = { host = "host-api", environment = "prod", concern = "service" }
      second = { host = "host", environment = "api-prod", concern = "service" }
    }
  }
  assert {
    condition     = opadmin_vault.service["first"].title != opadmin_vault.service["second"].title
    error_message = "Hyphens in host and environment names must not combine separate vault titles."
  }
}

run "map_vault_ids" {
  command = plan
  variables {
    scopes = {
      qa   = { host = "suburban", environment = "qa", concern = "tack" }
      prod = { host = "vault", environment = "prod", concern = "tack" }
    }
  }
  override_resource {
    target = opadmin_vault.service["qa"]
    values = { id = "qa-vault-id" }
  }
  override_resource {
    target = opadmin_vault.service["prod"]
    values = { id = "prod-vault-id" }
  }
  assert {
    condition     = output.vault_ids == { qa = "qa-vault-id", prod = "prod-vault-id" }
    error_message = "Vault ID outputs must retain caller-selected scope keys."
  }
}

run "reject_invalid_host" {
  command = plan
  variables {
    scopes = { qa = { host = "Suburban", environment = "qa", concern = "tack" } }
  }
  expect_failures = [var.scopes]
}

run "reject_invalid_environment" {
  command = plan
  variables {
    scopes = { qa = { host = "suburban", environment = "qa/prod", concern = "tack" } }
  }
  expect_failures = [var.scopes]
}

run "reject_empty_concern" {
  command = plan
  variables {
    scopes = { qa = { host = "suburban", environment = "qa", concern = "" } }
  }
  expect_failures = [var.scopes]
}

run "reject_null_scope" {
  command = plan
  variables {
    scopes = { qa = null }
  }
  expect_failures = [var.scopes]
}

run "reject_null_segment" {
  command = plan
  variables {
    scopes = { qa = { host = "suburban", environment = null, concern = "tack" } }
  }
  expect_failures = [var.scopes]
}

run "reject_empty_key" {
  command = plan
  variables {
    scopes = { "" = { host = "suburban", environment = "qa", concern = "tack" } }
  }
  expect_failures = [var.scopes]
}

run "reject_duplicate_scope" {
  command = plan
  variables {
    scopes = { first = { host = "suburban", environment = "qa", concern = "tack" }, second = { host = "suburban", environment = "qa", concern = "tack" } }
  }
  expect_failures = [var.scopes]
}
