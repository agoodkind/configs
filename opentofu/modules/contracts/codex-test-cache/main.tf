# This file defines an R2 bucket name that Cloudflare workspaces use to provision storage and restrict credentials for Codex tests.

output "bucket_name" {
  value = "codex-test-sccache"
}
