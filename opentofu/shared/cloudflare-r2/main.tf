# This workspace tracks both Codex cache buckets and manages upload cleanup only for test builds.

locals {
  codex_sccache_bucket_name        = "codex-sccache"
  goodkind_apt_bucket_name         = "goodkind-apt"
  multipart_abort_rule_id          = "abort-incomplete-multipart-uploads"
  multipart_abort_rule_enabled     = true
  multipart_abort_condition_prefix = ""
  multipart_abort_condition_type   = "Age"
  multipart_abort_max_age_seconds  = 86400
}

resource "cloudflare_r2_bucket" "codex_sccache" {
  account_id = local.cloudflare_account_id
  name       = local.codex_sccache_bucket_name
}

resource "cloudflare_r2_bucket" "goodkind_apt" {
  account_id = local.cloudflare_account_id
  name       = local.goodkind_apt_bucket_name
}

resource "cloudflare_r2_bucket_lifecycle" "goodkind_apt" {
  account_id  = local.cloudflare_account_id
  bucket_name = cloudflare_r2_bucket.goodkind_apt.name

  rules = [
    {
      id      = local.multipart_abort_rule_id
      enabled = local.multipart_abort_rule_enabled
      conditions = {
        prefix = local.multipart_abort_condition_prefix
      }
      abort_multipart_uploads_transition = {
        condition = {
          type    = local.multipart_abort_condition_type
          max_age = local.multipart_abort_max_age_seconds
        }
      }
    },
  ]
}

resource "cloudflare_r2_bucket" "codex_test_sccache" {
  account_id = local.cloudflare_account_id
  name       = module.codex_test_cache.bucket_name
}

resource "cloudflare_r2_bucket_lifecycle" "codex_test_sccache" {
  account_id  = local.cloudflare_account_id
  bucket_name = cloudflare_r2_bucket.codex_test_sccache.name

  rules = [
    {
      id      = local.multipart_abort_rule_id
      enabled = local.multipart_abort_rule_enabled
      conditions = {
        prefix = local.multipart_abort_condition_prefix
      }
      abort_multipart_uploads_transition = {
        condition = {
          type    = local.multipart_abort_condition_type
          max_age = local.multipart_abort_max_age_seconds
        }
      }
    },
  ]
}
