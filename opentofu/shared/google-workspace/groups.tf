# This file declares Google Workspace Cloud Identity administrator groups and memberships that shared/google-workspace manages for SSO authorization.

locals {
  google_workspace_customer_id = "C03egs2s3"
  customer_parent_format       = "customers/%s"
  admin_group_display_name     = "Infrastructure Administrators"
  admin_group_description      = "Human administrators granted infrastructure SSO access across Cloudflare One and cluster services."
  admin_group_initial_config   = "WITH_INITIAL_OWNER"
  admin_group_labels = {
    "cloudidentity.googleapis.com/groups.discussion_forum" = ""
  }
  admin_group_member_role = "MEMBER"
  admin_group_members     = ["alex@goodkind.io"]
}

resource "google_cloud_identity_group" "infra_admins" {
  display_name         = local.admin_group_display_name
  description          = local.admin_group_description
  parent               = local.google_workspace_parent
  initial_group_config = local.admin_group_initial_config

  group_key {
    id = local.admin_group_email
  }

  labels = local.admin_group_labels
}

resource "google_cloud_identity_group_membership" "infra_admins" {
  for_each = local.admin_group_member_set

  group = google_cloud_identity_group.infra_admins.id

  preferred_member_key {
    id = each.value
  }

  roles {
    name = local.admin_group_member_role
  }
}
