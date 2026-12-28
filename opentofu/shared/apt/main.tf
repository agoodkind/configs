# This file defines a Cloudflare Pages project that shared/apt manages for apt.goodkind.io.

locals {
  project_name      = "goodkind-apt"
  production_branch = "main"
}

resource "cloudflare_pages_project" "goodkind_apt" {
  provider = cloudflare.pages

  account_id        = local.cloudflare_account_id
  name              = local.project_name
  production_branch = local.production_branch
}
