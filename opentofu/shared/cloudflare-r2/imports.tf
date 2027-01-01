# OpenTofu adopts both existing R2 buckets without replacing or altering Cloudflare storage.

import {
  to = cloudflare_r2_bucket.codex_sccache
  id = "${local.cloudflare_account_id}/${local.codex_sccache_bucket_name}/default"
}

import {
  to = cloudflare_r2_bucket.codex_test_sccache
  id = "${local.cloudflare_account_id}/${module.codex_test_cache.bucket_name}/default"
}
