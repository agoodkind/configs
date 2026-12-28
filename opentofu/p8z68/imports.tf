# This file imports existing SMTP2GO users and /etc/msmtprc files for p8z68 guests into smtp2go_user and pveguest_file resources.

import {
  to = module.base["clyde"].smtp2go_user.smtp["smtp2go"]
  id = "host-clyde-vmnet-suburban-goodkind-io"
}

import {
  to = module.base["clyde"].pveguest_file.msmtprc["smtp2go"]
  id = "hypervisor/224/lxc//etc/msmtprc"
}

import {
  to = module.base["seaweedfs-qa"].smtp2go_user.smtp["smtp2go"]
  id = "host-seaweedfs-qa-vmnet-suburban-goodkind-io"
}

import {
  to = module.base["seaweedfs-qa"].pveguest_file.msmtprc["smtp2go"]
  id = "hypervisor/218/lxc//etc/msmtprc"
}

import {
  to = module.base["tack-qa-k3s-1"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-qa-k3s-1-vmnet-suburban-goodkind-io"
}

import {
  to = module.base["tack-qa-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  id = "hypervisor/225/qemu//etc/msmtprc"
}

import {
  to = module.base["tack-qa-k3s-2"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-qa-k3s-2-vmnet-suburban-goodkind-io"
}

import {
  to = module.base["tack-qa-k3s-2"].pveguest_file.msmtprc["smtp2go"]
  id = "hypervisor/226/qemu//etc/msmtprc"
}

import {
  to = module.base["tack-qa-k3s-3"].smtp2go_user.smtp["smtp2go"]
  id = "host-tack-qa-k3s-3-vmnet-suburban-goodkind-io"
}

import {
  to = module.base["tack-qa-k3s-3"].pveguest_file.msmtprc["smtp2go"]
  id = "hypervisor/227/qemu//etc/msmtprc"
}
