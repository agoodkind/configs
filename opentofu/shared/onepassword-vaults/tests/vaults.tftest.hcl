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
    condition     = toset(keys(module.vaults.vault_ids)) == toset(["suburban/qa/tack", "vault/prod/tack"])
    error_message = "Tack QA and production must retain distinct scope keys."
  }

  assert {
    condition = output.vault_ids == {
      "suburban/qa/tack" = "qa-vault-id"
      "vault/prod/tack"  = "prod-vault-id"
    }
    error_message = "Root outputs must expose the module's scope-to-vault mapping."
  }
}
