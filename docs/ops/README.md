# Operations

These pages are for running and recovering the homelab.

Production hosts serve live traffic for people who cannot recover from a bad
change on their own. Read the live host before you trust repo templates. State a
hypothesis, test the smallest reversible change, verify that it does not cause a
regression, and only then codify the change in git. Avoid bulk changes to the Vault hypervisor, and do not restart networking services without a rollback path.

- [Configuration checks](infra/quality.md)
- [Create a workspace 1Password token](infra/onepassword-tokens.md)
- [Infrastructure](infra/access.md)
