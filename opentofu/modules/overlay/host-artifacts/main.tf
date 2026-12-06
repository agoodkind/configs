# The module builds the host artifact policy of each selected workspace on one
# host from its host-artifact-target.json descriptor.
variable "repository_root" {
  description = "The repository_root is the absolute path of the repository that contains the opentofu directory with the descriptors."
  type        = string
}

variable "workspaces" {
  description = "The workspaces list contains the exact workspace selectors of the host artifact targets on the host."
  type        = list(string)
}

locals {
  configuration = {
    repository        = "agoodkind/configs"
    workflow_uri      = "https://github.com/agoodkind/configs/.github/workflows/ci.yml@refs/heads/main"
    source_ref        = "refs/heads/main"
    max_archive_bytes = 8 * 1024 * 1024
    max_bundle_bytes  = 1024 * 1024
  }

  program_configuration = {
    workflow_uri      = "https://github.com/agoodkind/go-makefile/.github/workflows/_package.yml@refs/heads/main"
    source_ref        = "refs/heads/main"
    max_archive_bytes = 64 * 1024 * 1024
    max_bundle_bytes  = 1024 * 1024
  }

  entry_keys = ["path", "mode", "owner", "group"]

  descriptor_workspaces   = [for workspace in var.workspaces : workspace if module.targets[workspace].target != null]
  descriptor_of_workspace = { for workspace in local.descriptor_workspaces : workspace => module.targets[workspace].target }

  programs_of_workspace = {
    for workspace, descriptor in local.descriptor_of_workspace : workspace => [
      for entry in lookup(descriptor, "programs", []) : {
        name              = entry.name
        repository        = entry.repository
        workflow_uri      = local.program_configuration.workflow_uri
        source_ref        = local.program_configuration.source_ref
        path              = entry.path
        mode              = entry.mode
        owner             = entry.owner
        group             = entry.group
        max_archive_bytes = local.program_configuration.max_archive_bytes
        max_bundle_bytes  = local.program_configuration.max_bundle_bytes
      }
    ]
  }

  policies = {
    for workspace, descriptor in local.descriptor_of_workspace : workspace => merge({
      workspace     = workspace
      node          = descriptor.node
      environment   = descriptor.environment
      configuration = local.configuration
      directories = [
        for entry in descriptor.directories : {
          path  = entry.path
          mode  = entry.mode
          owner = entry.owner
          group = entry.group
        }
      ]
      parent_directories = [
        for entry in lookup(descriptor, "parent_directories", []) : {
          for key in local.entry_keys : key => entry[key] if contains(keys(entry), key)
        }
      ]
      files = [
        for entry in descriptor.files : {
          path  = entry.destination
          mode  = entry.mode
          owner = entry.owner
          group = entry.group
        }
      ]
      secret_fields = [
        for field in lookup(descriptor, "secret_fields", []) : {
          name           = field.name
          storage_path   = field.storage_path
          mode           = field.mode
          owner          = field.owner
          group          = field.group
          pattern        = field.pattern
          min_length     = field.min_length
          max_length     = field.max_length
          consumer_units = field.consumer_units
        }
      ]
      }, {
      for key in ["programs"] : key => local.programs_of_workspace[workspace]
      if length(local.programs_of_workspace[workspace]) > 0
    })
  }
}

module "targets" {
  source   = "../../host-artifact-targets"
  for_each = toset(var.workspaces)

  repository_root = var.repository_root
  workspace       = each.key
}

output "policies" {
  description = "The policies map contains the JSON policy document of each selected workspace, keyed by the exact workspace selector."
  value       = { for workspace, policy in local.policies : workspace => jsonencode(policy) }
}
