# configs

Homelab infrastructure configuration managed with OpenTofu and Terrakube.

Read [docs/README.md](docs/README.md) for area documentation and operator runbooks, and [AGENTS.md](AGENTS.md) for OpenTofu configuration rules and credential boundaries.

## Workspace layout

Each Terrakube workspace name equals its relative path under `opentofu/` with slashes replaced by hyphens.

Runnable workspace categories and non-runnable shared directories:

| Category | Path pattern | Example workspace |
| --- | --- | --- |
| Physical machines | `opentofu/<site>/<model>-<index>/<layer>` | `collingwood-r640-1-host`, `collingwood-vp6670-1-bootstrap` |
| Site-local platforms | `opentofu/<platform>/<role>/<site>` or `opentofu/<platform>/<site>` | `kubernetes-infra-collingwood`, `seaweedfs-collingwood` |
| Control-plane and shared services | `opentofu/<system>/<component>` | `secrets-config`, `shared-cloudflare-dns` |
| Tenant applications | `opentofu/<app>/<env>` | `tack-prod`, `idrac-proxy-service` |
| Non-runnable modules and inventory | `opentofu/modules/`, `opentofu/sites/`, `opentofu/hosts/<site>/<model>` | Not a Terrakube workspace |
