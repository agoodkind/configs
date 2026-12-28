# This file defines input variables that Proxmox host workspaces pass to proxmox/sso-host.

variable "tunnel_token" {
  description = "Cloudflare Tunnel connector token stored write-only at /etc/cloudflared/token."
  type        = string
  ephemeral   = true
  sensitive   = true
}

variable "tunnel_token_version" {
  description = "Version counter incremented to rotate /etc/cloudflared/token and restart cloudflared-host.service."
  type        = number
  default     = 1
}

variable "ssh_ca_public_key" {
  description = "Cloudflare Zero Trust Gateway SSH certificate authority public key written to /etc/ssh/ca.pub."
  type        = string
}

variable "extra_ssh_port" {
  description = "Optional additional SSH listening port written to /etc/ssh/sshd_config.d/91-automation-port.conf for direct automation traffic."
  type        = number
  default     = null
}
