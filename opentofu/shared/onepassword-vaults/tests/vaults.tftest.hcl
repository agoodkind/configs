mock_provider "opadmin" {}

variables {
  vault_tofu_state_passphrase = "disposable-test-passphrase"
}

run "declare_tack_qa_and_prod" {
  command = plan

  override_resource {
    target = module.vaults.opadmin_vault.service["tack-qa"]
    values = { id = "qa-vault-id" }
  }

  override_resource {
    target = module.vaults.opadmin_vault.service["tack-prod"]
    values = { id = "prod-vault-id" }
  }

  assert {
    condition     = length(module.vaults.vault_ids) == 23
    error_message = "Every declared credential scope must have a vault."
  }

  assert {
    condition     = output.vault_ids["tack-qa"] == "qa-vault-id" && output.vault_ids["tack-prod"] == "prod-vault-id"
    error_message = "Tack QA and production must retain their distinct vault IDs."
  }
}
