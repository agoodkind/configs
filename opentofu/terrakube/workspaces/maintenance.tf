# This file defines maintenance inspection mode and script template path that Terrakube execution templates embed.

locals {
  maintenance_mode     = "enforce"
  maintenance_template = "${path.module}/files/maintenance.sh.tftpl"
}
