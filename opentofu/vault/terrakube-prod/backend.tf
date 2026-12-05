# OpenTofu stores production Terrakube infrastructure state in Cloudflare R2 under a
# separate key.

terraform {
  backend "s3" {
    bucket = "tofu-state"
    key    = "vault/terrakube-prod.tfstate"
    region = "auto"
    endpoints = {
      s3 = "https://ee7d7ca7d611ef8c2a07885e8362de0c.r2.cloudflarestorage.com"
    }
    use_lockfile                = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
  }
}
