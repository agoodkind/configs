# This file imports existing SMTP2GO users and /etc/msmtprc files for vp6670 guests into smtp2go_user and pveguest_file resources.

import {
  to = module.base["seaweedfs"].smtp2go_user.smtp["smtp2go"]
  id = "host-seaweedfs-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["seaweedfs"].pveguest_file.msmtprc["smtp2go"]
  id = "vp6670/118/lxc//etc/msmtprc"
}

import {
  to = module.base["tack-k3s-1"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-k3s-1-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["tack-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  id = "vp6670/124/qemu//etc/msmtprc"
}

import {
  to = module.base["tack-k3s-2"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-k3s-2-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["tack-k3s-2"].pveguest_file.msmtprc["smtp2go"]
  id = "vp6670/127/qemu//etc/msmtprc"
}

import {
  to = module.base["tack-k3s-3"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-k3s-3-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["tack-k3s-3"].pveguest_file.msmtprc["smtp2go"]
  id = "vp6670/128/qemu//etc/msmtprc"
}
