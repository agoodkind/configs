mock_provider "opadmin" {}

variables {
  vault_tofu_state_passphrase = "disposable-test-passphrase"
}

run "declare_tack_qa_and_prod" {
  command = plan

  override_resource {
    target = module.vaults.opadmin_vault.service["suburban/qa/tack"]
    values = { id = "qa-vault-id" }
  }

  override_resource {
    target = module.vaults.opadmin_vault.service["vault/prod/tack"]
    values = { id = "prod-vault-id" }
  }

  assert {
    condition     = length(module.vaults.vault_ids) == 18
    error_message = "Every declared credential scope must have a vault."
  }

  assert {
    condition     = output.vault_ids["suburban/qa/tack"] == "qa-vault-id" && output.vault_ids["vault/prod/tack"] == "prod-vault-id"
    error_message = "Tack QA and production must retain their distinct vault IDs."
  }
}
