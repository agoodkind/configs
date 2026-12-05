# Enroll the QA worker

Supply a dedicated K3s bootstrap token before planning or applying this
workspace. The token authorizes agent enrollment. The QA server configuration
does not need an agent-token override.

Keep the worker's migration taint until the application release uses Kubernetes
Secrets and volumes. The existing QA application mounts files from the control
plane and cannot run on the worker. Give worker acceptance Jobs a matching
toleration and select the worker explicitly.

1. On the QA K3s server, create a revocable token with
   `k3s token create --ttl 0 --description configs-qa-worker-229`. Redirect the
   command's output to a private credential file instead of displaying it.
2. Supply that complete secure token through the
   `TF_VAR_tack_qa_k3s_worker_token` environment variable for the normal QA
   OpenTofu plan and apply. The input is sensitive and ephemeral. Do not put
   the token in a tfvars file or a command argument.
3. When replacing the token, increment `bootstrap_token_version` in the
   [worker configuration](../../modules/configuration/tack/qa/worker.tf) and
   supply the replacement token during the next apply.
4. Revoke the old token on the QA server with `k3s token delete TOKEN_ID`
   after the worker accepts the replacement.

The token does not expire automatically. Revocation prevents later enrollment
with that token and does not remove an existing node. The
[K3s token reference](https://docs.k3s.io/cli/token) defines bootstrap token
creation and revocation.
