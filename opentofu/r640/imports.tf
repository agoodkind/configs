# This file imports existing SMTP2GO users and /etc/msmtprc files for r640 guests into smtp2go_user and pveguest_file resources.

import {
  to = module.base["seaweedfs-r640"].smtp2go_user.smtp["smtp2go"]
  id = "host-seaweedfs-r640-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["seaweedfs-r640"].pveguest_file.msmtprc["smtp2go"]
  id = "r640/140/lxc//etc/msmtprc"
}

import {
  to = module.base["tack-k3s-4"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-k3s-4-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["tack-k3s-4"].pveguest_file.msmtprc["smtp2go"]
  id = "r640/141/qemu//etc/msmtprc"
}

import {
  to = module.base["tack-k3s-5"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-k3s-5-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["tack-k3s-5"].pveguest_file.msmtprc["smtp2go"]
  id = "r640/142/qemu//etc/msmtprc"
}

import {
  to = module.base["tack-k3s-6"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-k3s-6-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["tack-k3s-6"].pveguest_file.msmtprc["smtp2go"]
  id = "r640/143/qemu//etc/msmtprc"
}
