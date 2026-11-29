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
