# Kubernetes Secret module

This module manages one Kubernetes Secret through the provider's write-only
`data_wo` field. The `data` input is sensitive and ephemeral. OpenTofu does not
save those values in plans or state. The module exports only the Secret name
and namespace.

The caller configures the Kubernetes provider and supplies an existing
namespace. Secret values come from an ephemeral input or credential source.
Metadata and the revision remain in state and must not contain credentials.

The revision starts at a positive integer. Each credential update requires a
higher revision and the complete replacement data map. OpenTofu cannot detect
value changes in write-only fields. The provider replaces the Secret's data
when the revision changes.

Provider diagnostic logging can print Secret contents. Deployment runners must
leave `TF_LOG` and `TF_LOG_PROVIDER` unset when supplying real credentials.

The [Kubernetes provider resource](https://github.com/hashicorp/terraform-provider-kubernetes/blob/v3.3.0/kubernetes/resource_kubernetes_secret_v1.go)
defines write-only updates and excludes Secret data from state refresh when a
positive write-only revision exists.
