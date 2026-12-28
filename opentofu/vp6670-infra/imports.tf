# This file imports existing SMTP2GO users and /etc/msmtprc files for vp6670-infra guests into smtp2go_user and pveguest_file resources.

import {
  to = module.base["infra-k3s-1"].smtp2go_user.smtp["smtp2go"]
  id = "host-infra-k3s-1-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["infra-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  id = "vp6670/129/qemu//etc/msmtprc"
}

import {
  to = module.base["infra-k3s-2"].smtp2go_user.smtp["smtp2go"]
  id = "host-infra-k3s-2-vmnet-collingwood-goodkind-io"
}

import {
  to = module.base["infra-k3s-2"].pveguest_file.msmtprc["smtp2go"]
  id = "vp6670/130/qemu//etc/msmtprc"
}
