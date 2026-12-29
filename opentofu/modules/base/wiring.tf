# This file derives SSH CA key maps, sshd drop-in maps, and ssh.service restart triggers that modules/base passes to pveguest resources.

locals {
  ssh_ca_keys = {
    for key in compact([var.ssh_ca_public_key]) :
    local.ssh_ca_key_name => format(local.line_format, trimspace(key))
  }

  sshd_dropins = merge(
    {
      (local.sshd_no_pw_key) = {
        path    = format(local.path_join_format, local.sshd_dropin_dir, local.sshd_no_pw_target)
        content = file(format(local.path_join_format, path.module, local.sshd_no_pw_file))
      }
      (local.sshd_authorized_keys_key) = {
        path = format(local.path_join_format, local.sshd_dropin_dir, local.sshd_authorized_keys_target)
        content = templatefile(
          format(local.path_join_format, path.module, local.sshd_authorized_keys_file),
          {
            authorized_keys_paths = concat([local.authorized_keys_path], var.extra_authorized_keys_files)
          },
        )
      }
    },
    {
      for name, _ in local.ssh_ca_keys :
      local.sshd_cloudflare_ca_key => {
        path    = format(local.path_join_format, local.sshd_dropin_dir, local.sshd_cloudflare_ca_target)
        content = file(format(local.path_join_format, path.module, local.sshd_cloudflare_ca_file))
      }
    },
  )

  ssh_restart_on = merge(
    { (local.ssh_authorized_keys_trigger) = pveguest_file.authorized_keys.write_id },
    { for key, ca_file in pveguest_file.ssh_ca_pub : format(local.ssh_ca_trigger_format, key) => ca_file.write_id },
    { for key, dropin in pveguest_file.sshd_dropin : key => dropin.write_id },
  )

  sqv_checksum_entry = regex(local.sqv_checksums_pattern, data.http.sqv_checksums.response_body)
  sqv_deb_url        = format(local.path_join_format, local.sqv_release_base_url, local.sqv_checksum_entry.filename)
  sqv_deb_sha256     = local.sqv_checksum_entry.sha256
  sqv_deb_packages   = { (local.sqv_package_name) = pveguest_download.sqv.path }
}
