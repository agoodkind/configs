# SSO and remote access runbooks

Use Cloudflare One with Google Workspace (`infra-admins@goodkind.io`) for routine operator access to Kubernetes, PiKVM, and `suburban-imac`. Keep local break-glass credentials offline for recovery when Cloudflare Zero Trust is unreachable.

## Sign in to Kubernetes with OIDC

K3s clusters grant `cluster-admin` to the `infra-admins@goodkind.io` group through a `ClusterRoleBinding`. Configure `kubectl` with `kubelogin` (`kubectl oidc-login`) using the public PKCE client stored in OpenBao at `secret/secrets/k3s-oidc-client`.

1. Install `kubelogin`:

   ```bash
   brew install int128/kubelogin/kubelogin
   ```

2. Read `issuer_url` and `client_id` from OpenBao:

   ```bash
   bao kv get -address=https://secrets.infra.goodkind.io secret/secrets/k3s-oidc-client
   ```

3. Add an OIDC user entry to `~/.kube/config`:

   ```yaml
   users:
     - name: oidc
       user:
         exec:
           apiVersion: client.authentication.k8s.io/v1beta1
           command: kubectl
           args:
             - oidc-login
             - get-token
             - --oidc-issuer-url=<issuer_url>
             - --oidc-client-id=<client_id>
             - --oidc-extra-scope=email
             - --oidc-extra-scope=profile
             - --oidc-extra-scope=groups
   ```

4. Run `kubectl auth whoami` to complete the browser PKCE sign-in and verify membership in `infra-admins@goodkind.io`.

## Access PiKVM over Cloudflare Access

PiKVM does not expose a native OIDC login flow. Protect its web console behind a Cloudflare Access self-hosted application backed by a `cloudflared` connector on the PiKVM host.

1. Keep the PiKVM management interface bound to the local management VLAN without public port forwarding.
2. Run `cloudflared` on the PiKVM host pointing its tunnel origin at `https://127.0.0.1:443` with `noTLSVerify: true`.
3. Attach the reusable `Infra Admins (Google Workspace)` Cloudflare Access policy to the PiKVM self-hosted application so Google Workspace authentication gates all browser sessions before PiKVM's local prompt.
4. Keep the local PiKVM `admin` password stored in 1Password for break-glass LAN recovery when Cloudflare Tunnel is offline.

## Access `suburban-imac` over WARP

`suburban-imac` sits on the Suburban network behind the Suburban Cloudflare Tunnel.

1. Enroll the operator workstation in Cloudflare WARP on the `default` virtual network so private Suburban routes resolve and connect without public ports.
2. Use Cloudflare Infrastructure SSH (`ssh -o IdentitiesOnly=yes -i /dev/null <user>@<suburban-imac-ip>`) for terminal access once `TrustedUserCAKeys /etc/ssh/ca.pub` is configured in `/etc/ssh/sshd_config.d/90-cloudflare-ca.conf`.
3. Use macOS Screen Sharing (`vnc://<suburban-imac-ip>`) over WARP when GUI access is required.
4. Keep the local macOS administrator password in 1Password for physical console recovery.
