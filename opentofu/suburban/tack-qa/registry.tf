# Authenticate image digest and source metadata lookups.

provider "docker" {
  registry_auth {
    address  = "ghcr.io"
    username = module.configuration.vm_recipe.registry_username
    password = var.vault_tack_qa_ghcr_pull_token
  }
}

provider "skopeo2" {
  source {
    login_username = module.configuration.vm_recipe.registry_username
    login_password = var.vault_tack_qa_ghcr_pull_token
  }
}
