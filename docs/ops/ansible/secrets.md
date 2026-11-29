# Manage secrets

Set `OP_SERVICE_ACCOUNT_TOKEN` before using configsctl to read or update
1Password secrets.

List key names:

```bash
./configsctl keys
```

Update existing secrets by supplying a YAML mapping on standard input to
`configsctl set-secrets`. Read a single value with
`configsctl secret <key>`, which writes it to a tool-owned temp file and prints
the cleanup command; never cat, paste, log, or commit that file.

The OpenTofu `cloudflare.mwan_manage` provider reads a separate local token from
`~/.config/mwan/cloudflare-lb-manage.token`. Protect the directory with mode `700`
and the file with mode `600`. Keep its token ID, permissions and expiration
in private metadata beside the token. Set `TF_VAR_cloudflare_mwan_manage_token_file`
to another protected file when required. Grant account-scoped monitor and pool
read/write permissions and zone-scoped load balancer read/write permissions.
The default Cloudflare provider and the `goodkind.io` DNS provider use
`vault_cloudflare_api_token` from 1Password. The `silver-flare.com` DNS
provider uses `vault_cloudflare_silver_flare_dns_api_token`. Both variables are
sensitive and ephemeral.

Run OpenTofu through `./configsctl tofu`. The wrapper inherits the file path
override. Rotate the persistent token before its recorded expiration and verify
an unchanged targeted plan after rotation. Preserve the DNS vault token and
the separate `~/.config/mwan/cloudflare-lb-read.token` health observation credential.
