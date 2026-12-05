terraform {
  required_providers {
    pveguest = {
      source  = "tofu.home.arpa/agoodkind/pveguest"
      version = ">= 0.1.1"
    }
  }
}

variable "node" {
  description = "Key of the hypervisor in the nodes map of the pveguest provider."
  type        = string
}

variable "vmid" {
  description = "Proxmox ID of the guest."
  type        = number
}

variable "kind" {
  description = "Guest kind, lxc or qemu."
  type        = string
}

variable "name" {
  description = "Key of the guest in the service mapping."
  type        = string
}

variable "ssh_enabled" {
  description = "Allow SSH logins to this guest."
  type        = bool
  default     = true
}

variable "public_keys" {
  description = "SSH public keys that can log in as any local user of the guest. Ignored when authorized_key_lines is set."
  type        = list(string)
}

variable "restricted_key_lines" {
  description = "Further lines of the global authorized_keys file, such as a key with a from= restriction. Ignored when authorized_key_lines is set."
  type        = list(string)
}

variable "authorized_key_lines" {
  description = "Lines that replace the whole authorized_keys file of the guest. A line can start with key options such as command=\"...\",restrict. Null selects public_keys and restricted_key_lines."
  type        = list(string)
  default     = null

  # pveguest_file.sshd_dropin["global_authorized_keys"] sets one file as the
  # only key file of sshd. A file without a valid key locks every user out at
  # the next restart of ssh.service. The check covers the lines that the guest
  # receives: authorized_key_lines when set, otherwise public_keys.
  validation {
    condition = var.ssh_enabled ? (
      length(var.authorized_key_lines == null ? var.public_keys : var.authorized_key_lines) > 0 &&
      alltrue([
        for key in(var.authorized_key_lines == null ? var.public_keys : var.authorized_key_lines) : can(regex(
          "^(([^ \"]|\"[^\"]*\")+ )?(ssh-[A-Za-z0-9@._+-]+|ecdsa-[A-Za-z0-9@._+-]+|sk-[A-Za-z0-9@._+-]+) [A-Za-z0-9+/]+={0,3}( .*)?$",
          key,
        ))
      ])
    ) : length(concat(var.public_keys, var.restricted_key_lines, coalesce(var.authorized_key_lines, []), var.extra_authorized_keys_files)) == 0
    error_message = "Supply valid authorized keys for SSH or omit all keys and key files when SSH is disabled."
  }
}

variable "extra_authorized_keys_files" {
  description = "sshd reads keys from these files in addition to /etc/ssh/authorized_keys.d/authorized_keys. The module appends these paths to the AuthorizedKeysFile directive that it configures. The module does not create or write these files. With the default empty list, sshd reads only the global key file."
  type        = list(string)
  default     = []

  validation {
    condition = (
      alltrue([
        for path in var.extra_authorized_keys_files :
        can(regex("^/[^\\s]*$", path)) && path != "/etc/ssh/authorized_keys.d/authorized_keys"
      ]) &&
      length(var.extra_authorized_keys_files) == length(distinct(var.extra_authorized_keys_files))
    )
    error_message = "Each extra key file path must be absolute, must not contain whitespace, must differ from /etc/ssh/authorized_keys.d/authorized_keys, and must appear only once."
  }
}

variable "packages" {
  description = "Names of the apt packages that every guest has installed."
  type        = set(string)
  default = [
    "apache2-utils",
    "curl",
    "gh",
    "git",
    "git-lfs",
    "gpg",
    "htop",
    "jq",
    "locales",
    "msmtp",
    "msmtp-mta",
    "neovim",
    "net-tools",
    "openssh-server",
    "ripgrep",
    "rsyslog",
    "tcpdump",
    "tree",
    "tzdata",
    "unzip",
    "wget",
    "yq",
  ]
}

variable "login_dir" {
  description = "Directory that an interactive shell in the guest changes to."
  type        = string
}

variable "debug_command_file" {
  description = "The module installs the generic debug helper at this path. The default is /usr/local/bin/debug."
  type        = string
  default     = "/usr/local/bin/debug"
}

variable "console_autologin" {
  description = "LXC guests use root autologin on container-getty@1.service when true. The default is true."
  type        = bool
  default     = true
}

variable "timezone" {
  description = "The guest timezone uses this zoneinfo name for the /etc/localtime link. Null omits the link resource."
  type        = string
  default     = null
}

variable "networkd_wait_online_enabled" {
  description = "Whether to enable systemd-networkd-wait-online.service. Set to null when the guest manages this unit separately."
  type        = bool
  default     = false
}

variable "mail_relay" {
  description = "The guest mail relay uses this username, host, port, from address, and password_version. A null value omits the mail relay resource."
  type = object({
    username         = string
    host             = string
    port             = number
    from             = string
    password_version = number
  })
  default = null
}

variable "scripts_updater_activation_run" {
  description = "The scripts updater timer includes OnActiveSec=60 when this value is true."
  type        = bool
}

variable "scripts_updater_randomized_delay_seconds" {
  description = "The scripts updater timer uses this value for RandomizedDelaySec, in seconds."
  type        = number
}

variable "revision" {
  description = "Guest preparation revision."
  type        = string
}

variable "revision_file" {
  description = "Path of the marker file that stores the guest preparation revision."
  type        = string
}

locals {
  authorized_keys_path = "/etc/ssh/authorized_keys.d/authorized_keys"
  sshd_dropin_dir      = "/etc/ssh/sshd_config.d"

  common_dir = "${path.module}/../../../common"

  timezones = var.timezone == null ? toset([]) : toset([var.timezone])

  locale_gen_content = file("${path.module}/files/locale.gen")

  locale_entries = toset([
    for line in split("\n", local.locale_gen_content) : trimspace(line)
    if trimspace(line) != "" && !startswith(trimspace(line), "#")
  ])

  kind_packages = var.kind == "qemu" ? toset(["qemu-guest-agent"]) : toset([])

  console_autologin_units = (
    var.kind == "lxc" && var.console_autologin
    ? toset(["container-getty@1.service"])
    : toset([])
  )

  package_updater_files = {
    script = {
      path    = "/usr/local/sbin/package-updater.sh"
      content = file("${local.common_dir}/scripts/package-updater.sh")
      mode    = "0755"
    }
    service = {
      path    = "/etc/systemd/system/package-updater.service"
      content = file("${local.common_dir}/services/package-updater.service")
      mode    = "0644"
    }
    timer = {
      path    = "/etc/systemd/system/package-updater.timer"
      content = file("${local.common_dir}/timers/package-updater.timer")
      mode    = "0644"
    }
  }

  mail_relays = { for relay in var.mail_relay[*] : "smtp2go" => relay }

  scripts_dir           = "/opt/scripts"
  scripts_update_script = "/usr/local/sbin/scripts-update.sh"

  scripts_updater_files = {
    script = {
      path    = local.scripts_update_script
      content = file("${path.module}/files/scripts-update.sh")
      mode    = "0755"
    }
    service = {
      path = "/etc/systemd/system/scripts-updater.service"
      content = templatefile("${path.module}/files/scripts-updater.service.tftpl", {
        update_script = local.scripts_update_script
        scripts_dir   = local.scripts_dir
      })
      mode = "0644"
    }
    timer = {
      path = "/etc/systemd/system/scripts-updater.timer"
      content = templatefile("${path.module}/files/scripts-updater.timer.tftpl", {
        activation_run           = var.scripts_updater_activation_run
        randomized_delay_seconds = var.scripts_updater_randomized_delay_seconds
      })
      mode = "0644"
    }
    profile_path = {
      path    = "/etc/profile.d/opt-scripts.sh"
      content = file("${path.module}/files/opt-scripts.sh")
      mode    = "0644"
    }
    systemd_path = {
      path    = "/etc/systemd/system.conf.d/path.conf"
      content = file("${path.module}/files/systemd-path.conf")
      mode    = "0644"
    }
  }

  sshd_dropins = {
    password_auth = {
      path    = "${local.sshd_dropin_dir}/99-configs-disable-password-auth.conf"
      content = file("${path.module}/files/sshd-disable-password-auth.conf")
    }
    global_authorized_keys = {
      path = "${local.sshd_dropin_dir}/99-global-authorized-keys.conf"
      content = templatefile(
        "${path.module}/files/sshd-global-authorized-keys.conf.tftpl",
        {
          authorized_keys_paths = concat([local.authorized_keys_path], var.extra_authorized_keys_files)
        },
      )
    }
  }
}

resource "pveguest_file" "authorized_keys" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path = local.authorized_keys_path
  content = "${join("\n", (
    var.authorized_key_lines == null
    ? sort(distinct(concat(var.public_keys, var.restricted_key_lines)))
    : var.authorized_key_lines
  ))}\n"
}

resource "pveguest_file" "sshd_dropin" {
  for_each = var.ssh_enabled ? local.sshd_dropins : {}

  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = each.value.path
  content = each.value.content

  # pveguest_file runs this text with `sh -c` in the guest and replaces %s with
  # the quoted path of the temporary file. The temporary file name does not end
  # in .conf, and the Include line of /etc/ssh/sshd_config skips it. The script
  # runs `sshd -t -f` on a candidate config: the temporary file at the position
  # of the destination, every other drop-in, and /etc/ssh/sshd_config without
  # its Include lines.
  validate = templatefile("${path.module}/files/validate-sshd-dropin.sh.tftpl", {
    destination = each.value.path
    dropin_dir  = local.sshd_dropin_dir
  })

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    pveguest_file.authorized_keys,
    pveguest_apt_packages.base,
  ]
}

resource "pveguest_file" "sshd_tmpfiles" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = "/etc/tmpfiles.d/sshd.conf"
  content = file("${path.module}/files/sshd-tmpfiles.conf")

  depends_on = [pveguest_file.authorized_keys]
}

resource "pveguest_systemd_unit" "ssh" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  name    = "ssh.service"
  enabled = var.ssh_enabled
  active  = var.ssh_enabled
  masked  = var.ssh_enabled ? null : true

  # The sha256 of a file is equal before a hand edit and after the rewrite that
  # repairs it. The write_id changes on every write.
  restart_on = merge(
    { authorized_keys = pveguest_file.authorized_keys.write_id },
    { for key, dropin in pveguest_file.sshd_dropin : key => dropin.write_id },
  )

  depends_on = [pveguest_apt_packages.base]
}

resource "pveguest_systemd_unit" "disabled_ssh_socket" {
  count = var.ssh_enabled ? 0 : 1

  node    = var.node
  vmid    = var.vmid
  kind    = var.kind
  name    = "ssh.socket"
  enabled = false
  active  = false
  masked  = true
}

resource "pveguest_file_absent" "root_ssh_keys" {
  count = var.ssh_enabled ? 0 : 1

  node = var.node
  vmid = var.vmid
  kind = var.kind
  path = "/root/.ssh/authorized_keys"

  depends_on = [pveguest_systemd_unit.ssh, pveguest_systemd_unit.disabled_ssh_socket]
}

resource "pveguest_apt_packages" "base" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  packages = setunion(var.ssh_enabled ? var.packages : setsubtract(var.packages, ["openssh-server"]), local.kind_packages)
}

resource "pveguest_file" "rsyslog_local_time" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = "/etc/rsyslog.d/50-default-local.conf"
  content = file("${path.module}/files/rsyslog-local-time.conf")

  depends_on = [pveguest_apt_packages.base]
}

resource "pveguest_systemd_unit" "rsyslog" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  name    = "rsyslog.service"
  enabled = true
  active  = true

  restart_on = {
    local_time = pveguest_file.rsyslog_local_time.write_id
  }

  depends_on = [pveguest_apt_packages.base]
}

resource "pveguest_file" "systemd_timeout" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = "/etc/systemd/system.conf.d/timeout.conf"
  content = file("${path.module}/files/systemd-timeout.conf")
}

resource "pveguest_file" "login_dir" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path = "/etc/profile.d/99-prep-guests-login-dir.sh"
  content = templatefile("${path.module}/files/login-dir.sh.tftpl", {
    service   = var.name
    login_dir = var.login_dir
  })
}

resource "pveguest_file" "scripts_updater" {
  for_each = local.scripts_updater_files

  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = each.value.path
  content = each.value.content
  mode    = each.value.mode
}

resource "pveguest_systemd_unit" "scripts_updater_timer" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  name    = "scripts-updater.timer"
  enabled = true
  active  = true

  # The systemd PATH file triggers a unit update because unit updates run systemctl daemon-reload.
  restart_on = {
    service      = pveguest_file.scripts_updater["service"].write_id
    timer        = pveguest_file.scripts_updater["timer"].write_id
    systemd_path = pveguest_file.scripts_updater["systemd_path"].write_id
  }

  depends_on = [
    pveguest_file.scripts_updater,
    pveguest_apt_packages.base,
  ]
}

moved {
  from = pveguest_systemd_unit.networkd_wait_online
  to   = pveguest_systemd_unit.networkd_wait_online[0]
}

resource "pveguest_systemd_unit" "networkd_wait_online" {
  count = var.networkd_wait_online_enabled == null ? 0 : 1

  node = var.node
  vmid = var.vmid
  kind = var.kind

  name    = "systemd-networkd-wait-online.service"
  enabled = var.networkd_wait_online_enabled
  active  = false
}

resource "pveguest_file" "debug_command" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path = var.debug_command_file
  content = templatefile("${path.module}/files/debug-generic.sh.tftpl", {
    service = var.name
  })
  mode = "0755"
}

resource "pveguest_file" "console_autologin" {
  for_each = local.console_autologin_units

  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = "/etc/systemd/system/${each.key}.d/override.conf"
  content = file("${path.module}/files/container-getty-autologin.conf")
}

resource "pveguest_systemd_unit" "console_getty" {
  for_each = local.console_autologin_units

  node = var.node
  vmid = var.vmid
  kind = var.kind

  name    = each.key
  enabled = true
  active  = true

  restart_on = {
    override = pveguest_file.console_autologin[each.key].write_id
  }
}

resource "pveguest_file" "environment" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = "/etc/profile.d/98-prep-guests-environment.sh"
  content = file("${path.module}/files/environment.sh")
}

resource "pveguest_file" "locale_gen" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = "/etc/locale.gen"
  content = local.locale_gen_content

  depends_on = [pveguest_apt_packages.base]
}

resource "pveguest_locales" "generated" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  locales = local.locale_entries

  generate_on = {
    locale_gen = pveguest_file.locale_gen.write_id
  }

  depends_on = [pveguest_apt_packages.base]
}

resource "pveguest_file" "locale_conf" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = "/etc/locale.conf"
  content = file("${path.module}/files/locale.conf")

  depends_on = [pveguest_apt_packages.base]
}

resource "pveguest_link" "default_locale" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path   = "/etc/default/locale"
  target = "../locale.conf"

  depends_on = [pveguest_file.locale_conf]
}

resource "pveguest_link" "localtime" {
  for_each = local.timezones

  node = var.node
  vmid = var.vmid
  kind = var.kind

  path   = "/etc/localtime"
  target = "/usr/share/zoneinfo/${each.key}"

  depends_on = [pveguest_apt_packages.base]
}

resource "pveguest_file" "package_updater" {
  for_each = local.package_updater_files

  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = each.value.path
  content = each.value.content
  mode    = each.value.mode
}

resource "pveguest_systemd_unit" "package_updater_timer" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  name    = "package-updater.timer"
  enabled = true
  active  = true

  restart_on = {
    service = pveguest_file.package_updater["service"].write_id
    timer   = pveguest_file.package_updater["timer"].write_id
  }

  depends_on = [pveguest_file.package_updater]
}

resource "pveguest_mail_relay" "smtp" {
  for_each = local.mail_relays

  node = var.node
  vmid = var.vmid
  kind = var.kind

  username         = each.value.username
  host             = each.value.host
  port             = each.value.port
  from             = each.value.from
  password_version = each.value.password_version

  depends_on = [pveguest_apt_packages.base]
}

resource "pveguest_file" "revision" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path    = var.revision_file
  content = "${var.revision}\n"

  depends_on = [
    pveguest_file.authorized_keys,
    pveguest_file.sshd_dropin,
    pveguest_file.sshd_tmpfiles,
    pveguest_systemd_unit.ssh,
    pveguest_apt_packages.base,
    pveguest_file.rsyslog_local_time,
    pveguest_systemd_unit.rsyslog,
    pveguest_file.systemd_timeout,
    pveguest_file.login_dir,
    pveguest_file.scripts_updater,
    pveguest_systemd_unit.scripts_updater_timer,
    pveguest_systemd_unit.networkd_wait_online,
    pveguest_file.debug_command,
    pveguest_file.console_autologin,
    pveguest_systemd_unit.console_getty,
    pveguest_file.environment,
    pveguest_file.locale_gen,
    pveguest_locales.generated,
    pveguest_file.locale_conf,
    pveguest_link.default_locale,
    pveguest_link.localtime,
    pveguest_file.package_updater,
    pveguest_systemd_unit.package_updater_timer,
    pveguest_mail_relay.smtp,
  ]
}
