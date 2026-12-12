# This file defines TFLint rule settings that GitHub Actions and operators use to lint OpenTofu modules without duplicating version constraints in child modules.

rule "terraform_required_version" {
  enabled = false
}
