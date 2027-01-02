# This file derives GRUB refresh script contents and trigger hashes that modules/overlay/grub passes to linux_command.

locals {
  grub_refresh_script = file(format(local.path_join_format, path.module, local.grub_refresh_script_path))
  grub_refresh_triggers = {
    (local.grub_trigger_key) = sha256(linux_file.grub_boot_messages.content)
  }
}
