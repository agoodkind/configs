# This file derives secrets service hostname output from subdomain and root domain inputs.

locals {
  hostname = format(local.hostname_format, local.subdomain, var.root_domain)
}
