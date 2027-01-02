# How workspace tiers, credential folders, and policy bundles work

Every OpenTofu workspace in this repository runs inside Terrakube and belongs to one of three tiers: ordinary, protected, or control. Separating tiers by folder prefix and policy bundle removes hand-maintained deny lists and isolates routine deployments from foundational infrastructure.

## Workspace tiers

Each tier controls a distinct blast radius, reads credentials from its own OpenBao folder, and runs a matching native Terrakube Open Policy Agent (OPA) policy bundle.

Workspace tier architecture:

| Tier | Purpose | Concrete example (online store) | OpenBao folder | OPA policy bundle |
| --- | --- | --- | --- | --- |
| Ordinary | Routine workloads, DNS records, firewall rules, and non-foundational hosts | Storefront web app, search index, and staging database | `ordinary/<workspace>` | `common/guardrails` only |
| Protected | Foundational hypervisors, infrastructure VMs, control-plane Kubernetes clusters, OpenBao, and Terrakube itself | Production payment cluster and the shared secrets server | `protected/<workspace>` | `common/guardrails` plus `protected/critical_graph` |
| Control | Workspaces that create OpenBao policies, AppRoles, Terrakube workspaces, and Terrakube policy sets | Platform team workspace that mints service credentials and CI workspaces | `control/<workspace>` | `common/guardrails` plus `protected/additive_credentials` |

## Three-tier OpenBao credential folders

OpenBao separates workspace AppRole policies, roles, and KV v2 paths into three disjoint prefixes (`ordinary-`, `protected-`, and `control-`). Because each manager workspace receives wildcard permissions only inside its own prefix, OpenBao enforces tier isolation natively without per-workspace deny lists.

- The ordinary secrets manager writes only `ordinary-*` policies, `ordinary-*` AppRoles, and `terrakube_workspaces/ordinary/*` KV entries. The ordinary Terrakube manager reads only `terrakube_workspaces/ordinary/*` and cannot read protected or control credentials.
- The protected secrets manager writes only `protected-*` policies, `protected-*` AppRoles, and `terrakube_workspaces/protected/*` KV entries.
- The root secrets configuration workspace writes `control-*` policies, `control-*` AppRoles, and `terrakube_workspaces/control/*` KV entries, and grants each manager workspace permission over its own prefix.

In an online store, this layout means the team that deploys storefront apps can add or rotate a new storefront service credential automatically without gaining permission to read or overwrite the secrets server's own AppRole.

## Native Terrakube OPA policy bundles

Terrakube evaluates OPA Rego bundles automatically against `plan.json` after every `tofu plan` and before `tofu apply`. Each bundle contains pure, provider-agnostic Rego logic under `policies/`, while workspace governance injects concrete provider rules and runbook links through `terrakube_policy_set_parameter`.

- `common/guardrails` (`hard_mandatory`, global) rejects malformed, errored, or incomplete OpenTofu plan JSON and blocks deleting resources listed in `protected_deletes`. In an online store, this blocks deleting the primary customer ledger bucket unless a reviewed `terrakube_policy_exemption` waives the rule.
- `protected/critical_graph` (`soft_mandatory`, attached to protected workspaces) resolves each workspace's `output "maintenance_critical_resources"` declaration and the matching `output "maintenance_critical_resources"` contract inside any listed child module, without walking resource `depends_on` ordering edges backwards. Changes outside those explicitly declared critical resources, plus configured `safe_updates` such as VM metadata tags, pass automatically. Changes to declared critical resources pause in `waitingApproval` and print the matching root or module contract, maintenance class, and link to [maintenance.md](maintenance.md). In an online store, updating a monitoring agent, OS patch script, or image download on a payment server passes automatically, while resizing memory on that payment server pauses for maintenance approval.
- `protected/additive_credentials` (`soft_mandatory`, attached to control workspaces) lets pure resource creations and configured description updates pass automatically, while pausing updates, replacements, or deletions on existing credentials, policies, or workspaces. In an online store, onboarding a new microservice workspace passes automatically, while editing an existing production role pauses for review.

## Dependency derivation from manifests

Each workspace declares its credential tier in its own `secrets-access.yaml` manifest (`tier: ordinary`, `tier: protected`, or `tier: control`, defaulting to `ordinary` when omitted). Both OpenBao workspaces and the Terrakube queue read that `tier` field directly instead of maintaining central workspace lists.
