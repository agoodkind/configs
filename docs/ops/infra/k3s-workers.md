# Enroll a Tack K3s worker

Use a deployment runner that can connect to the production K3s API. Supply a
kubeconfig for that cluster with permission to manage bootstrap Secrets in
`kube-system`. Keep the kubeconfig outside the checkout.

1. Set `TF_VAR_k3s_worker_enrollment_kubeconfig` to the kubeconfig path.
2. Set `TF_VAR_k3s_worker_enrollment_deadlines` to a JSON map from the worker
   key in the [production worker configuration](../../../opentofu/modules/configuration/tack/prod/k3s.tf)
   to an RFC3339 deadline within the next 30 minutes.
3. Run `./configsctl tofu vault/tack-prod apply` and check that the new node
   reports `Ready`. If apply stops partway through, run a fresh apply before
   the deadline. Configs creates a new token and rewrites the worker file.
   If the deadline passed, supply a fresh deadline before retrying.
4. Clear the enrollment deadlines and apply again with the same kubeconfig
   to remove the temporary Kubernetes Secret. Keep the worker disk intact.
   K3s uses the saved kubelet certificate and key to reconnect, and reads
   the token file to verify the cluster CA. A replacement disk requires a
   new enrollment.

Use normal provider logging during enrollment. The Kubernetes provider can
include Secret data in its diagnostic logs when verbose logging is enabled.
